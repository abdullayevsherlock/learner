import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/deck.dart';
import '../data/models.dart';
import '../look.dart';
import '../widgets/pieces.dart';
import 'review.dart';
import 'skim.dart';

/// One subcategory and its cards.
class SubScreen extends StatelessWidget {
  const SubScreen({super.key, required this.deck, required this.sub, required this.from});
  final Deck deck;
  final Sub sub;
  final Category from; // the category it was opened from; it may have two

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final cards = deck.cardsOf(sub);
    final other = [
      for (final p in sub.parents)
        if (p != from) p.name,
    ];
    void skim(int start) => Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => SkimScreen(title: sub.name, cards: cards, start: start),
      ),
    );
    return Ground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewPaddingOf(context).bottom),
          child: PageBody(
            bottom: cards.isEmpty
                ? null
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 18,
                    children: [
                      BigKey('Practise these', onTap: () => openReview(context, deck, cards)),
                      BigKey('Skim through', quiet: true, onTap: () => skim(0)),
                    ],
                  ),
            children: [
              Row(
                children: [
                  IconKey(LucideIcons.arrowLeft, label: 'Back', color: look.ink, onTap: () => Navigator.pop(context)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      from.name,
                      style: Letters.body.copyWith(fontWeight: FontWeight.w700, color: look.ink2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              PageTitle(sub.name, countOf(cards.length, 'card') + (other.isEmpty ? '' : '. Also in ${other.join(' and ')}')),
              const SizedBox(height: 18),
              if (cards.isEmpty)
                const Panel(
                  child: Padding(padding: EdgeInsets.all(20), child: Text('No cards here yet. Keep one from the Inbox, or tell Claude what to add.')),
                )
              else
                Panel(
                  child: Column(
                    children: [
                      for (final (i, card) in cards.indexed)
                        InkWell(
                          onTap: () => skim(i),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 62),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              border: i == 0 ? null : Border(top: BorderSide(color: look.cardInk.withValues(alpha: .1))),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(card.title, style: Letters.name),
                                      Text(
                                        card.uzbek ?? card.code ?? (card.answer.isEmpty ? card.from ?? '' : card.answer),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Letters.small.copyWith(color: look.cardInk2),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Icon(LucideIcons.chevronRight, size: 22, color: look.cardInk),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
