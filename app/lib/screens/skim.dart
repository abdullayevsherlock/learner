import 'dart:math';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/models.dart';
import '../data/voice.dart';
import '../look.dart';
import '../widgets/card_pages.dart';
import '../widgets/card_view.dart';
import '../widgets/pieces.dart';

/// Goes through a set of cards freely: left and right, no answers, nothing is counted.
class SkimScreen extends StatefulWidget {
  const SkimScreen({super.key, required this.title, required this.cards, this.start = 0});
  final String title;
  final List<Flashcard> cards;
  final int start;

  @override
  State<SkimScreen> createState() => _SkimScreenState();
}

class _SkimScreenState extends State<SkimScreen> {
  late final _pages = PageController(initialPage: widget.start);
  late final _memory = [for (final _ in widget.cards) CardMemory()];
  late int _on = widget.start;

  @override
  void dispose() {
    stopTalking();
    _pages.dispose();
    for (final m in _memory) {
      m.dispose();
    }
    super.dispose();
  }

  void _go(int to) => _pages.animateToPage(to, duration: Move.open, curve: Move.out);

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), cards = widget.cards;
    return Ground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Builder(
          builder: (context) {
            final edge = MediaQuery.paddingOf(context);
            return Padding(
              padding: EdgeInsets.only(top: edge.top + 10, bottom: max(12, edge.bottom + 2)),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        IconKey(LucideIcons.arrowLeft, label: 'Back', color: look.ink, onTap: () => Navigator.pop(context)),
                        const SizedBox(width: 14),
                        Expanded(child: Text(widget.title, style: Letters.name)),
                        Text('${_on + 1} of ${cards.length}', style: Letters.small.copyWith(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: CardPages(
                      controller: _pages,
                      count: cards.length,
                      card: (i) => CardView(card: cards[i], memory: _memory[i], onChanged: () => setState(() {})),
                      onPage: (i) {
                        stopTalking();
                        FocusScope.of(context).unfocus();
                        setState(() => _on = i);
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ThreeKeys(
                      left: 'Previous',
                      leftIcon: LucideIcons.arrowLeft,
                      onLeft: _on > 0 ? () => _go(_on - 1) : null,
                      onMiddle: cards[_on].kind == Kind.thought ? null : () => setState(_memory[_on].turn),
                      right: 'Next',
                      rightIcon: LucideIcons.arrowRight,
                      onRight: _on < cards.length - 1 ? () => _go(_on + 1) : null,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
