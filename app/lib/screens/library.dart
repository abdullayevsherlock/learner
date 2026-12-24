import 'package:flutter/material.dart';

import '../data/deck.dart';
import '../data/models.dart';
import '../look.dart';
import '../widgets/pieces.dart';
import 'sub.dart';

/// Every category as a tree that opens in place.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, required this.deck});
  final Deck deck;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final Set<String> _open = {};

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.deck,
    builder: (context, _) => PageBody(
      children: [
        PageTitle('Library', countOf(widget.deck.cards.length, 'card')),
        const SizedBox(height: 18),
        for (final (i, category) in widget.deck.categories.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          _Branch(
            deck: widget.deck,
            category: category,
            open: _open.contains(category.id),
            onTap: () => setState(() => _open.remove(category.id) || _open.add(category.id)),
          ),
        ],
      ],
    ),
  );
}

class _Branch extends StatelessWidget {
  const _Branch({required this.deck, required this.category, required this.open, required this.onTap});
  final Deck deck;
  final Category category;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final cards = deck.cardsIn(category), due = deck.dueOf(cards);
    return Panel(
      child: Column(
        children: [
          Semantics(
            button: true,
            expanded: open,
            child: BandRow(
              category: category,
              title: category.name,
              line: countOf(cards.length, 'card'),
              onTap: onTap,
              trailing: Row(
                children: [
                  if (due > 0) DuePill(due),
                  const SizedBox(width: 12),
                  TurningArrow(open: open),
                ],
              ),
            ),
          ),
          Unfold(
            open: open,
            child: Column(
              children: [
                for (final sub in deck.subsOf(category))
                  InkWell(
                    onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => SubScreen(deck: deck, sub: sub, from: category))),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 50),
                      padding: const EdgeInsets.fromLTRB(80, 8, 16, 8),
                      decoration: BoxDecoration(border: Border(top: BorderSide(color: look.cardInk.withValues(alpha: .1)))),
                      child: Row(
                        children: [
                          Expanded(child: Text(sub.name, style: Letters.body.copyWith(fontWeight: FontWeight.w700))),
                          Text('${deck.cardsOf(sub).length}', style: Letters.small.copyWith(color: look.cardInk2)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
