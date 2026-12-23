import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learner/data/deck.dart';
import 'package:learner/data/models.dart';
import 'package:learner/screens/review.dart';
import 'package:learner/screens/skim.dart';
import 'package:learner/widgets/flip_card.dart';
import 'package:learner/widgets/pieces.dart';

import 'helpers.dart';

/// Opens the first card of today's plan.
Future<Deck> startReview(WidgetTester t) async {
  final deck = await start(t);
  await tap(t, 'Start');
  expect(find.byType(ReviewScreen), findsOneWidget);
  return deck;
}

/// Opens a review of only these cards.
Future<void> review(WidgetTester t, Deck deck, Iterable<Flashcard> cards) async {
  openReview(t.element(find.text('Library')), deck, cards.toList());
  await settle(t);
}

/// Slowly, so it is a drag and not a flick.
Future<void> drag(WidgetTester t, Offset by, {Offset? from}) async {
  await t.timedDragFrom(from ?? t.getCenter(find.byType(FlipCard).first), by, const Duration(milliseconds: 700));
  await settle(t);
}

const up = Offset(0, -140), down = Offset(0, 140), older = Offset(90, 0), newer = Offset(-90, 0); // a thumb's move, not half of the screen

Future<void> tapCard(WidgetTester t) async {
  await t.tapAt(t.getCenter(find.byType(FlipCard).first) + const Offset(0, -230));
  await settle(t);
}

