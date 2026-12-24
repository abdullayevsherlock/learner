/// The small pieces every screen is built from.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/models.dart';
import '../data/voice.dart';
import '../look.dart';

/// The background of every screen. Also sets the colour of the phone's own icons.
class Ground extends StatelessWidget {
  const Ground({super.key, required this.child, this.menu = false});
  final Widget child;
  final bool menu; // the menu bar is at the bottom, so the phone's gesture line sits on a panel

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
        systemNavigationBarIconBrightness: menu && look.lightCard ? Brightness.dark : Brightness.light,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: look.ground),
        ),
        child: child,
      ),
    );
  }
}

/// A raised panel. Words inside it use the panel's colours.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.radius = Corner.panel});
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final round = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: look.card,
        borderRadius: round,
        boxShadow: [
          BoxShadow(color: look.shadow, offset: const Offset(0, 16), blurRadius: 24, spreadRadius: -14),
          BoxShadow(color: look.cardLip, offset: const Offset(0, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: round,
        child: Material(
          type: MaterialType.transparency,
          child: DefaultTextStyle.merge(style: TextStyle(color: look.cardInk), child: child),
        ),
      ),
    );
  }
}

/// A panel row with the category's colour as a band on the left.
class BandRow extends StatelessWidget {
  const BandRow({super.key, required this.category, required this.title, required this.line, this.trailing, this.onTap});
  final Category category;
  final String title, line;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final colour = look.colourOf(category.colour);
    return InkWell(
      onTap: onTap,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 64,
            child: ColoredBox(color: colour.fill, child: Center(child: Emoji(category.emoji, size: 22))),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(80, 13, 16, 13),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: Letters.name),
                      Text(line, style: Letters.small.copyWith(color: look.cardInk2)),
                    ],
                  ),
                ),
                if (trailing != null) Padding(padding: const EdgeInsets.only(left: 12), child: trailing),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Emoji extends StatelessWidget {
  const Emoji(this.emoji, {super.key, required this.size});
  final String emoji;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Text(emoji, textScaler: TextScaler.noScaling, style: TextStyle(fontSize: size, height: 1.15)),
  );
}

/// The main button: a key you press down.
class BigKey extends StatefulWidget {
  const BigKey(this.label, {super.key, required this.onTap, this.quiet = false});
  final String label;
  final VoidCallback onTap;
  final bool quiet;

  @override
  State<BigKey> createState() => _BigKeyState();
}

class _BigKeyState extends State<BigKey> {
  bool _down = false;
  void _press(bool down) => setState(() => _down = down);

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), quiet = widget.quiet;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _press(true),
        onTapUp: (_) => _press(false),
        onTapCancel: () => _press(false),
        onTap: () {
          HapticFeedback.lightImpact();
          widget.onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Move.out,
          transform: Matrix4.translationValues(0, _down && !quiet ? 4 : 0, 0),
          constraints: BoxConstraints(minHeight: quiet ? 48 : 60),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: quiet ? look.ink.withValues(alpha: _down ? .16 : .1) : look.accent,
            borderRadius: BorderRadius.circular(Corner.key),
            boxShadow: quiet
                ? null
                : [
                    if (!_down) BoxShadow(color: look.shadow, offset: const Offset(0, 16), blurRadius: 20, spreadRadius: -12),
                    BoxShadow(color: look.accentLip, offset: Offset(0, _down ? 1 : 5)),
                  ],
          ),
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: Letters.key.copyWith(color: quiet ? look.ink : look.accentInk, fontSize: quiet ? 16 : 18),
          ),
        ),
      ),
    );
  }
}

/// A small square button with a picture.
class IconKey extends StatelessWidget {
  const IconKey(this.icon, {super.key, required this.label, required this.onTap, required this.color});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    button: true,
    child: Material(
      color: color.withValues(alpha: .09),
      borderRadius: BorderRadius.circular(Corner.button),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.square(dimension: 44, child: Icon(icon, size: 22, color: color)),
      ),
    ),
  );
}

/// Says some English out loud. The [big] one is for the word, under the right thumb.
class SoundKey extends StatelessWidget {
  const SoundKey(this.text, {super.key, required this.label, this.big = false});
  final String text, label;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Semantics(
      label: label,
      button: true,
      child: Material(
        color: big ? look.card2 : look.cardInk.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(big ? Corner.key : Corner.button),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () async {
            HapticFeedback.selectionClick();
            final ok = await sayInEnglish(text.replaceAll('*', ''));
            if (!ok && context.mounted) showNote(context, 'This phone has no English voice yet.');
          },
          child: SizedBox.square(
            dimension: big ? 68 : 46,
            child: Icon(LucideIcons.volume2, size: big ? 30 : 22, color: big ? look.mark : look.cardInk),
          ),
        ),
      ),
    );
  }
}

