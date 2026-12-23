/// The two sides of a card, for every kind.
library;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/models.dart';
import '../data/voice.dart';
import '../look.dart';
import 'demos.dart';
import 'pieces.dart';

class CardFront extends StatelessWidget {
  const CardFront({super.key, required this.card, required this.typed});
  final Flashcard card;
  final TextEditingController typed; // what the owner writes on "say" and "thought" cards

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), quiet = TextStyle(color: look.cardInk2);
    return switch (card.kind) {
      Kind.word => _Face(
        card: card,
        bottom: Text('Say what it means, then check yourself.', style: quiet),
        children: [
          Text(card.title, style: Letters.word(_heroSize(card.title))),
          if (card.sound != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                IconKey(
                  LucideIcons.volume2,
                  label: 'Hear the word',
                  color: look.cardInk,
                  onTap: () async {
                    final ok = await sayInEnglish(card.title);
                    if (!ok && context.mounted) showNote(context, 'This phone has no English voice yet.');
                  },
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(card.sound!, style: quiet.copyWith(fontSize: 17))),
              ],
            ),
          ],
        ],
      ),
      Kind.picture => _Face(
        card: card,
        bottom: Text('Watch the little screen.', style: quiet),
        children: [if (card.demo != null) DemoScreen(card.demo!), const SizedBox(height: 14), Text(card.ask!, style: Letters.question)],
      ),
      Kind.question => _Face(
        card: card,
        bottom: Text('Answer in your head, then check yourself.', style: quiet),
        children: [Text(card.ask!, style: Letters.question)],
      ),
      Kind.say => _Face(
        card: card,
        top: [const SizedBox(height: 6), Text(card.ask!, style: Letters.question), const SizedBox(height: 14)],
        fill: _WriteBox(typed, 'Write it in your own words'),
      ),
      Kind.thought => _Face(
        card: card,
        top: [
          const SizedBox(height: 8),
          Text(card.title, style: Letters.word(25, height: 1.34)),
          const SizedBox(height: 14),
          Text(card.from ?? '', style: Letters.small.merge(quiet)),
          const SizedBox(height: 14),
        ],
        fill: _WriteBox(typed, card.ask ?? 'Write what you think'),
      ),
    };
  }
}

class CardBack extends StatelessWidget {
  const CardBack({super.key, required this.card, required this.typed, required this.said, required this.onSaid});
  final Flashcard card;
  final String typed;
  final Set<int> said; // which points the owner ticked
  final ValueChanged<int> onSaid;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), quiet = Letters.small.copyWith(color: look.cardInk2);
    final from = Text(card.from ?? '', style: quiet);
    if (card.kind == Kind.say) {
      return _Face(
        card: card,
        top: [
          Text('You', style: quiet),
          Text(typed.isEmpty ? 'You said it in your head' : typed, maxLines: 4, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 14),
          Box(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text('A good answer', style: quiet), const SizedBox(height: 2), Text(card.answer!)],
            ),
          ),
          const SizedBox(height: 14),
          const Text('Did you say these?', style: Letters.name),
          for (final (i, point) in card.points.indexed) _Point(point, on: said.contains(i), onTap: () => onSaid(i)),
        ],
      );
    }
    return _Face(
      card: card,
      bottom: from,
      children: [
        if (card.kind == Kind.word)
          Text.rich(
            TextSpan(
              text: card.title,
              style: Letters.word(26, height: 1.25),
              children: [if (card.part != null) TextSpan(text: '  ${card.part}', style: quiet.copyWith(fontFamily: Letters.rounded, letterSpacing: 0))],
            ),
          )
        else
          Text(card.title, style: Letters.word(card.kind == Kind.picture ? 40 : 32, height: 1.1)),
        const SizedBox(height: 14),
        Text(card.answer!, style: Letters.meaning),
        if (card.example != null) ...[
          const SizedBox(height: 14),
          Box(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (card.exampleLabel != null) ...[Text(card.exampleLabel!, style: quiet), const SizedBox(height: 2)],
                Marked(card.example!),
              ],
            ),
          ),
        ],
        if (card.uzbek != null) ...[const SizedBox(height: 14), Text(card.uzbek!, style: Letters.name)],
      ],
    );
  }
}

double _heroSize(String text) {
  final longest = text.split(' ').map((w) => w.length).fold(0, (a, b) => a > b ? a : b);
  return longest > 13 ? 34 : (text.length > 18 ? 38 : 46);
}

/// One side: the category's band, then the content. It scrolls if the content is too tall.
class _Face extends StatelessWidget {
  const _Face({required this.card, this.children = const [], this.top = const [], this.fill, this.bottom});
  final Flashcard card;
  final List<Widget> children; // in the middle
  final List<Widget> top; // or from the top
  final Widget? fill; // takes the height that is left
  final Widget? bottom;

  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Band(card),
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ...top,
                      if (children.isNotEmpty) ...[const Spacer(), ...children, const Spacer()],
                      if (fill != null) Expanded(child: fill!),
                      if (bottom != null) ...[const SizedBox(height: 14), bottom!],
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

class _Band extends StatelessWidget {
  const _Band(this.card);
  final Flashcard card;

  @override
  Widget build(BuildContext context) {
    final category = card.sub.home, colour = Look.of(context).categories[category.colour];
    return Container(
      color: colour.fill,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: colour.ink.withValues(alpha: .14), borderRadius: BorderRadius.circular(12)),
            child: Emoji(category.emoji, size: 17),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text('${category.name}, ${card.sub.name}', style: Letters.small.copyWith(fontWeight: FontWeight.w700, color: colour.ink))),
        ],
      ),
    );
  }
}

class _WriteBox extends StatelessWidget {
  const _WriteBox(this.typed, this.hint);
  final TextEditingController typed;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), style = Letters.body.copyWith(fontSize: 17, height: 1.45, fontFamily: Letters.rounded, color: look.cardInk);
    return Container(
      constraints: const BoxConstraints(minHeight: 120),
      decoration: BoxDecoration(color: look.card2, borderRadius: BorderRadius.circular(Corner.box)),
      child: TextField(
        controller: typed,
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
        textCapitalization: TextCapitalization.sentences,
        style: style,
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          hintText: hint,
          hintMaxLines: 3,
          hintStyle: style.copyWith(color: look.cardInk2),
        ),
      ),
    );
  }
}

/// One thing a good answer says, to tick off.
class _Point extends StatelessWidget {
  const _Point(this.text, {required this.on, required this.onTap});
  final String text;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Semantics(
      checked: on,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 46),
          child: Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: on ? look.mark : null,
                  border: on ? null : Border.all(color: look.cardInk2, width: 2),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: on ? Icon(LucideIcons.check, size: 17, color: look.card) : null,
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: Letters.body.copyWith(fontWeight: FontWeight.w700))),
            ],
          ),
        ),
      ),
    );
  }
}
