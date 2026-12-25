import 'package:flutter/material.dart';

import '../data/models.dart';
import 'card_faces.dart';
import 'flip_card.dart';

/// What was done with one card on this screen. Kept while you go back and forth.
class CardMemory {
  bool arrived = false; // it came in once already
  bool opened = false; // the answer was seen
  bool turned = false; // the answer side is up
  final typed = TextEditingController();
  final said = <int>{}; // ticked points

  void turn() {
    turned = !turned;
    opened = true;
  }

  void dispose() => typed.dispose();
}

/// A whole card: both sides, turning and throwing.
class CardView extends StatelessWidget {
  const CardView({super.key, required this.card, required this.memory, required this.onChanged, this.flipKey, this.arrives = false, this.throws = Throws.none, this.onGone, this.upWord = 'Got it', this.downWord = 'Forgot'});
  final Flashcard card;
  final CardMemory memory;
  final VoidCallback onChanged; // the memory changed, draw again
  final GlobalKey<FlipCardState>? flipKey;
  final bool arrives;
  final Throws throws;
  final ValueChanged<Grade>? onGone;
  final String upWord, downWord;

  @override
  Widget build(BuildContext context) {
    final oneSide = card.kind == Kind.thought;
    return FlipCard(
      key: flipKey,
      turned: memory.turned,
      keepBoth: card.kind == Kind.html,
      arrives: arrives,
      throws: throws,
      onGone: onGone,
      upWord: upWord,
      downWord: downWord,
      onTap: () {
        if (FocusManager.instance.primaryFocus?.context?.widget is EditableText) return FocusScope.of(context).unfocus();
        // A card to write on is not opened by a tap next to the box.
        if (oneSide || (card.kind == Kind.say && !memory.opened)) return;
        memory.turn();
        onChanged();
      },
      front: CardFront(card: card, typed: memory.typed),
      back: oneSide
          ? null
          : CardBack(
              card: card,
              typed: memory.typed.text.trim(),
              said: memory.said,
              onSaid: (i) {
                memory.said.remove(i) || memory.said.add(i);
                onChanged();
              },
            ),
    );
  }
}
