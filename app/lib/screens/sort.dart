import 'dart:math';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/deck.dart';
import '../data/models.dart';
import '../data/voice.dart';
import '../look.dart';
import '../widgets/card_view.dart';
import '../widgets/flip_card.dart';
import '../widgets/pieces.dart';
import 'note.dart';

/// The new cards one by one: up keeps, down drops. The same moves as in a review.
class SortScreen extends StatefulWidget {
  const SortScreen({super.key, required this.deck, required this.cards});
  final Deck deck;
  final List<Flashcard> cards;

  @override
  State<SortScreen> createState() => _SortScreenState();
}

class _SortScreenState extends State<SortScreen> {
  late final List<Flashcard> _cards = [...widget.cards];
  int _at = 0;
  final List<bool> _kept = []; // for every card before _at: kept or dropped
  var _memory = CardMemory()..opened = true; // both sides are open from the start
  var _key = GlobalKey<FlipCardState>();

  @override
  void dispose() {
    stopTalking();
    _memory.dispose();
    super.dispose();
  }

  /// Shows the card at [to] as if it just came.
  void _show(int to) {
    final old = _memory;
    setState(() {
      _at = to;
      _memory = CardMemory()..opened = true;
      _key = GlobalKey();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  Future<void> _gone(Grade way) async {
    stopTalking();
    final at = _at, keep = way != Grade.forgot;
    if (keep && !_cards[at].hasPlace && !await _place()) return mounted ? _show(at) : null;
    final card = _cards[at];
    widget.deck.move(card, state: keep ? CardState.active : CardState.dropped);
    if (!mounted) return;
    _kept.add(keep);
    _show(at + 1);
  }

  void _undo() {
    widget.deck.move(_cards[_at - 1], state: CardState.inbox);
    _kept.removeLast();
    _show(_at - 1);
  }

  /// What was done last, or what can be done.
  String get _line {
    if (_at > 0) return _kept.last ? 'Kept in ${_cards[_at - 1].sub.name}' : 'Dropped';
    return _cards[_at].kind == Kind.thought ? '' : 'Tap to see the other side';
  }

  /// Asks where the card belongs. False when nothing was chosen.
  Future<bool> _place() async {
    final at = _at;
    final sub = await showSheet<Sub>(context, (_) => _Places(deck: widget.deck, now: _cards[at].sub));
    if (sub == null) return false;
    widget.deck.move(_cards[at], sub: sub);
    if (mounted) {
      setState(() => _cards[at] = _cards[at].moved(DateTime.now(), sub: sub));
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), done = _at == _cards.length, kept = _kept.where((k) => k).length;
    return Ground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Builder(
          builder: (context) {
            final edge = MediaQuery.paddingOf(context);
            return Padding(
              padding: EdgeInsets.fromLTRB(20, edge.top + 10, 20, max(20, edge.bottom + 10)),
              // From the bottom up, so that a thrown card is drawn over the keys and the head.
              child: Column(
                verticalDirection: VerticalDirection.up,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (done)
                    BigKey('Back', onTap: () => Navigator.pop(context))
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 66),
                      child: ThreeKeys(
                        left: 'Drop',
                        leftIcon: LucideIcons.arrowDown,
                        onLeft: () => _key.currentState?.leave(Grade.forgot),
                        middle: 'Place',
                        middleIcon: LucideIcons.folderInput,
                        onMiddle: _place,
                        right: 'Keep',
                        rightIcon: LucideIcons.arrowUp,
                        onRight: () => _key.currentState?.leave(Grade.good),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: done
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('All sorted', style: Letters.title),
                              const SizedBox(height: 18),
                              Text(
                                kept == 0 ? 'Nothing was kept.' : '${countOf(kept, 'card')} went to your Library, and will come in Today.',
                                style: Letters.body.copyWith(fontSize: 18, color: look.ink2),
                              ),
                            ],
                          )
                        : CardView(
                            card: _cards[_at],
                            memory: _memory,
                            flipKey: _key,
                            arrives: true,
                            throws: Throws.upAndDown,
                            upWord: 'Keep',
                            downWord: 'Drop',
                            onChanged: () => setState(() {}),
                            onGone: _gone,
                          ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      IconKey(LucideIcons.x, label: 'Stop and go back', color: look.ink, onTap: () => Navigator.pop(context)),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(_line, maxLines: 2, overflow: TextOverflow.ellipsis, style: Letters.small.copyWith(color: look.ink2)),
                      ),
                      if (_at > 0) ...[IconKey(LucideIcons.undo2, label: 'Undo', color: look.ink, onTap: _undo), const SizedBox(width: 14)],
                      Text('${min(_at + 1, _cards.length)} of ${_cards.length}', style: Letters.small.copyWith(fontWeight: FontWeight.w700)),
                    ],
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

/// Every subcategory, to choose one.
class _Places extends StatelessWidget {
  const _Places({required this.deck, required this.now});
  final Deck deck;
  final Sub now;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      children: [
        const Text('Where does it belong?', style: Letters.heading),
        for (final category in deck.categories)
          if (category != noCategory) ...[
            const SizedBox(height: 16),
            Row(
              spacing: 10,
              children: [
                Emoji(category.emoji, size: 18),
                Text(category.name, style: Letters.name),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final sub in deck.subsOf(category))
                  Material(
                    color: sub == now ? look.accent : look.card2,
                    borderRadius: BorderRadius.circular(Corner.pill),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.pop(context, sub),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Text(
                          sub.name,
                          style: Letters.body.copyWith(fontWeight: FontWeight.w700, color: sub == now ? look.accentInk : look.cardInk),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
      ],
    );
  }
}
