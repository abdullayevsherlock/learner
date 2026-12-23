import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/deck.dart';
import '../data/models.dart';
import '../look.dart';
import '../widgets/pieces.dart';
import 'review.dart';

/// Today's plan: the week on top, what is inside, and one button.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.deck});
  final Deck deck;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: deck,
    builder: (context, _) {
      final cards = deck.today, minutes = minutesFor(cards);
      if (cards.isEmpty) {
        return PageBody(
          bottom: BigKey('Start over', quiet: true, onTap: deck.startOver),
          children: [
            const PageTitle('Done for today', 'Nothing left to review'),
            const SizedBox(height: 18),
            _Week(before: deck.lastSixDays, doneToday: true),
          ],
        );
      }
      return PageBody(
        bottom: BigKey(deck.startedToday ? 'Go on' : 'Start', onTap: () => openReview(context, deck, cards)),
        children: [
          PageTitle('Today’s plan', '${countOf(cards.length, 'card')}, about ${countOf(minutes, 'minute')}'),
          const SizedBox(height: 18),
          _Week(before: deck.lastSixDays, doneToday: false),
          const SizedBox(height: 18),
          for (final (i, kind) in Kind.values.where((k) => cards.any((c) => c.kind == k)).indexed) ...[
            if (i > 0) const SizedBox(height: 12),
            _PlanRow(kind, [for (final c in cards) if (c.kind == kind) c]),
          ],
        ],
      );
    },
  );
}

class _PlanRow extends StatelessWidget {
  const _PlanRow(this.kind, this.cards);
  final Kind kind;
  final List<Flashcard> cards;

  @override
  Widget build(BuildContext context) {
    final thought = kind == Kind.thought;
    final names = {for (final c in cards) c.sub.home.name};
    return Panel(
      child: BandRow(
        category: cards.first.sub.home,
        title: kind.title,
        line: thought
            ? 'To read again, no answer needed'
            : (names.length > 3 ? '${names.length} categories' : names.join(', ')),
        trailing: thought ? null : Text('${cards.length}', style: Letters.count),
      ),
    );
  }
}

/// The last six days and today.
class _Week extends StatelessWidget {
  const _Week({required this.before, required this.doneToday});
  final List<bool> before;
  final bool doneToday;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), now = DateTime.now();
    final done = [...before, doneToday];
    return Semantics(
      label: '${before.where((d) => d).length} of the last 6 days done',
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final (i, day) in done.indexed)
            Column(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: day ? look.ink : (i == 6 ? null : look.ink.withValues(alpha: .09)),
                    border: i == 6 && !day ? Border.all(color: look.ink, width: 2.5) : null,
                    borderRadius: BorderRadius.circular(Corner.button),
                  ),
                  child: day ? Icon(LucideIcons.check, size: 18, color: look.ground.last) : null,
                ),
                const SizedBox(height: 6),
                Text(
                  'MTWTFSS'[DateTime(now.year, now.month, now.day - 6 + i).weekday - 1],
                  style: Letters.small.copyWith(fontSize: 13, fontWeight: FontWeight.w700, color: i == 6 ? look.ink : look.ink2),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
