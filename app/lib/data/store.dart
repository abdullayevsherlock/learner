import 'dart:convert';

import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import 'models.dart';

/// The database on the phone: one table for each list of the contract, with the same fields.
/// `unsent` marks what the backend does not have yet.
class Store {
  Store(this._db);
  final Database _db;

  static Future<Store> open([String? file]) async => Store(
    await openDatabase(
      file ?? path.join(await getDatabasesPath(), 'learner.db'),
      version: 2,
      onCreate: (db, _) async {
        const times = 'created_at TEXT NOT NULL, updated_at TEXT NOT NULL, deleted_at TEXT, unsent INTEGER NOT NULL';
        await db.execute('CREATE TABLE cats (id TEXT PRIMARY KEY, name TEXT NOT NULL, emoji TEXT NOT NULL, colour INTEGER NOT NULL, pos INTEGER NOT NULL, $times)');
        await db.execute('CREATE TABLE subs (id TEXT PRIMARY KEY, name TEXT NOT NULL, cat_ids TEXT NOT NULL, pos INTEGER NOT NULL, $times)');
        await db.execute('CREATE TABLE cards (id TEXT PRIMARY KEY, sub_id TEXT, kind TEXT NOT NULL, state TEXT NOT NULL, body TEXT NOT NULL, $times)');
        await db.execute('CREATE TABLE notes (id TEXT PRIMARY KEY, text TEXT NOT NULL, $times)');
        await db.execute(
          'CREATE TABLE reviews (id TEXT PRIMARY KEY, card_id TEXT NOT NULL, grade TEXT NOT NULL, took_ms INTEGER NOT NULL, at TEXT NOT NULL, unsent INTEGER NOT NULL)',
        );
        await _createSync(db);
      },
      onUpgrade: (db, from, _) async {
        if (from < 2) await _createSync(db);
      },
    ),
  );

  /// One row: the backend's `rev` this phone has everything up to, and when the last sync was.
  static Future<void> _createSync(Database db) async {
    await db.execute('CREATE TABLE sync (rev INTEGER NOT NULL, at TEXT)');
    await db.insert('sync', {'rev': 0});
  }

  static const _times = ['created_at', 'updated_at', 'deleted_at'];
  static const _fields = {
    'cats': ['id', 'name', 'emoji', 'colour', 'pos', ..._times],
    'subs': ['id', 'name', 'cat_ids', 'pos', ..._times],
    'cards': ['id', 'sub_id', 'kind', 'state', 'body', ..._times],
    'notes': ['id', 'text', ..._times],
    'reviews': ['id', 'card_id', 'grade', 'took_ms', 'at'],
  };
  static const Map<String, Object> _packed = {'cat_ids': <String>[], 'body': <String, Object?>{}}; // saved as JSON text; what it is when missing

  /// Only the fields this app knows: a newer backend may send more.
  static Json _pack(String list, Json item, {required int unsent}) => {
    for (final f in _fields[list]!) f: _packed.containsKey(f) ? jsonEncode(item[f] ?? _packed[f]) : item[f],
    'unsent': unsent,
  };

  static Json _unpack(String list, Json row) => {
    for (final f in _fields[list]!) f: _packed.containsKey(f) ? jsonDecode(row[f] as String) : row[f],
  };

  /// Every list, without what is deleted, all read at the same moment.
  Future<Map<String, List<Json>>> everything() => _db.transaction(
    (tx) async => {
      for (final list in _fields.keys)
        list: [
          for (final row in await tx.query(
            list,
            where: list == 'reviews' ? null : 'deleted_at IS NULL',
            orderBy: list == 'reviews' ? 'at, rowid' : 'created_at, rowid',
          ))
            _unpack(list, row),
        ],
    },
  );

  /// Saves all of them or none.
  Future<void> save(String list, Iterable<Json> items) => _write(list, items, change: true);

  /// Like [save], but what is already there stays as it is, also if it was deleted.
  Future<void> addMissing(String list, Iterable<Json> items) => _write(list, items, change: false);

  Future<void> _write(String list, Iterable<Json> items, {required bool change}) => _db.transaction((tx) async {
    final batch = tx.batch();
    for (final item in items) {
      final row = _pack(list, item, unsent: 1);
      // Not "replace": that would move the row to the end, and the cards would change their order.
      if (change) batch.update(list, row, where: 'id = ?', whereArgs: [row['id']]);
      batch.insert(list, row, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    await batch.commit(noResult: true);
  });

  // ---------- Sync ----------

  /// What to send: the `rev`, and everything the backend does not have, also what was deleted.
  Future<Json> unsent() => _db.transaction(
    (tx) async => {
      'rev': (await tx.query('sync')).single['rev'],
      for (final list in _fields.keys) list: [for (final row in await tx.query(list, where: 'unsent = 1', orderBy: 'rowid')) _unpack(list, row)],
    },
  );

  Future<int> countUnsent() async {
    final counts = _fields.keys.map((list) => '(SELECT COUNT(*) FROM $list WHERE unsent = 1)').join(' + ');
    return (await _db.rawQuery('SELECT $counts AS n')).single['n'] as int;
  }

  Future<DateTime?> lastSync() async => DateTime.tryParse('${(await _db.query('sync')).single['at']}');

  /// The backend is new or was restored: it has to get everything again.
  Future<void> sendAllAgain() => _db.transaction((tx) async {
    await tx.update('sync', {'rev': 0});
    for (final list in _fields.keys) {
      await tx.update(list, {'unsent': 1});
    }
  });

  /// Saves the backend's [answer] to what was [sent]. All of it or nothing, together with the new `rev`.
  /// True when it brought something this phone did not have.
  Future<bool> receive(Json answer, {required Json sent, required DateTime at}) => _db.transaction((tx) async {
    var news = false;
    final batch = tx.batch();
    for (final list in _fields.keys) {
      final reviews = list == 'reviews';
      for (final item in (sent[list] as List).cast<Json>()) {
        // Changed again while it was on the way: then it still has to be sent.
        batch.update(list, {'unsent': 0}, where: reviews ? 'id = ?' : 'id = ? AND updated_at = ?', whereArgs: [item['id'], if (!reviews) item['updated_at']]);
      }
      final items = (answer[list] as List? ?? const []).cast<Json>();
      for (var i = 0; i < items.length; i += 500) {
        final some = [for (final item in items.skip(i).take(500)) _pack(list, item, unsent: 0)];
        final marks = List.filled(some.length, '?').join(',');
        final mine = {for (final row in await tx.query(list, where: 'id IN ($marks)', whereArgs: [for (final s in some) s['id']])) row['id']: row};
        for (final row in some) {
          final old = mine[row['id']];
          if (old == null) {
            batch.insert(list, row);
            news = true;
          } else if (!reviews && '${row['updated_at']}'.compareTo('${old['updated_at']}') >= 0) {
            // The newest wins, and the backend's copy if they are equal.
            batch.update(list, row, where: 'id = ?', whereArgs: [row['id']]);
            news = news || _fields[list]!.any((f) => row[f] != old[f]);
          }
        }
      }
    }
    batch.update('sync', {'rev': answer['rev'] as int, 'at': stamp(at)});
    await batch.commit(noResult: true);
    return news;
  });
}
