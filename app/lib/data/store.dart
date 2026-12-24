import 'dart:convert';

import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import 'models.dart';

/// The database on the phone: one table for each list of the contract, with the same fields.
/// `unsent` marks what the backend does not have yet; the sync will use it.
class Store {
  Store(this._db);
  final Database _db;

  static Future<Store> open([String? file]) async => Store(
    await openDatabase(
      file ?? path.join(await getDatabasesPath(), 'learner.db'),
      version: 1,
      onCreate: (db, _) async {
        const times = 'created_at TEXT NOT NULL, updated_at TEXT NOT NULL, deleted_at TEXT, unsent INTEGER NOT NULL';
        await db.execute('CREATE TABLE cats (id TEXT PRIMARY KEY, name TEXT NOT NULL, emoji TEXT NOT NULL, colour INTEGER NOT NULL, pos INTEGER NOT NULL, $times)');
        await db.execute('CREATE TABLE subs (id TEXT PRIMARY KEY, name TEXT NOT NULL, cat_ids TEXT NOT NULL, pos INTEGER NOT NULL, $times)');
        await db.execute('CREATE TABLE cards (id TEXT PRIMARY KEY, sub_id TEXT, kind TEXT NOT NULL, state TEXT NOT NULL, body TEXT NOT NULL, $times)');
        await db.execute('CREATE TABLE notes (id TEXT PRIMARY KEY, text TEXT NOT NULL, $times)');
        await db.execute(
          'CREATE TABLE reviews (id TEXT PRIMARY KEY, card_id TEXT NOT NULL, grade TEXT NOT NULL, took_ms INTEGER NOT NULL, at TEXT NOT NULL, unsent INTEGER NOT NULL)',
        );
      },
    ),
  );

  static const _packed = ['cat_ids', 'body']; // saved as JSON text

  /// Everything in a list that is not deleted.
  Future<List<Json>> all(String list) async {
    final rows = await _db.query(list, where: list == 'reviews' ? null : 'deleted_at IS NULL', orderBy: list == 'reviews' ? 'at, rowid' : 'created_at, rowid');
    return [
      for (final row in rows) {...row, for (final f in _packed) if (row[f] case final String text) f: jsonDecode(text)},
    ];
  }

  /// Saves all of them or none.
  Future<void> save(String list, Iterable<Json> items) => _write(list, items, change: true);

  /// Like [save], but what is already there stays as it is, also if it was deleted.
  Future<void> addMissing(String list, Iterable<Json> items) => _write(list, items, change: false);

  Future<void> _write(String list, Iterable<Json> items, {required bool change}) => _db.transaction((tx) async {
    final batch = tx.batch();
    for (final item in items) {
      final row = {...item, for (final f in _packed) if (item[f] != null) f: jsonEncode(item[f]), 'unsent': 1};
      // Not "replace": that would move the row to the end, and the cards would change their order.
      if (change) batch.update(list, row, where: 'id = ?', whereArgs: [row['id']]);
      batch.insert(list, row, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    await batch.commit(noResult: true);
  });
}
