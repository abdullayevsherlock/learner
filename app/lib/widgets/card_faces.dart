/// The two sides of a card, for every kind.
library;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/models.dart';
import '../look.dart';
import 'demos.dart';
import 'html_side.dart';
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
        bottom: _WithSound(card.title, big: true, label: 'Hear the word', child: Text('Say what it means, then check yourself.', style: quiet)),
        children: [
          Text(card.title, style: Letters.word(_heroSize(card.title))),
          if (card.sound != null) ...[const SizedBox(height: 14), Text(card.sound!, style: quiet.copyWith(fontSize: 17))],
        ],
      ),
      Kind.picture => _Face(
        card: card,
        bottom: Text('Watch the little screen.', style: quiet),
        children: [if (card.demo != null) DemoScreen(card.demo!), const SizedBox(height: 14), Text(card.ask, style: Letters.question)],
      ),
      Kind.question => _question(card, quiet),
      Kind.html => HtmlSide(card: card, html: card.frontHtml!, plain: _question(card, quiet)),
      Kind.say => _Face(
        card: card,
        top: [const SizedBox(height: 6), Text(card.ask, style: Letters.question), const SizedBox(height: 14)],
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
        fill: _WriteBox(typed, card.hint ?? 'Write what you think'),
      ),
    };
  }

  static Widget _question(Flashcard card, TextStyle quiet) => _Face(
    card: card,
    bottom: Text('Answer in your head, then check yourself.', style: quiet),
    children: [Text(card.ask, style: Letters.question)],
  );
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
              children: [Text('A good answer', style: quiet), const SizedBox(height: 2), Text(card.answer)],
            ),
          ),
          const SizedBox(height: 14),
          const Text('Did you say these?', style: Letters.name),
          for (final (i, point) in card.points.indexed) _Point(point, on: said.contains(i), onTap: () => onSaid(i)),
        ],
      );
    }
    if (card.kind == Kind.word) {
      return _Face(
        card: card,
        bottom: _WithSound(card.title, big: true, label: 'Hear the word', child: from),
        children: [
          Text.rich(
            TextSpan(
              text: card.title,
              style: Letters.word(22, height: 1.25),
              children: [if (card.part != null) TextSpan(text: '  ${card.part}', style: quiet.copyWith(fontFamily: Letters.rounded, letterSpacing: 0))],
            ),
          ),
          if (card.uzbek != null) ...[const SizedBox(height: 6), Text(card.uzbek!, style: Letters.word(34, height: 1.16))],
          const SizedBox(height: 18),
          if (card.answer.isNotEmpty) _WithSound(card.answer, label: 'Hear the meaning', child: Text(card.answer, style: Letters.meaning.copyWith(fontSize: 18))),
          if (card.example != null) ...[
            const SizedBox(height: 14),
            Box(child: _WithSound(card.example!, label: 'Hear the example', child: Marked(card.example!))),
          ],
        ],
      );
    }
    final plain = _Face(
      card: card,
      bottom: from,
      children: [
        Text(card.title, style: Letters.word(card.kind == Kind.picture ? 40 : 32, height: 1.1)),
        if (card.code != null) ...[const SizedBox(height: 14), Box(child: Text(card.code!, style: Letters.code.copyWith(color: look.mark)))],
        const SizedBox(height: 14),
        Text(card.answer, style: Letters.meaning),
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
      ],
    );
    return card.kind == Kind.html ? HtmlSide(card: card, html: card.backHtml!, plain: plain) : plain;
  }
}

/// Something in English with its sound key on the right, where the thumb is.
class _WithSound extends StatelessWidget {
  const _WithSound(this.text, {required this.label, required this.child, this.big = false});
  final String text, label;
  final Widget child;
  final bool big;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: child),
      const SizedBox(width: 12),
      SoundKey(text, label: label, big: big),
    ],
  );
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
  final Widget? bottom; // always in sight, at the same place on both sides

  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Band(card),
        Expanded(
          child: CustomScrollView(
            scrollBehavior: const MaterialScrollBehavior().copyWith(overscroll: false),
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(22, 14, 22, bottom == null ? 22 : 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ...top,
                      if (children.isNotEmpty) ...[const Spacer(), ...children, const Spacer()],
                      if (fill != null) Expanded(child: fill!),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (bottom != null) Padding(padding: const EdgeInsets.fromLTRB(22, 0, 22, 22), child: bottom),
      ],
    ),
  );
}

class _Band extends StatelessWidget {
  const _Band(this.card);
  final Flashcard card;

  @override
  Widget build(BuildContext context) {
    final category = card.sub.home, colour = Look.of(context).colourOf(category.colour);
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

class _WriteBox extends StatefulWidget {
  const _WriteBox(this.typed, this.hint);
  final TextEditingController typed;
  final String hint;

  @override
  State<_WriteBox> createState() => _WriteBoxState();
}

class _WriteBoxState extends State<_WriteBox> {
  late final _focus = FocusNode()..addListener(() => setState(() {}));

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), style = Letters.body.copyWith(fontSize: 17, height: 1.45, fontFamily: Letters.rounded, color: look.cardInk);
    return GestureDetector(
      onTap: _focus.requestFocus,
      child: Container(
        constraints: const BoxConstraints(minHeight: 120),
        decoration: BoxDecoration(color: look.card2, borderRadius: BorderRadius.circular(Corner.box)),
        // A swipe that starts on the box belongs to the card, until the box is being written in.
        child: IgnorePointer(
          ignoring: !_focus.hasFocus,
          child: TextField(
            controller: widget.typed,
            focusNode: _focus,
            maxLines: null,
            expands: true,
            textAlignVertical: TextAlignVertical.top,
            textCapitalization: TextCapitalization.sentences,
            style: style,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              hintText: widget.hint,
              hintMaxLines: 3,
              hintStyle: style.copyWith(color: look.cardInk2),
            ),
          ),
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
