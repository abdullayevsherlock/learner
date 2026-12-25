import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learner/data/deck.dart';
import 'package:learner/data/starter.dart';
import 'package:learner/widgets/flip_card.dart';

import 'helpers.dart';

Deck newDeck() => Deck(categories: starterCategories, subs: starterSubs, cards: starterCards);

Future<void> swipe(WidgetTester t, double dy) async {
  await t.timedDragFrom(t.getCenter(find.byType(FlipCard)), Offset(0, dy), const Duration(milliseconds: 700));
  await settle(t);
}

void main() {
  setUpAll(loadLetters);

  testWidgets('from the first start to the first review', (t) async {
    final deck = await start(t, cards: newDeck());
    expect(find.text('No cards yet'), findsOneWidget);
    await tap(t, 'Open Inbox');
    expect(find.text('20 new cards'), findsOneWidget);
    await tap(t, 'Look through them');
    await swipe(t, -140);
    expect(deck.cards.single.title, 'articulate');
    expect(find.text('Kept in New words'), findsOneWidget);
    await swipe(t, 140);
    expect(deck.inbox.length, 18);
    expect(find.text('1 of 18'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Stop and go back'));
    await settle(t);
    await tap(t, 'Today');
    expect(find.text('Today’s plan'), findsOneWidget);
    await tap(t, 'Start');
    await tap(t, 'Show answer');
    await tap(t, 'Got it');
    expect(find.text('Done for today'), findsOneWidget);
  });

  testWidgets('sideways looks at the others, and the sure ones can be kept first', (t) async {
    final deck = await start(t, cards: newDeck());
    final names = deck.inbox.map((c) => c.title).toList();
    Future<void> sideways(double dx) async {
      await t.timedDragFrom(t.getCenter(find.byType(FlipCard).first), Offset(dx, 0), const Duration(milliseconds: 700));
      await settle(t);
    }

    await tap(t, 'Open Inbox');
    await tap(t, 'Look through them');
    await sideways(-90);
    await sideways(-90);
    expect(find.text('3 of 20'), findsOneWidget);
    expect(deck.inbox.length, 20, reason: 'looking decides nothing');
    await swipe(t, -140);
    expect(deck.cards.single.title, names[2]);
    expect(find.text('3 of 19'), findsOneWidget, reason: 'the next one took its place');

    await sideways(90);
    await swipe(t, 140);
    expect(deck.inbox.map((c) => c.title), isNot(contains(names[1])));
    await sideways(90);
    expect(find.text('1 of 18'), findsOneWidget);
    expect(find.text(names[0]), findsWidgets, reason: 'the first one still waits');

    for (final back in [names[1], names[2]]) {
      await t.tap(find.bySemanticsLabel('Undo'));
      await settle(t);
      expect(deck.inbox.map((c) => c.title), contains(back));
    }
    expect(find.text('3 of 20'), findsOneWidget);
    expect(deck.cards, isEmpty);
    expect(find.bySemanticsLabel('Undo'), findsNothing);
  });

  testWidgets('a tap on a topic shows only its cards', (t) async {
    final deck = await start(t, cards: newDeck());
    await tap(t, 'Open Inbox');
    await tap(t, 'Books');
    expect(find.text('1 of 2'), findsOneWidget);
    expect(find.text('Books, Quotes'), findsOneWidget);
    await tap(t, 'Keep');
    expect(find.text('Books, Summaries'), findsOneWidget);
    await tap(t, 'Drop');
    expect(find.text('Books: all sorted'), findsOneWidget);
    await tap(t, 'Back');
    expect(deck.inbox.length, 18);
    expect(find.text('Books'), findsNothing, reason: 'nothing new is left there');
    await tap(t, 'SWE');
    expect(find.text('1 of 10'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Stop and go back'));
    await settle(t);
    await tap(t, 'Look through them');
    expect(find.text('1 of 18'), findsOneWidget);
  });

  testWidgets('deciding the last one shows the one before it; leaving keeps the rest in the inbox', (t) async {
    final deck = await start(t, cards: Deck(categories: starterCategories, subs: starterSubs, cards: starterCards.take(3).toList()));
    await tap(t, 'Open Inbox');
    await tap(t, 'Look through them');
    for (var i = 0; i < 2; i++) {
      await t.timedDragFrom(t.getCenter(find.byType(FlipCard).first), const Offset(-90, 0), const Duration(milliseconds: 700));
      await settle(t);
    }
    await tap(t, 'Keep');
    expect(find.text('2 of 2'), findsOneWidget);
    await tap(t, 'Drop');
    expect(find.text('1 of 1'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Stop and go back'));
    await settle(t);
    expect(find.text('1 new card'), findsOneWidget);
    expect(deck.inbox.single.title, 'articulate');
    await tap(t, 'Look through them');
    await tap(t, 'Keep');
    expect(find.text('All sorted'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Undo'));
    await settle(t);
    expect(find.text('1 of 1'), findsOneWidget);
    expect(find.byType(FlipCard), findsOneWidget);
  });

  testWidgets('undo puts the card back in front of you', (t) async {
    final deck = await start(t, cards: newDeck());
    await tap(t, 'Open Inbox');
    await tap(t, 'Look through them');
    await tap(t, 'Drop');
    expect(deck.inbox.length, 19);
    await t.tap(find.bySemanticsLabel('Undo'));
    await settle(t);
    expect(deck.inbox.length, 20);
    expect(find.text('1 of 20'), findsOneWidget);
  });

  testWidgets('a card without a place asks for one before it is kept', (t) async {
    final deck = await start(t, cards: Deck(categories: starterCategories, subs: starterSubs));
    await tap(t, 'Inbox');
    deck.add('{"cards": [{"kind": "question", "body": {"title": "Mutex", "ask": "What is it?", "answer": "A lock."}}]}');
    await settle(t);
    await tap(t, 'Look through them');
    await tap(t, 'Keep');
    expect(find.text('Where does it belong?'), findsOneWidget);
    await t.tapAt(const Offset(200, 20)); // next to the sheet: nothing chosen
    await settle(t);
    expect(find.text('1 of 1'), findsOneWidget);
    expect(deck.cards, isEmpty);
    await tap(t, 'Keep');
    await tap(t, 'Go');
    expect(deck.cards.single.sub.name, 'Go');
    expect(find.text('All sorted'), findsOneWidget);
  });

  testWidgets('"+" saves a note; closing it keeps what was written', (t) async {
    final deck = await start(t);
    Future<void> plus() async {
      await t.tap(find.bySemanticsLabel('Add'));
      await settle(t);
    }

    await plus();
    await tap(t, 'Save to Inbox');
    expect(find.text('Write something first.'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'what is a mutex');
    await t.tapAt(const Offset(200, 20));
    await settle(t);
    expect(deck.notes, isEmpty);
    await plus();
    expect(find.text('what is a mutex'), findsOneWidget);
    await tap(t, 'Save to Inbox');
    expect(deck.notes.single.text, 'what is a mutex');

    await tap(t, 'Inbox');
    await tap(t, 'what is a mutex');
    await t.enterText(find.byType(TextField), 'what is a mutex in Go');
    await tap(t, 'Save');
    expect(deck.notes.single.text, 'what is a mutex in Go');
    await tap(t, 'what is a mutex in Go');
    await tap(t, 'Delete the note');
    expect(deck.notes, isEmpty);
  });

  testWidgets('broken pasted cards say so, and the text stays', (t) async {
    await start(t);
    await t.tap(find.bySemanticsLabel('Add'));
    await settle(t);
    await t.enterText(find.byType(TextField), '{"cards": [{"kind": "wo');
    await tap(t, 'Save to Inbox');
    expect(find.text('These cards are cut off or broken. Copy them again.'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('a card with almost nothing on it still shows', (t) async {
    final deck = await start(t);
    for (final kind in ['word', 'picture', 'question', 'say', 'thought', 'riddle']) {
      deck.add('{"cards": [{"kind": "$kind", "sub": "Go", "body": {"title": "Only a title", "answer": 5}}]}');
    }
    await tap(t, 'Inbox');
    await tap(t, 'Look through them');
    for (var i = 0; i < 6; i++) {
      await t.tapAt(t.getCenter(find.byType(FlipCard)) + const Offset(0, -230));
      await settle(t);
      await tap(t, 'Keep');
    }
    expect(find.text('All sorted'), findsOneWidget);
  });

  for (final (size, letters) in [(const Size(411, 914), 1.0), (const Size(360, 640), 1.3)]) {
    testWidgets('the inbox, every new card and the sheets fit: ${size.width.toInt()}, letters x$letters', (t) async {
      final deck = await start(t, cards: newDeck(), size: size, letters: letters);
      deck.add('a long note ' * 30);
      await tap(t, 'Inbox');
      await tap(t, 'Look through them');
      await tap(t, 'Place');
      expect(find.text('Where does it belong?'), findsOneWidget);
      await t.tapAt(const Offset(200, 20));
      await settle(t);
      for (var i = 0; i < 20; i++) {
        await t.tapAt(t.getCenter(find.byType(FlipCard)) + const Offset(0, -100));
        await settle(t);
        await tap(t, 'Keep');
      }
      await tap(t, 'Back');
      t.view.viewInsets = const FakeViewPadding(bottom: 560);
      await t.tap(find.bySemanticsLabel('Add'), warnIfMissed: false);
      await settle(t);
      t.view.resetViewInsets();
    });
  }
}
