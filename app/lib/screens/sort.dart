import 'dart:math';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/deck.dart';
import '../data/models.dart';
import '../data/voice.dart';
import '../look.dart';
import '../widgets/card_pages.dart';
import '../widgets/card_view.dart';
import '../widgets/flip_card.dart';
import '../widgets/pieces.dart';
import 'note.dart';

/// The new cards next to each other: up keeps, down drops, like in a review. Sideways looks at the
/// others, so the easy ones can be decided first. What is not decided stays in the inbox.
class SortScreen extends StatefulWidget {
  const SortScreen({super.key, required this.deck, required this.cards, this.topic});
  final Deck deck;
  final List<Flashcard> cards;
  final String? topic; // when these are only the cards of one category

  @override
  State<SortScreen> createState() => _SortScreenState();
}

class _SortScreenState extends State<SortScreen> {
  late final List<Flashcard> _left = [...widget.cards]; // not decided yet
  final List<({Flashcard card, int at, bool kept})> _decided = []; // the last one is undone first
  final _pages = PageController();
  final Map<String, CardMemory> _memory = {}; // by card
  final Map<String, GlobalKey<FlipCardState>> _keys = {}; // by card; a new key brings a thrown card back
  int _on = 0; // which of _left is on the screen
  String? _arriving; // the card that comes in with a small move
  String? _news; // what was done last

  CardMemory _memoryOf(Flashcard card) => _memory[card.id] ??= CardMemory()..opened = true; // both sides are open from the start
  GlobalKey<FlipCardState> _keyOf(Flashcard card) => _keys[card.id] ??= GlobalKey();

  @override
  void dispose() {
    stopTalking();
    _pages.dispose();
    for (final m in _memory.values) {
      m.dispose();
    }
    super.dispose();
  }

  /// Draws again with the card at [to] on the screen, as if it just came.
  void _show(int to, {String? news}) {
    setState(() {
      _on = _left.isEmpty ? 0 : to.clamp(0, _left.length - 1);
      _arriving = _left.isEmpty ? null : _left[_on].id;
      _news = news;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pages.hasClients) _pages.jumpToPage(_on);
    });
  }

  Future<void> _gone(String id, Grade way) async {
    stopTalking();
    final at = _left.indexWhere((c) => c.id == id), keep = way != Grade.forgot;
    if (keep && !_left[at].hasPlace && !await _place(at)) {
      _keys.remove(id);
      return mounted ? _show(at) : null;
    }
    final card = _left[at];
    widget.deck.move(card, state: keep ? CardState.active : CardState.dropped);
    if (!mounted) return;
    _keys.remove(id);
    _left.removeAt(at);
    _decided.add((card: card, at: at, kept: keep));
    _show(at, news: keep ? 'Kept in ${card.sub.name}' : 'Dropped');
  }

  void _undo() {
    final last = _decided.removeLast();
    widget.deck.move(last.card, state: CardState.inbox);
    _left.insert(last.at, last.card);
    _show(last.at, news: 'It is back');
  }

  String get _hint => [
    if (_left[_on].kind != Kind.thought) 'Tap to flip.', //
    if (_left.length > 1) 'Not sure? Swipe sideways.',
  ].join(' ');

  /// Asks where a card belongs. False when nothing was chosen.
  Future<bool> _place(int at) async {
    final sub = await showSheet<Sub>(context, (_) => _Places(deck: widget.deck, now: _left[at].sub));
    if (sub == null) return false;
    widget.deck.move(_left[at], sub: sub);
    if (mounted) setState(() => _left[at] = _left[at].moved(DateTime.now(), sub: sub));
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), done = _left.isEmpty, kept = _decided.where((d) => d.kept).length;
    Widget sides(Widget child) => Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: child);
    void leave(Grade way) => _keyOf(_left[_on]).currentState?.leave(way);
    return Ground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Builder(
          builder: (context) {
            final edge = MediaQuery.paddingOf(context);
            return Padding(
              padding: EdgeInsets.only(top: edge.top + 10, bottom: max(20, edge.bottom + 10)),
              // From the bottom up, so that a thrown card is drawn over the keys and the head.
              child: Column(
                verticalDirection: VerticalDirection.up,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (done)
                    sides(BigKey('Back', onTap: () => Navigator.pop(context)))
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 66),
                      child: sides(
                        ThreeKeys(
                          left: 'Drop',
                          leftIcon: LucideIcons.arrowDown,
                          onLeft: () => leave(Grade.forgot),
                          middle: 'Place',
                          middleIcon: LucideIcons.folderInput,
                          onMiddle: () => _place(_on),
                          right: 'Keep',
                          rightIcon: LucideIcons.arrowUp,
                          onRight: () => leave(Grade.good),
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: done
                        ? sides(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(widget.topic == null ? 'All sorted' : '${widget.topic}: all sorted', style: Letters.title),
                                const SizedBox(height: 18),
                                Text(
                                  kept == 0 ? 'Nothing was kept.' : '${countOf(kept, 'card')} went to your Library, and will come in Today.',
                                  style: Letters.body.copyWith(fontSize: 18, color: look.ink2),
                                ),
                              ],
                            ),
                          )
                        : CardPages(
                            controller: _pages,
                            count: _left.length,
                            onPage: (i) {
                              if (i == _on) return;
                              stopTalking();
                              setState(() {
                                _on = i;
                                _arriving = _news = null;
                              });
                            },
                            card: (i) {
                              final card = _left[i];
                              return CardView(
                                card: card,
                                memory: _memoryOf(card),
                                flipKey: _keyOf(card),
                                arrives: card.id == _arriving,
                                throws: Throws.upAndDown,
                                upWord: 'Keep',
                                downWord: 'Drop',
                                onChanged: () => setState(() {}),
                                onGone: (way) => _gone(card.id, way),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 16),
                  sides(
                    Row(
                      children: [
                        IconKey(LucideIcons.x, label: 'Stop and go back', color: look.ink, onTap: () => Navigator.pop(context)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            _news ?? (done ? '' : _hint),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Letters.small.copyWith(color: look.ink2),
                          ),
                        ),
                        if (_decided.isNotEmpty) ...[
                          IconKey(LucideIcons.undo2, label: 'Undo', color: look.ink, onTap: _undo),
                          const SizedBox(width: 14),
                        ],
                        if (!done) Text('${_on + 1} of ${_left.length}', style: Letters.small.copyWith(fontWeight: FontWeight.w700)),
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
