import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learner/data/deck.dart';
import 'package:learner/data/models.dart';
import 'package:learner/look.dart';
import 'package:learner/main.dart';
import 'package:learner/screens/review.dart';
import 'package:learner/widgets/flip_card.dart';

/// The real letters, so a text that does not fit is found here.
Future<void> loadLetters() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(rootBundle.load('assets/fonts/$f.ttf'));
    }
    await loader.load();
  }

  await load(Letters.rounded, ['MPLUSRounded1c-Medium', 'MPLUSRounded1c-Bold', 'MPLUSRounded1c-ExtraBold']);
  await load(Letters.book, ['Literata-600', 'Literata-650']);
}

Future<Deck> start(WidgetTester t, {Size size = const Size(411, 914), double letters = 1, Brightness light = Brightness.dark}) async {
  t.view.physicalSize = size * 2;
  t.view.devicePixelRatio = 2;
  t.view.padding = const FakeViewPadding(top: 80, bottom: 48);
  t.view.viewPadding = const FakeViewPadding(top: 80, bottom: 48);
  t.platformDispatcher.platformBrightnessTestValue = light;
  t.platformDispatcher.textScaleFactorTestValue = letters;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
  final deck = Deck();
  await t.pumpWidget(LearnerApp(deck: deck));
  await t.pump();
  return deck;
}

/// The picture cards move forever, so waiting for everything to stop is not possible.
Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tap(WidgetTester t, String text) async {
  await t.tap(find.text(text).last);
  await settle(t);
}

/// Opens the first card of today's plan.
Future<Deck> startReview(WidgetTester t) async {
  final deck = await start(t);
  await tap(t, 'Start');
  expect(find.byType(ReviewScreen), findsOneWidget);
  return deck;
}

Future<void> drag(WidgetTester t, double dx) async {
  await t.timedDrag(find.byType(FlipCard), Offset(dx, 0), const Duration(milliseconds: 600));
  await settle(t);
}

void main() {
  setUpAll(loadLetters);

  for (final (name, size) in [('phone', const Size(411, 914)), ('small phone', const Size(360, 640))]) {
    for (final letters in [1.0, 1.3]) {
      for (final light in Brightness.values) {
        testWidgets('everything fits: $name, letters x$letters, ${light.name}', (t) async {
          final deck = await start(t, size: size, letters: letters, light: light);
          final total = deck.cards.length;

          await tap(t, 'Library');
          for (final c in deck.categories) {
            await t.scrollUntilVisible(find.text(c.name), 80, scrollable: find.byType(Scrollable).hitTestable().first);
            await settle(t);
            await tap(t, c.name);
          }
          await tap(t, 'Inbox');
          await tap(t, 'Progress');
          await tap(t, 'Today');

          await tap(t, 'Start');
          for (final (i, card) in deck.cards.indexed) {
            expect(find.text('${i + 1} of $total'), findsOneWidget);
            if (card.kind == Kind.thought) {
              await tap(t, 'Next');
              continue;
            }
            await tap(t, card.kind == Kind.say ? 'Compare' : 'Show answer');
            await tap(t, i.isEven ? 'Got it' : 'Forgot');
          }
          expect(find.text('Done for now'), findsOneWidget);
        });
      }
    }
  }

  testWidgets('the line at the bottom of a card keeps its distance from the edge', (t) async {
    await startReview(t);
    final edge = t.getRect(find.byType(FlipCard)).bottom;
    expect(edge - t.getRect(find.text('Say what it means, then check yourself.')).bottom, closeTo(22, 1));
    await tap(t, 'Show answer');
    expect(edge - t.getRect(find.text('Sample card')).bottom, closeTo(22, 1));
  });

  testWidgets('a closed card does not swipe', (t) async {
    final deck = await startReview(t);
    await drag(t, 250);
    expect(find.text('1 of ${deck.cards.length}'), findsOneWidget);
  });

  testWidgets('a short drag springs back', (t) async {
    final deck = await startReview(t);
    await tap(t, 'Show answer');
    await drag(t, 60);
    expect(find.text('1 of ${deck.cards.length}'), findsOneWidget);
    expect(deck.today, contains(deck.cards.first));
  });

  testWidgets('right is remembered, left stays in Today', (t) async {
    final deck = await startReview(t);
    await tap(t, 'Show answer');
    await drag(t, 200);
    expect(deck.today, isNot(contains(deck.cards[0])));
    await tap(t, 'Show answer');
    await drag(t, -200);
    expect(deck.today, contains(deck.cards[1]));
    expect(find.text('3 of ${deck.cards.length}'), findsOneWidget);
  });

  testWidgets('what you wrote is shown next to the good answer, and not on the next card', (t) async {
    final deck = await start(t);
    final says = [for (final c in deck.cards) if (c.kind == Kind.say) c];
    openReview(t.element(find.text('Start')), deck, says);
    await settle(t);
    await t.enterText(find.byType(TextField), 'Same thing twice, same result');
    await tap(t, 'Compare');
    expect(find.text('Same thing twice, same result'), findsOneWidget);
    await tap(t, 'Got it');
    expect(find.text('Same thing twice, same result'), findsNothing);
  });

  testWidgets('with the keyboard open, the card still fits', (t) async {
    final deck = await start(t, size: const Size(360, 640), letters: 1.3);
    openReview(t.element(find.text('Library')), deck, [deck.cards.firstWhere((c) => c.kind == Kind.say)]);
    await settle(t);
    t.view.viewInsets = const FakeViewPadding(bottom: 560);
    t.view.padding = const FakeViewPadding(top: 80);
    await settle(t);
    expect(find.text('Compare'), findsOneWidget);
  });

  testWidgets('a subcategory with two parents shows under both, and its cards count once', (t) async {
    final deck = await start(t, size: const Size(411, 1600));
    await tap(t, 'Library');
    expect(find.text('${deck.cards.length} cards'), findsOneWidget);
    expect(find.text('System design'), findsNothing);
    await tap(t, 'Backend');
    expect(find.text('System design'), findsOneWidget);
    await tap(t, 'Big tech');
    expect(find.text('System design'), findsNWidgets(2));
    await tap(t, 'System design');
    expect(find.text('1 card. Also in Backend'), findsOneWidget);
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
