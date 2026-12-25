import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:learner/data/deck.dart';
import 'package:learner/data/models.dart';
import 'package:learner/data/store.dart';
import 'package:learner/data/sync.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// A small copy of the real backend: the newest `updated_at` wins, one `rev` for all lists.
class Backend {
  Backend._(this._server);
  static const _lists = ['cats', 'subs', 'cards', 'notes', 'reviews'];

  final HttpServer _server;
  final Map<String, Map<String, (int, Json)>> things = {for (final l in _lists) l: {}};
  final List<WebSocket> phones = [];
  final List<Json> asked = []; // every sync that came
  int rev = 0;
  int? refuse; // answers this code
  Future<void> Function()? beforeAnswer;

  String get url => 'http://localhost:${_server.port}/api/lrn';

  static Future<Backend> start() async {
    final backend = Backend._(await HttpServer.bind('localhost', 0));
    backend._server.listen(backend._answer);
    addTearDown(() => backend._server.close(force: true));
    return backend;
  }

  Future<void> _answer(HttpRequest request) async {
    final code = request.headers.value('Authorization') != 'Bearer secret' ? 401 : refuse;
    if (code == null && request.uri.path == '/api/lrn/live') {
      final phone = await WebSocketTransformer.upgrade(request);
      phones.add(phone);
      phone.add('{"event": "changed"}');
      phone.listen((_) {}, onDone: () => phones.remove(phone));
      return;
    }
    final body = jsonDecode(await utf8.decoder.bind(request).join()) as Json;
    asked.add(body);
    final tooBig = (body['rev'] as int) > rev;
    if (code != null || tooBig) {
      request.response.statusCode = code ?? 409;
      request.response.write('{"error": "no"}');
      await request.response.close();
      return;
    }
    put({for (final l in _lists) l: (body[l] as List).cast<Json>()});
    final answer = {
      'rev': rev,
      for (final l in _lists)
        l: [
          for (final (at, thing) in things[l]!.values)
            if (at > (body['rev'] as int)) {...thing, 'a_new_field': 1},
        ],
      'a_new_list': <Object>[],
    };
    await beforeAnswer?.call();
    request.response.write(jsonEncode(answer));
    await request.response.close();
  }

  void put(Map<String, List<Json>> lists) {
    var changed = false;
    for (final MapEntry(key: list, value: items) in lists.entries) {
      for (final item in items) {
        final old = things[list]![item['id']]?.$2;
        if (old != null && (list == 'reviews' || '${item['updated_at']}'.compareTo('${old['updated_at']}') <= 0)) continue;
        things[list]!['${item['id']}'] = (rev + 1, item);
        changed = true;
      }
    }
    if (!changed) return;
    rev++;
    for (final phone in phones) {
      phone.add('{"event": "changed"}');
    }
  }

  Json card(String id) => things['cards']![id]!.$2;
}