/// The three keys under a card: left, the middle one (flip), right.
class ThreeKeys extends StatelessWidget {
  const ThreeKeys({
    super.key,
    required this.left,
    required this.leftIcon,
    this.onLeft,
    this.middle = 'Flip',
    this.middleIcon = LucideIcons.rotateCw,
    required this.onMiddle,
    required this.right,
    required this.rightIcon,
    this.onRight,
  });
  final String left, middle, right;
  final IconData leftIcon, middleIcon, rightIcon;
  final VoidCallback? onLeft, onMiddle, onRight; // null: nothing there, so it is dimmed

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    Widget key(VoidCallback? onTap, List<Widget> children) => Opacity(
      opacity: onTap == null ? .35 : 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Corner.button),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
          child: Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: children),
        ),
      ),
    );
    Widget icon(IconData i, [Color? c]) => Icon(i, size: 22, color: c ?? look.ink);
    Widget word(String t, [Color? c]) => Text(t, style: Letters.name.copyWith(fontSize: 16, color: c ?? look.ink));
    return Material(
      type: MaterialType.transparency,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: MediaQuery.sizeOf(context).width - 40),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              key(onLeft, [icon(leftIcon), word(left)]),
              key(onMiddle, [icon(middleIcon, look.ink2), word(middle, look.ink2)]),
              key(onRight, [word(right), icon(rightIcon)]),
            ],
          ),
        ),
      ),
    );
  }
}

/// "3 today".
class DuePill extends StatelessWidget {
  const DuePill(this.count, {super.key});
  final int count;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
      decoration: BoxDecoration(color: look.card2, borderRadius: BorderRadius.circular(Corner.pill)),
      child: Text('$count today', style: Letters.small.copyWith(fontSize: 13, fontWeight: FontWeight.w700, color: look.cardInk)),
    );
  }
}

/// A quieter box inside a panel.
class Box extends StatelessWidget {
  const Box({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(color: Look.of(context).card2, borderRadius: BorderRadius.circular(Corner.box)),
    child: child,
  );
}

/// Text where *stars* make a word strong.
class Marked extends StatelessWidget {
  const Marked(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final strong = TextStyle(fontWeight: FontWeight.w800, color: Look.of(context).mark);
    final parts = text.split('*');
    return Text.rich(TextSpan(children: [for (final (i, part) in parts.indexed) TextSpan(text: part, style: i.isOdd ? strong : null)]));
  }
}

/// Opens and closes its child by height.
class Unfold extends StatelessWidget {
  const Unfold({super.key, required this.open, required this.child});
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

/// Points down when something can be opened, up when it is open.
class TurningArrow extends StatelessWidget {
  const TurningArrow({super.key, required this.open});
  final bool open;

  @override
  Widget build(BuildContext context) => AnimatedRotation(
    turns: open ? .5 : 0,
    duration: Move.open,
    curve: Move.out,
    child: Icon(LucideIcons.chevronDown, size: 22, color: Look.of(context).cardInk),
  );
}

/// A row in a panel that does something: two lines, and a picture on the right.
class PanelRow extends StatelessWidget {
  const PanelRow({super.key, required this.title, required this.line, required this.icon, required this.onTap, this.divider = false});
  final String title, line;
  final IconData icon;
  final VoidCallback onTap;
  final bool divider; // a thin line above it

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
          decoration: BoxDecoration(border: divider ? Border(top: BorderSide(color: look.cardInk.withValues(alpha: .1))) : null),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Letters.name),
                    Text(line, style: Letters.small.copyWith(color: look.cardInk2)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(icon, size: 22, color: look.cardInk),
            ],
          ),
        ),
      ),
    );
  }
}

/// A screen opened from another one: a way back on top, no menu bar.
class InnerPage extends StatelessWidget {
  const InnerPage({super.key, required this.from, required this.children, this.bottom});
  final String from;
  final List<Widget> children;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Ground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewPaddingOf(context).bottom),
          child: PageBody(
            bottom: bottom,
            children: [
              Row(
                children: [
                  IconKey(LucideIcons.arrowLeft, label: 'Back', color: look.ink, onTap: () => Navigator.pop(context)),
                  const SizedBox(width: 14),
                  Expanded(child: Text(from, style: Letters.body.copyWith(fontWeight: FontWeight.w700, color: look.ink2))),
                ],
              ),
              const SizedBox(height: 18),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// A screen that scrolls when it is too tall. [bottom] always stays in sight.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children, this.bottom});
  final List<Widget> children;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(height: MediaQuery.paddingOf(context).top), // nothing scrolls under the clock
      Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(20, 10, 20, 24), children: children)),
      if (bottom != null) Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 22), child: bottom),
    ],
  );
}

/// A big title with a quiet line under it.
class PageTitle extends StatelessWidget {
  const PageTitle(this.title, this.line, {super.key});
  final String title, line;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(header: true, child: Text(title, style: Letters.title)),
      const SizedBox(height: 6),
      Text(line, style: Letters.body.copyWith(color: Look.of(context).ink2)),
    ],
  );
}

/// A short message at the bottom that goes away by itself.
void showNote(BuildContext context, String text) {
  final look = Look.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: look.cardInk,
        elevation: 0,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
        content: Text(text, style: Letters.body.copyWith(fontFamily: Letters.rounded, color: look.card, fontWeight: FontWeight.w700)),
      ),
    );
}