void main() {
  setUpAll(loadLetters);

  final meaning = find.text('To say a thought clearly, in good words.');
  Finder at(int n, Deck deck) => find.text('$n of ${deck.cards.length}');

  testWidgets('a card flips as many times as you like', (t) async {
    await startReview(t);
    expect(meaning, findsNothing);
    for (var i = 0; i < 3; i++) {
      await tapCard(t);
      expect(meaning, findsOneWidget);
      await tapCard(t);
      expect(meaning, findsNothing);
    }
    await tap(t, 'Flip');
    expect(meaning, findsOneWidget);
  });

  testWidgets('up is remembered, down stays in Today', (t) async {
    final deck = await startReview(t);
    await tap(t, 'Show answer');
    await drag(t, up);
    expect(deck.today, isNot(contains(deck.cards[0])));
    await tap(t, 'Show answer');
    await drag(t, down);
    expect(deck.today, contains(deck.cards[1]));
    expect(at(3, deck), findsOneWidget);
  });

  testWidgets('it can be answered with the front side up too, once the answer was seen', (t) async {
    final deck = await startReview(t);
    await tapCard(t);
    await tapCard(t);
    await drag(t, up);
    expect(at(2, deck), findsOneWidget);
  });

  testWidgets('a quick flick of the thumb is enough', (t) async {
    final deck = await startReview(t);
    await tap(t, 'Show answer');
    await t.flingFrom(const Offset(320, 600), const Offset(0, -60), 900);
    await settle(t);
    expect(at(2, deck), findsOneWidget);
  });

  testWidgets('a closed card is not answered, and a short drag springs back', (t) async {
    final deck = await startReview(t);
    await drag(t, up);
    await drag(t, down);
    expect(at(1, deck), findsOneWidget);
    await tap(t, 'Show answer');
    await drag(t, const Offset(0, -60));
    await drag(t, const Offset(0, 60));
    expect(at(1, deck), findsOneWidget);
    expect(deck.today.length, deck.cards.length);
  });

  testWidgets('sideways looks at old cards and changes nothing', (t) async {
    final deck = await startReview(t);
    await drag(t, older);
    expect(at(1, deck), findsOneWidget, reason: 'nothing is older than the first card');
    for (var i = 0; i < 2; i++) {
      await tap(t, 'Show answer');
      await drag(t, up);
    }
    final left = deck.today.length;

    await drag(t, older);
    expect(at(2, deck), findsOneWidget);
    await drag(t, older);
    expect(at(1, deck), findsOneWidget);
    expect(meaning, findsOneWidget, reason: 'it is as you left it');
    await tapCard(t);
    expect(meaning, findsNothing);
    await drag(t, down);
    expect(at(1, deck), findsOneWidget, reason: 'an old card is not answered again');

    await tap(t, 'Next');
    await drag(t, newer);
    expect(at(3, deck), findsOneWidget);
    await drag(t, newer);
    expect(at(3, deck), findsOneWidget, reason: 'the next cards are not shown before their time');
    expect(deck.today.length, left);
  });

  testWidgets('a tiny move sideways stays, and changing your mind in the middle comes back', (t) async {
    final deck = await start(t);
    await tap(t, 'Library');
    await tap(t, 'English');
    await tap(t, 'New words');
    await tap(t, 'candid');
    await drag(t, const Offset(40, 0));
    expect(find.text('2 of 3'), findsOneWidget);

    final finger = await t.startGesture(t.getCenter(find.byType(FlipCard).first));
    for (final dx in [40.0, 60.0, 60.0, -30.0, -40.0, -40.0]) {
      await finger.moveBy(Offset(dx, 0));
      await t.pump(const Duration(milliseconds: 30));
    }
    await finger.up();
    await settle(t);
    expect(find.text('2 of 3'), findsOneWidget);
    expect(deck.today.length, deck.cards.length);
  });

  testWidgets('a thought goes up, and never counts as forgotten', (t) async {
    final deck = await start(t);
    final thought = deck.cards.firstWhere((c) => c.kind == Kind.thought);
    await review(t, deck, [thought, deck.cards.first]);
    await drag(t, down);
    expect(find.text('1 of 2'), findsOneWidget);
    await drag(t, up);
    expect(find.text('2 of 2'), findsOneWidget);
    expect(deck.today, isNot(contains(thought)));
  });

  testWidgets('a swipe that starts on the write box still moves between cards', (t) async {
    final deck = await start(t);
    await review(t, deck, [deck.cards.first, deck.cards.firstWhere((c) => c.kind == Kind.say)]);
    await tap(t, 'Show answer');
    await drag(t, up);
    await drag(t, older, from: t.getCenter(find.byType(TextField)));
    expect(find.text('1 of 2'), findsOneWidget);
  });

  testWidgets('a card with much on it scrolls first, then goes', (t) async {
    final deck = await start(t);
    final long = Flashcard(id: 'long', sub: deck.subs.first, kind: Kind.question, title: 'Long', ask: 'Long?', answer: 'many words ' * 120);
    await review(t, deck, [long, deck.cards.first]);
    await tap(t, 'Show answer');
    await drag(t, const Offset(0, -200));
    expect(find.text('1 of 2'), findsOneWidget);
    for (var i = 0; i < 6; i++) {
      await drag(t, const Offset(0, -300));
    }
    expect(find.text('2 of 2'), findsOneWidget);
  });

  testWidgets('what you wrote is next to the good answer, and not on the next card', (t) async {
    final deck = await start(t);
    await review(t, deck, deck.cards.where((c) => c.kind == Kind.say));
    await t.tap(find.byType(TextField), warnIfMissed: false); // the box takes the tap for it
    await settle(t);
    expect(t.testTextInput.isVisible, isTrue);
    await t.enterText(find.byType(TextField), 'Same thing twice, same result');
    await tap(t, 'Compare');
    expect(find.text('Same thing twice, same result'), findsOneWidget);
    await tap(t, 'Got it');
    expect(find.text('Same thing twice, same result'), findsNothing);
  });

  testWidgets('with the keyboard open, the card still fits', (t) async {
    final deck = await start(t, size: const Size(360, 640), letters: 1.3);
    await review(t, deck, [deck.cards.firstWhere((c) => c.kind == Kind.say)]);
    t.view.viewInsets = const FakeViewPadding(bottom: 560);
    t.view.padding = const FakeViewPadding(top: 80);
    await settle(t);
    expect(find.text('Compare'), findsOneWidget);
  });

  testWidgets('the word is heard from the same place on both sides, near the right thumb', (t) async {
    await startReview(t);
    final big = find.byWidgetPredicate((w) => w is SoundKey && w.big);
    final front = t.getRect(big);
    expect(front.center.dx, greaterThan(411 * .75));
    expect(front.center.dy, greaterThan(914 * .7));
    await tap(t, 'Show answer');
    expect(t.getRect(big), front);
    expect(find.byType(SoundKey), findsNWidgets(3), reason: 'the word, the meaning, the example');
  });

  testWidgets('on an English word: Uzbek first and biggest, then the meaning, then the example', (t) async {
    await startReview(t);
    await tap(t, 'Show answer');
    final uzbek = find.text('fikrni aniq ifodalash'), example = find.textContaining('I know the answer');
    expect(t.getTopLeft(uzbek).dy, lessThan(t.getTopLeft(meaning).dy));
    expect(t.getTopLeft(meaning).dy, lessThan(t.getTopLeft(example).dy));
    expect(t.widget<Text>(uzbek).style!.fontSize, greaterThan(t.widget<Text>(meaning).style!.fontSize! * 1.5));
  });

  testWidgets('skimming a set starts at the tapped card and counts nothing', (t) async {
    final deck = await start(t);
    await tap(t, 'Library');
    await tap(t, 'English');
    await tap(t, 'New words');
    await tap(t, 'candid');
    expect(find.byType(SkimScreen), findsOneWidget);
    expect(find.text('2 of 3'), findsOneWidget);
    await drag(t, newer);
    expect(find.text('3 of 3'), findsOneWidget);
    await tapCard(t);
    expect(find.text('istar-istamas'), findsOneWidget);
    await drag(t, up);
    await drag(t, older);
    await drag(t, older);
    expect(find.text('1 of 3'), findsOneWidget);
    expect(deck.today.length, deck.cards.length);
  });

  testWidgets('a subcategory with two parents shows under both, and its cards count once', (t) async {
    const a = Category(id: 'a', name: 'First', emoji: '💻', colour: 2), b = Category(id: 'b', name: 'Second', emoji: '🎨', colour: 3);
    const both = Sub(id: 's', name: 'Shared', parents: [a, b]);
    const card = Flashcard(id: 'c', sub: both, kind: Kind.question, title: 'One card', ask: 'Why?', answer: 'Because.');
    await start(t, cards: Deck(categories: const [a, b], subs: const [both], cards: const [card]));
    await tap(t, 'Library');
    expect(find.text('Shared'), findsNothing);
    await tap(t, 'First');
    await tap(t, 'Second');
    expect(find.text('Shared'), findsNWidgets(2));
    await tap(t, 'Shared');
    expect(find.text('1 card. Also in First'), findsOneWidget);
  });

  testWidgets('finishing everything says so, and starting over brings it back', (t) async {
    final deck = await start(t);
    for (final c in deck.cards) {
      deck.grade(c, Grade.good);
    }
    await settle(t);
    expect(find.text('Done for today'), findsOneWidget);
    await tap(t, 'Start over');
    expect(find.text('Today’s plan'), findsOneWidget);
  });
}
