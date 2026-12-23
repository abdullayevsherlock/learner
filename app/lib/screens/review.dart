import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/deck.dart';
import '../data/models.dart';
import '../look.dart';
import '../widgets/card_faces.dart';
import '../widgets/flip_card.dart';
import '../widgets/pieces.dart';

void openReview(BuildContext context, Deck deck, List<Flashcard> cards) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ReviewScreen(deck: deck, cards: cards)));

/// Goes through some cards, one by one.
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.deck, required this.cards});
  final Deck deck;
  final List<Flashcard> cards;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late List<Flashcard> _cards = widget.cards;
  final List<Flashcard> _forgotten = [];
  int _at = 0, _remembered = 0;

  // The card on the screen.
  bool _open = false;
  final _typed = TextEditingController();
  final Set<int> _said = {};
  var _card = GlobalKey<FlipCardState>();

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _show() {
    FocusScope.of(context).unfocus();
    HapticFeedback.lightImpact();
    setState(() => _open = true);
  }

  void _next(Grade grade) {
    final card = _cards[_at];
    widget.deck.grade(card, grade);
    setState(() {
      if (grade == Grade.forgot) _forgotten.add(card);
      if (grade == Grade.good) _remembered++;
      _at++;
      _resetCard();
    });
  }

  void _again() => setState(() {
    _cards = [..._forgotten];
    _forgotten.clear();
    _at = _remembered = 0;
    _resetCard();
  });

  void _resetCard() {
    _open = false;
    _typed.clear();
    _said.clear();
    _card = GlobalKey();
  }

  @override
  Widget build(BuildContext context) => Ground(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      body: Builder(
        builder: (context) {
          final edge = MediaQuery.paddingOf(context);
          return Padding(
            padding: EdgeInsets.fromLTRB(20, edge.top + 10, 20, max(20, edge.bottom + 10)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Head(at: _at, of: _cards.length),
                const SizedBox(height: 16),
                if (_at < _cards.length) ..._review(_cards[_at]) else ..._done(),
              ],
            ),
          );
        },
      ),
    ),
  );

  List<Widget> _review(Flashcard card) {
    final thought = card.kind == Kind.thought, writes = thought || card.kind == Kind.say;
    void leave(Grade grade) => _card.currentState?.leave(grade);
    return [
      Expanded(
        child: FlipCard(
          key: _card,
          open: _open,
          canSwipe: _open,
          onGone: _next,
          front: GestureDetector(onTap: writes ? null : _show, child: CardFront(card: card, typed: _typed)),
          back: thought
              ? null
              : CardBack(
                  card: card,
                  typed: _typed.text.trim(),
                  said: _said,
                  onSaid: (i) => setState(() => _said.remove(i) || _said.add(i)),
                ),
        ),
      ),
      const SizedBox(height: 16),
      ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 66),
        child: thought
            ? BigKey('Next', onTap: () => leave(Grade.seen))
            : _open
            ? _Answers(onAnswer: leave)
            : BigKey(card.kind == Kind.say ? 'Compare' : 'Show answer', onTap: _show),
      ),
    ];
  }

  List<Widget> _done() {
    final look = Look.of(context), left = _forgotten.length;
    Widget chip(IconData icon, Color colour, String text) => Panel(
      radius: Corner.pill,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [Icon(icon, size: 22, color: colour), Text(text, style: const TextStyle(fontWeight: FontWeight.w700))],
        ),
      ),
    );
    return [
      const Spacer(),
      Text(widget.deck.today.isEmpty ? 'Done for today' : 'Done for now', style: Letters.title),
      const SizedBox(height: 18),
      Text(
        left == 0 ? 'Nothing slipped.' : '${countOf(left, 'card')} ${left == 1 ? 'stays' : 'stay'} in Today.',
        style: Letters.body.copyWith(fontSize: 18, color: look.ink2),
      ),
      const SizedBox(height: 18),
      Wrap(
        spacing: 8,
        runSpacing: 12,
        children: [
          if (_remembered > 0) chip(LucideIcons.check, look.good, '$_remembered remembered'),
          if (left > 0) chip(LucideIcons.undo2, look.bad, '$left forgotten'),
        ],
      ),
      const Spacer(),
      BigKey('Back', onTap: () => Navigator.pop(context)),
      if (left > 0) ...[const SizedBox(height: 18), BigKey(left == 1 ? 'Do the forgotten one again' : 'Do the forgotten ones again', quiet: true, onTap: _again)],
    ];
  }
}

/// Close, how far you are, and the count.
class _Head extends StatelessWidget {
  const _Head({required this.at, required this.of});
  final int at, of;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), quiet = look.ink.withValues(alpha: .16);
    return Row(
      children: [
        IconKey(LucideIcons.x, label: 'Stop and go back', color: look.ink, onTap: () => Navigator.pop(context)),
        const SizedBox(width: 14),
        Expanded(
          child: of > 24
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(value: at / of, minHeight: 7, color: look.ink, backgroundColor: quiet),
                )
              : Row(
                  spacing: of > 10 ? 3 : 5,
                  children: [
                    for (var i = 0; i < of; i++)
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          height: 7,
                          decoration: BoxDecoration(
                            color: i < at ? look.ink : (i == at ? look.ink.withValues(alpha: .45) : quiet),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(width: 14),
        Text('${min(at + 1, of)} of $of', style: Letters.small.copyWith(fontWeight: FontWeight.w700)),
      ],
    );
  }
}

/// Swiping is the way to answer; these two do the same for a tap.
class _Answers extends StatelessWidget {
  const _Answers({required this.onAnswer});
  final ValueChanged<Grade> onAnswer;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    const style = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
    Widget side(Grade grade, List<Widget> children) => InkWell(
      onTap: () => onAnswer(grade),
      borderRadius: BorderRadius.circular(Corner.button),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
        child: Row(spacing: 8, children: children),
      ),
    );
    return Material(
      type: MaterialType.transparency,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          side(Grade.forgot, [Icon(LucideIcons.arrowLeft, size: 22, color: look.ink), const Text('Forgot', style: style)]),
          Flexible(
            child: Text('Swipe the card', textAlign: TextAlign.center, style: Letters.small.copyWith(color: look.ink2)),
          ),
          side(Grade.good, [const Text('Got it', style: style), Icon(LucideIcons.arrowRight, size: 22, color: look.ink)]),
        ],
      ),
    );
  }
}
