import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/deck.dart';
import '../data/models.dart';
import '../data/voice.dart';
import '../look.dart';
import '../widgets/card_pages.dart';
import '../widgets/card_view.dart';
import '../widgets/flip_card.dart';
import '../widgets/pieces.dart';

void openReview(BuildContext context, Deck deck, List<Flashcard> cards) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ReviewScreen(deck: deck, cards: cards)));

/// Reviews some cards, one by one. Up is "got it", down is "forgot".
/// Left and right only look: at the cards already answered, and back to the one that is next.
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.deck, required this.cards});
  final Deck deck;
  final List<Flashcard> cards;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late List<Flashcard> _cards = widget.cards;
  late List<CardMemory> _memory = [for (final _ in _cards) CardMemory()];
  late List<GlobalKey<FlipCardState>> _keys = [for (final _ in _cards) GlobalKey()];
  var _pages = PageController();
  final List<Flashcard> _forgotten = [];
  int _at = 0; // the card to answer
  int _on = 0; // the card on the screen: _at, or an older one
  int _remembered = 0;
  final _took = Stopwatch()..start(); // since the card to answer came

  static const _longest = Duration(minutes: 5);

  void _forgetPages() {
    _pages.dispose();
    for (final m in _memory) {
      m.dispose();
    }
  }

  @override
  void dispose() {
    stopTalking();
    _forgetPages();
    super.dispose();
  }

  void _turn() {
    FocusScope.of(context).unfocus();
    HapticFeedback.lightImpact();
    setState(_memory[_on].turn);
  }

  void _answered(Grade grade) {
    final card = _cards[_at];
    stopTalking();
    // Longer than five minutes means the phone was put down.
    widget.deck.grade(card, grade, took: _took.elapsed > _longest ? _longest : _took.elapsed);
    _took.reset();
    setState(() {
      if (grade == Grade.forgot) _forgotten.add(card);
      if (grade == Grade.good) _remembered++;
      _at++;
      _on = _at;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pages.hasClients) _pages.jumpToPage(_at);
    });
  }

  void _again() {
    _forgetPages();
    setState(() {
      _cards = [..._forgotten];
      _memory = [for (final _ in _cards) CardMemory()];
      _keys = [for (final _ in _cards) GlobalKey()];
      _pages = PageController();
      _forgotten.clear();
      _at = _on = _remembered = 0;
    });
    _took.reset();
  }

  void _look(int at) => _pages.animateToPage(at, duration: Move.open, curve: Move.out);

  @override
  Widget build(BuildContext context) => Ground(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      body: Builder(
        builder: (context) {
          final edge = MediaQuery.paddingOf(context), done = _at == _cards.length;
          Widget sides(Widget child) => Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: child);
          return Padding(
            padding: EdgeInsets.only(top: edge.top + 10, bottom: max(20, edge.bottom + 10)),
            // From the bottom up, so that a thrown card is drawn over the keys and the head.
            child: Column(
              verticalDirection: VerticalDirection.up,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!done) ...[
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 66),
                    child: sides(_on < _at ? _lookingKeys() : _answerKeys()),
                  ),
                  const SizedBox(height: 16),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      sides(_Head(at: _at, on: _on, of: _cards.length)),
                      const SizedBox(height: 16),
                      Expanded(
                        child: done
                            ? sides(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _done()))
                            : CardPages(
                                controller: _pages,
                                count: _at + 1,
                                card: _page,
                                onPage: (i) {
                                  stopTalking();
                                  FocusScope.of(context).unfocus();
                                  setState(() => _on = i);
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );

  Widget _page(int i) {
    final card = _cards[i], memory = _memory[i];
    final arrives = !memory.arrived;
    memory.arrived = true;
    return CardView(
      card: card,
      memory: memory,
      flipKey: _keys[i],
      arrives: arrives,
      throws: i < _at
          ? Throws.none
          : card.kind == Kind.thought
          ? Throws.up
          : (memory.opened ? Throws.upAndDown : Throws.none),
      onChanged: () => setState(() {}),
      onGone: _answered,
    );
  }

  Widget _answerKeys() {
    final card = _cards[_at];
    void leave(Grade grade) => _keys[_at].currentState?.leave(grade);
    if (card.kind == Kind.thought) return BigKey('Next', onTap: () => leave(Grade.seen));
    if (!_memory[_at].opened) return BigKey(card.kind == Kind.say ? 'Compare' : 'Show answer', onTap: _turn);
    return ThreeKeys(
      left: 'Forgot',
      leftIcon: LucideIcons.arrowDown,
      onLeft: () => leave(Grade.forgot),
      onMiddle: _turn,
      right: 'Got it',
      rightIcon: LucideIcons.arrowUp,
      onRight: () => leave(Grade.good),
    );
  }

  Widget _lookingKeys() => ThreeKeys(
    left: 'Previous',
    leftIcon: LucideIcons.arrowLeft,
    onLeft: _on > 0 ? () => _look(_on - 1) : null,
    onMiddle: _cards[_on].kind == Kind.thought ? null : _turn,
    right: 'Next',
    rightIcon: LucideIcons.arrowRight,
    onRight: () => _look(_on + 1),
  );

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
  const _Head({required this.at, required this.on, required this.of});
  final int at, on, of; // the card to answer, the card on the screen, how many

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
                            color: i == on && on < at ? look.accent : (i < at ? look.ink : (i == at ? look.ink.withValues(alpha: .45) : quiet)),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(width: 14),
        Text('${min(on + 1, of)} of $of', style: Letters.small.copyWith(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
