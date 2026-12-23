import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learner/data/models.dart';
import 'package:learner/screens/skim.dart';

import 'helpers.dart';

/// Walks through every screen and both sides of every card. A text that does not fit fails the test.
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

  for (final (name, size, letters) in [('phone', const Size(411, 914), 1.0), ('small phone, big letters', const Size(360, 640), 1.3)]) {
    testWidgets('both sides of every card fit while skimming: $name', (t) async {
      final deck = await start(t, size: size, letters: letters);
      Navigator.of(t.element(find.text('Library'))).push(MaterialPageRoute<void>(builder: (_) => SkimScreen(title: 'All', cards: deck.cards)));
      await settle(t);
      for (final (i, card) in deck.cards.indexed) {
        expect(find.text('${i + 1} of ${deck.cards.length}'), findsOneWidget);
        if (card.kind != Kind.thought) await tap(t, 'Flip');
        if (i < deck.cards.length - 1) await tap(t, 'Next');
      }
    });
  }
}