const _soon = Duration(milliseconds: 20);
const _id = '0b7e1f0a-1111-4222-8333-444455556666';
Json _claudesCard({String id = _id, Object? body = const {'title': 'candid', 'answer': 'Honest <b>'}}) => {
  'id': id, 'sub_id': starterId('words'), 'kind': 'word', 'state': 'inbox', 'body': body, //
  'created_at': '2026-12-25T08:00:00.000Z', 'updated_at': '2026-12-25T08:00:00.000Z', 'deleted_at': null,
};

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Backend backend;
  setUp(() async => backend = await Backend.start());

  Future<({Deck deck, Store store, Sync sync})> phone({String key = 'secret', String? url, String? file, Duration pause = const Duration(minutes: 1)}) async {
    final folder = Directory.systemTemp.createTempSync('learner');
    addTearDown(() => folder.deleteSync(recursive: true));
    final store = await Store.open(file ?? '${folder.path}/test.db'), deck = await Deck.open(store);
    final sync = Sync(deck, store, url: url ?? backend.url, key: key, pause: pause);
    addTearDown(() async {
      sync.close();
      await sync.sync(); // also waits for the one that is running, before its files are deleted
    });
    return (deck: deck, store: store, sync: sync);
  }

  Future<void> until(bool Function() done) async {
    for (var i = 0; i < 300 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(done(), isTrue, reason: 'it did not happen in 3 seconds');
  }

  test('the first sync sends everything, the next one nothing', () async {
    final p = await phone();
    p.deck.move(p.deck.inbox.first, state: CardState.active);
    p.deck.grade(p.deck.cards.single, Grade.good);
    p.deck.add('a note');
    await p.sync.sync();
    expect(p.sync.state, SyncState.done);
    expect(backend.things.map((l, t) => MapEntry(l, t.length)), {'cats': 4, 'subs': 15, 'cards': 20, 'notes': 1, 'reviews': 1});
    expect(backend.card(p.deck.cards.single.id)['state'], 'active');
    expect(await p.store.countUnsent(), 0);

    await p.sync.sync();
    expect(backend.asked.last, {'rev': 1, 'cats': [], 'subs': [], 'cards': [], 'notes': [], 'reviews': []});
    expect(backend.rev, 1);
  });

  test('a card from Claude lands in the inbox by itself while the app is open', () async {
    final p = await phone(pause: _soon);
    p.sync.open();
    await until(() => backend.phones.isNotEmpty && p.sync.state == SyncState.done);
    backend.put({'cards': [_claudesCard()]});
    await until(() => p.deck.inbox.length == 21);
    final card = p.deck.inbox.last;
    expect((card.title, card.answer, card.sub.name, card.state), ('candid', 'Honest <b>', 'New words', CardState.inbox));

    // And keeping it goes back a moment later, without being asked.
    p.deck.move(card, state: CardState.active);
    await until(() => backend.card(_id)['state'] == 'active');
    p.sync.close();
    await until(() => backend.phones.isEmpty);
  });

  test('a new phone gets everything back, and its starter cards undo nothing', () async {
    final old = await phone();
    old.deck.move(old.deck.inbox[2], state: CardState.dropped);
    old.deck.move(old.deck.inbox[0], state: CardState.active, sub: old.deck.subs.last);
    old.deck.grade(old.deck.cards.single, Grade.good);
    old.deck.add('gone');
    old.deck.deleteNote(old.deck.notes.single);
    await old.sync.sync();

    final fresh = await phone();
    await fresh.sync.sync();
    expect(fresh.deck.cards.map((c) => (c.id, c.sub)), old.deck.cards.map((c) => (c.id, c.sub)));
    expect(fresh.deck.cardsOf(fresh.deck.subs.last), hasLength(1));
    expect(fresh.deck.inbox.map((c) => c.id), old.deck.inbox.map((c) => c.id));
    expect(fresh.deck.notes, isEmpty);
    expect(fresh.deck.today, isEmpty, reason: 'it was reviewed on the old phone');
    expect(fresh.deck.startedToday, isTrue);
  });

  test('what is done during a sync is not lost, and is sent after it', () async {
    final p = await phone(pause: _soon);
    final card = p.deck.inbox.first;
    backend.put({'cards': [_claudesCard()]}); // so the deck is read again too
    backend.beforeAnswer = () async {
      backend.beforeAnswer = null;
      p.deck.move(card, state: CardState.active);
      p.deck.grade(p.deck.cards.single, Grade.good);
      await p.deck.saved;
    };
    await p.sync.sync();
    expect(p.deck.cards.single.id, card.id);
    expect(p.deck.startedToday, isTrue);
    await until(() => backend.card(card.id)['state'] == 'active' && backend.things['reviews']!.length == 1);
  });

  test('without the monoblock the changes wait', () async {
    final p = await phone(url: 'http://localhost:1/api/lrn');
    p.deck.add('a note');
    await p.sync.sync();
    expect((p.sync.state, p.sync.waiting, p.sync.last), (SyncState.away, 40, null));
    expect(p.deck.notes, hasLength(1));
  });

  test('an answer that got lost: sending it again makes no doubles', () async {
    final p = await phone();
    p.deck.add('a note');
    final sent = await p.store.unsent();
    backend.put({for (final l in Backend._lists) l: (sent[l] as List).cast<Json>()});
    await p.sync.sync();
    expect(backend.rev, 1);
    expect(p.deck.notes, hasLength(1));
    expect(await p.store.countUnsent(), 0);
  });

  test('an empty backend is filled by the phone', () async {
    final p = await phone();
    p.deck.add('a note');
    await p.sync.sync();
    p.deck.changeNote(p.deck.notes.single, 'changed');
    await p.sync.sync();

    for (final list in backend.things.values) {
      list.clear();
    }
    backend.rev = 0;
    await p.sync.sync();
    expect(p.sync.state, SyncState.done);
    expect(backend.things['cards'], hasLength(20));
    expect(backend.things['notes']!.values.single.$2['text'], 'changed');
  });

  test('a wrong key and a broken backend are told apart', () async {
    final stranger = await phone(key: 'other');
    await stranger.sync.sync();
    expect(stranger.sync.state, SyncState.wrongKey);

    backend.refuse = 500;
    final p = await phone();
    await p.sync.sync();
    expect((p.sync.state, p.sync.problem), (SyncState.failed, 'The monoblock answered 500: no.'));
    backend.refuse = null;
    await p.sync.sync();
    expect(p.sync.state, SyncState.done);
  });

  test('a strange card does not stop the app', () async {
    backend.put({'cards': [_claudesCard(body: null), _claudesCard(id: _id.replaceFirst('0', '1'), body: 'text')]});
    final p = await phone();
    await p.sync.sync();
    expect(p.sync.state, SyncState.done);
    expect(p.deck.inbox.skip(20).map((c) => c.title), ['?', '?']);
  });

  test('the database of 0.3.1 keeps its cards, and they are sent', () async {
    final folder = Directory.systemTemp.createTempSync('learner'), file = '${folder.path}/old.db';
    addTearDown(() => folder.deleteSync(recursive: true));
    // The same file without what version 2 added.
    final store = await Store.open(file), deck = await Deck.open(store);
    deck.move(deck.inbox.first, state: CardState.active);
    await deck.saved;
    final db = await openDatabase(file);
    await db.execute('DROP TABLE sync');
    await db.setVersion(1);
    await db.close();

    final p = await phone(file: file);
    expect(p.deck.cards, hasLength(1));
    await p.sync.sync();
    expect(p.sync.state, SyncState.done);
    expect(backend.card(p.deck.cards.single.id)['state'], 'active');
  });
}
