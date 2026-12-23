import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
                  AnimatedRotation(
                    turns: open ? .5 : 0,
                    duration: Move.open,
                    curve: Move.out,
                    child: Icon(LucideIcons.chevronDown, size: 22, color: look.cardInk),
                  ),
                ],
              ),
            ),
          ),
          _Unfold(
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

/// Opens and closes its child by height.
class _Unfold extends StatelessWidget {
  const _Unfold({required this.open, required this.child});
  final bool open;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: open ? 1 : 0),
    duration: Move.open,
    curve: Move.out,
    child: child,
    builder: (context, height, child) => height == 0
        ? const SizedBox(width: double.infinity)
        : ClipRect(child: Align(alignment: Alignment.topCenter, heightFactor: height, child: child)),
  );
}
