import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/deck.dart';
import '../data/models.dart';
import '../look.dart';
import '../widgets/pieces.dart';
import 'review.dart';

/// Today's plan: the week on top, what is inside, and one button.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.deck, required this.onInbox});
  final Deck deck;
  final VoidCallback onInbox;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: deck,
    builder: (context, _) {
      final cards = deck.today, minutes = minutesFor(cards), waiting = deck.inbox.length;
      if (cards.isEmpty) {
        return PageBody(
          bottom: waiting == 0 ? null : BigKey('Open Inbox', quiet: deck.cards.isNotEmpty, onTap: onInbox),
          children: [
            PageTitle(deck.startedToday ? 'Done for today' : (deck.cards.isEmpty ? 'No cards yet' : 'A free day'), deck.startedToday ? 'Nothing left to review' : 'Nothing to review yet'),
            const SizedBox(height: 18),
            _Week(deck.week),
            if (waiting > 0) ...[
              const SizedBox(height: 18),
              Panel(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text('${countOf(waiting, 'new card')} ${waiting == 1 ? 'waits' : 'wait'} in the Inbox. Keep the good ones, and they come here.'),
                ),
              ),
            ],
          ],
        );
      }
      return PageBody(
        bottom: BigKey(deck.startedToday ? 'Go on' : 'Start', onTap: () => openReview(context, deck, cards)),
        children: [
          PageTitle('Today’s plan', '${countOf(cards.length, 'card')}, about ${countOf(minutes, 'minute')}'),
          const SizedBox(height: 18),
          _Week(deck.week),
          const SizedBox(height: 18),
          for (final (i, kind) in Kind.values.where((k) => cards.any((c) => c.kind == k)).indexed) ...[
            if (i > 0) const SizedBox(height: 12),
            _PlanRow(kind, [for (final c in cards) if (c.kind == kind) c]),
          ],
          if (deck.waiting > 0) ...[
            const SizedBox(height: 18),
            Text(
              '${countOf(deck.waiting, 'more new card')} will come in the next days.',
              style: Letters.small.copyWith(color: Look.of(context).ink2),
            ),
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
  const _Week(this.days);
  final List<(DateTime, bool)> days;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Semantics(
      label: '${days.where((d) => d.$2).length} of the last 7 days done',
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final (i, (date, day)) in days.indexed)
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
                  'MTWTFSS'[date.weekday - 1],
                  style: Letters.small.copyWith(fontSize: 13, fontWeight: FontWeight.w700, color: i == 6 ? look.ink : look.ink2),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
