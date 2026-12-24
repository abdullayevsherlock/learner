import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:learner/data/deck.dart';
import 'package:learner/data/models.dart';
import 'package:learner/data/paste.dart';
import 'package:learner/data/schedule.dart';
import 'package:learner/data/starter.dart';
import 'package:learner/data/store.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  var now = DateTime(2026, 12, 25, 9);
  late String file;
  setUp(() {
    now = DateTime(2026, 12, 25, 9);
    final folder = Directory.systemTemp.createTempSync('learner');
    addTearDown(() => folder.deleteSync(recursive: true));
    file = '${folder.path}/test.db';
  });

  /// Like closing the app and opening it again.
  Future<Deck> open() async {
    final db = await databaseFactory.openDatabase(file);
    await db.close();
    return Deck.open(await Store.open(file), now: () => now);
  }

  Future<List<Map<String, Object?>>> rows(String sql) async => (await openDatabase(file)).rawQuery(sql);

  /// Waits until everything is written: the database does one thing at a time.
  Future<void> saved() async => rows('SELECT 1');

  group('saved on the phone', () {
    test('the first start: the categories are there, the cards wait in the inbox', () async {
      final deck = await open();
      expect(deck.categories.map((c) => c.name), ['English', 'Books', 'SWE', 'Design']);
      expect(deck.subs.map((s) => s.name), starterSubs.map((s) => s.name));
      expect(deck.inbox.length, 20);
      expect(deck.cards, isEmpty);
      expect(deck.today, isEmpty);
    });

    test('everything is there after closing the app, in the same order', () async {
      final deck = await open();
      final order = deck.inbox.map((c) => c.title).toList();
      deck.move(deck.inbox[3], state: CardState.active);
      deck.move(deck.inbox[0], state: CardState.active, sub: deck.subs.last);
      deck.move(deck.inbox[5], state: CardState.dropped);
      deck.grade(deck.cards[0], Grade.good, took: const Duration(milliseconds: 5200));
      deck.add('look up mutex');
      deck.add('a note to change');
      deck.changeNote(deck.notes.first, 'changed');
      deck.add('a note to delete');
      deck.deleteNote(deck.notes.first);
      await saved();

      final again = await open();
      expect(again.cards.map((c) => c.title), deck.cards.map((c) => c.title));
      expect(again.cards.first.sub.name, 'Design words');
      expect(again.inbox.map((c) => c.title), order.where((t) => deck.inbox.any((c) => c.title == t)));
      expect(again.inbox.length, 17);
      expect(again.notes.map((n) => n.text), ['changed', 'look up mutex']);
      expect(again.today.map((c) => c.id), deck.today.map((c) => c.id));
      expect(again.today.length, 1);
      expect(again.startedToday, isTrue);
      final review = (await rows('SELECT * FROM reviews')).single;
      expect(review['took_ms'], 5200);
      expect(review['at'], stamp(now));
    });

    test('a dropped starter card does not come back', () async {
      final deck = await open();
      for (final c in deck.inbox) {
        deck.move(c, state: CardState.dropped);
      }
      await saved();
      expect((await open()).inbox, isEmpty);
    });

    test('a deleted note stays in the database as deleted, and everything new is marked unsent', () async {
      final deck = await open();
      deck.add('x');
      deck.deleteNote(deck.notes.first);
      await saved();
      final note = (await rows('SELECT * FROM notes')).single;
      expect(note['deleted_at'], note['updated_at']);
      expect(note['unsent'], 1);
      expect(note['updated_at'].toString().compareTo(note['created_at'].toString()), greaterThan(0));
    });

    test('fields and kinds this app does not know are kept', () async {
      final deck = await open();
      deck.add('{"cards": [{"kind": "riddle", "body": {"title": "New", "colour_of_sky": {"a": [1, null]}}}]}');
      final card = deck.inbox.last;
      expect(card.kind, Kind.question, reason: 'shown simply');
      deck.move(card, state: CardState.active, sub: deck.subs.first);
      await saved();
      final again = (await open()).cards.single;
      expect(again.kindName, 'riddle');
      expect(again.body['colour_of_sky'], {'a': [1, null]});
    });

    test('a card whose place is unknown keeps the id of that place', () async {
      await open();
      await (await openDatabase(file)).update('cards', {'sub_id': 'gone', 'state': 'active'}, where: 'id = ?', whereArgs: [starterCards.first.id]);
      final deck = await open();
      expect(deck.categories.last, noCategory);
      expect(deck.cardsOf(deck.subsOf(noCategory).single), hasLength(1));
      expect(deck.cards.single.toJson()['sub_id'], 'gone');
    });
  });

  test('ids of the starter things never change', () {
    expect(starterId('english'), 'fc1a6149-f7e4-5c13-a11e-9edbb0ee113f');
    expect({...starterCategories.map((c) => c.id), ...starterSubs.map((s) => s.id), ...starterCards.map((c) => c.id)}, hasLength(39));
  });

  test('a change is always later than the one before, even with a slow clock', () {
    expect(stamp(DateTime.utc(2026, 12, 22, 14, 5, 0, 123, 456)), '2026-12-22T14:05:00.123Z');
    expect(stampAfter('2026-12-22T14:05:00.999Z', DateTime.utc(2026, 12, 22, 14)), '2026-12-22T14:05:01.000Z');
    expect(stampAfter('2026-12-22T14:05:00.999Z', DateTime.utc(2026, 12, 23)), '2026-12-23T00:00:00.000Z');
  });

  group('when cards come back', () {
    Deck deckOf(int n, {int newPerDay = 10}) => Deck(
      categories: starterCategories,
      subs: starterSubs,
      cards: [for (var i = 0; i < n; i++) Flashcard(id: '$i', sub: starterSubs.first, kindName: 'word', body: {'title': 'word $i'})],
      newPerDay: newPerDay,
      now: () => now,
    );
    void nextDay([int days = 1]) => now = DateTime(now.year, now.month, now.day + days, 9);

    test('remembered: away longer each time. Forgotten: soon again', () {
      final deck = deckOf(1), waits = <int>[];
      for (var round = 0; round < 6; round++) {
        deck.grade(deck.cards.single, Grade.good);
        var days = 0;
        while (deck.today.isEmpty) {
          nextDay();
          days++;
        }
        waits.add(days);
      }
      printOnFailure('$waits');
      expect(waits.first, inInclusiveRange(2, 5));
      for (var i = 1; i < waits.length; i++) {
        expect(waits[i], greaterThan(waits[i - 1]), reason: '$waits');
      }

      deck.grade(deck.cards.single, Grade.forgot);
      expect(deck.today, hasLength(1), reason: 'it stays in Today');
      nextDay();
      expect(deck.today, hasLength(1), reason: 'and tomorrow too, if it was left');
      deck.grade(deck.cards.single, Grade.good);
      expect(deck.today, isEmpty);
      nextDay(waits.last ~/ 2);
      expect(deck.today, hasLength(1), reason: 'sooner than before it was forgotten');
    });

    test('only some new cards a day, and the rest later', () {
      final deck = deckOf(25);
      expect(deck.today, hasLength(10));
      expect(deck.waiting, 15);
      for (final c in deck.today) {
        deck.grade(c, Grade.good);
      }
      expect(deck.today, isEmpty);
      nextDay();
      expect(deck.today, hasLength(10));
      expect(deck.today.first.title, 'word 10');
    });

    test('a day ends at 4 in the morning', () {
      expect(dayOf(DateTime(2026, 12, 26, 3, 59)), DateTime.utc(2026, 12, 25));
      expect(dayOf(DateTime(2027, 1, 1, 1)), DateTime.utc(2026, 12, 31));
      final deck = deckOf(1);
      now = DateTime(2026, 12, 26, 1);
      deck.grade(deck.cards.single, Grade.good);
      expect(deck.week.last, (DateTime.utc(2026, 12, 25), true));
      now = DateTime(2026, 12, 26, 9);
      expect(deck.week.last, (DateTime.utc(2026, 12, 26), false));
      expect(deck.week[5].$2, isTrue);
    });

    test('many cards and years of reviews are still fast', () {
      final cards = [for (var i = 0; i < 5000; i++) Flashcard(id: '$i', sub: starterSubs.first, kindName: 'word', body: {'title': '$i'})];
      final reviews = [
        for (var r = 0; r < 10; r++)
          for (var i = 0; i < 5000; i++) Review(id: '$r-$i', cardId: '$i', grade: Grade.good, tookMs: 1, at: stamp(DateTime(2026, 1 + r, 1, 9))),
      ];
      final watch = Stopwatch()..start();
      Deck(categories: starterCategories, subs: starterSubs, cards: cards, reviews: reviews, now: () => now).today;
      expect(watch.elapsedMilliseconds, lessThan(2000));
    });
  });

  group('pasted cards', () {
    List<Flashcard>? read(String text) => readCards(text, subs: starterSubs, now: now);
    const one = '{"cards": [{"kind": "word", "sub": "new words", "body": {"title": "candid", "answer": "Honest."}}]}';

    test('go to the inbox, also inside a code block', () {
      for (final text in [one, '```json\n$one\n```', '  $one\n']) {
        final card = read(text)!.single;
        expect((card.title, card.state, card.sub.name, card.kind), ('candid', CardState.inbox, 'New words', Kind.word));
      }
    });
    test('normal text is a note', () {
      for (final text in ['look up {mutex}', '[ ] buy milk', '{"a": 1}', 'cards', '']) {
        expect(read(text), isNull, reason: text);
      }
    });
    test('broken ones say what is wrong, and nothing is taken', () {
      for (final text in [one.substring(0, 60), '{"cards": []}', '{"cards": [{"body": {"title": " "}}]}', '{"cards": [{"kind": "word"}]}', '{"cards": 5}']) {
        expect(() => read(text), throwsA(isA<BadCards>()), reason: text);
      }
    });
    test('the same cards twice come once', () async {
      const id = '0B7E1F0A-1111-4222-8333-444455556666';
      final deck = await open();
      final text = one.replaceFirst('{"kind"', '{"id": "$id", "kind"');
      expect(deck.add(text), 1);
      expect(deck.add(text), 0);
      expect(deck.inbox.last.id, id.toLowerCase());
      expect(deck.inbox.last.hasPlace, isTrue);
    });
  });
}
