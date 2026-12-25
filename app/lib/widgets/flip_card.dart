import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/models.dart';
import '../look.dart';

/// Which ways a card can be thrown now.
enum Throws { none, up, upAndDown }

/// A card that turns over as often as you like, and flies away when it is answered:
/// up for "got it", down for "forgot". A short drag springs back.
class FlipCard extends StatefulWidget {
  const FlipCard({
    super.key,
    required this.front,
    this.back,
    this.turned = false,
    this.keepBoth = false,
    this.arrives = false,
    this.throws = Throws.none,
    this.onTap,
    this.onGone,
    this.upWord = 'Got it',
    this.downWord = 'Forgot',
  });
  final Widget front;
  final Widget? back;
  final bool turned; // the back is up
  final bool keepBoth; // both sides are always there, also the one that is not up: a web page is slow to start
  final bool arrives; // comes in with a small move
  final Throws throws;
  final VoidCallback? onTap;
  final ValueChanged<Grade>? onGone; // called when the card has left the screen
  final String upWord, downWord; // what the two ways mean

  @override
  State<FlipCard> createState() => FlipCardState();
}

class FlipCardState extends State<FlipCard> with TickerProviderStateMixin {
  static const _enough = 80.0; // how far a drag has to go to count
  static const _fast = 500.0; // or how fast: a flick of the thumb

  late final _enter = AnimationController(vsync: this, duration: Move.enter, value: widget.arrives ? 0 : 1);
  late final _flip = AnimationController(vsync: this, duration: Move.flip, value: widget.turned ? 1 : 0);
  late final _back = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
  late final _leave = AnimationController(vsync: this, duration: Move.leave);
  late final _turn = CurvedAnimation(parent: _flip, curve: Move.out, reverseCurve: Move.out.flipped);

  double _dy = 0, _from = 0;
  Grade? _leaving;

  @override
  void initState() {
    super.initState();
    if (widget.arrives) _enter.forward();
    _back.addListener(() => setState(() => _dy = _from * (1 - Move.spring.transform(_back.value))));
  }

  @override
  void didUpdateWidget(FlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.turned != oldWidget.turned) widget.turned ? _flip.forward() : _flip.reverse();
  }

  @override
  void dispose() {
    _turn.dispose();
    for (final c in [_enter, _flip, _back, _leave]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Sends the card away.
  Future<void> leave(Grade grade) async {
    if (_leaving != null) return;
    _back.stop();
    setState(() => _leaving = grade);
    HapticFeedback.lightImpact();
    await _leave.forward().orCancel.catchError((_) {});
    if (mounted) widget.onGone?.call(grade);
  }

  void _drag(double by) {
    if (_leaving != null) return;
    _back.stop();
    final before = _dy.abs() > _enough;
    // A thought can't be forgotten, so it hardly moves down.
    setState(() => _dy += widget.throws == Throws.up && _dy + by > 0 ? by * .25 : by);
    if (_dy.abs() > _enough && !before) HapticFeedback.selectionClick();
  }

  void _drop(double speed) {
    if (_leaving != null) return;
    final flicked = speed.abs() > _fast && speed.sign == _dy.sign && _dy.abs() > 12;
    final far = _dy.abs() > _enough;
    if ((far || flicked) && (_dy < 0 || widget.throws == Throws.upAndDown)) {
      leave(widget.throws == Throws.up ? Grade.seen : (_dy < 0 ? Grade.good : Grade.forgot));
    } else {
      _springBack();
    }
  }

  void _springBack() {
    _from = _dy;
    _back.forward(from: 0);
  }

  /// A card with much on it scrolls first; pulling on past its end moves the card.
  bool _scrolled(ScrollNotification n) {
    if (widget.throws == Throws.none || n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    if (n is OverscrollNotification && n.dragDetails != null) _drag(-n.overscroll);
    if (n is ScrollEndNotification && _dy != 0) _drop(n.dragDetails?.velocity.pixelsPerSecond.dy ?? 0);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final can = widget.throws != Throws.none;
    return LayoutBuilder(
      builder: (context, box) => GestureDetector(
        onTap: widget.onTap,
        onVerticalDragUpdate: can ? (d) => _drag(d.delta.dy) : null,
        onVerticalDragEnd: can ? (d) => _drop(d.velocity.pixelsPerSecond.dy) : null,
        onVerticalDragCancel: can ? _springBack : null,
        child: NotificationListener<ScrollNotification>(
          onNotification: _scrolled,
          child: AnimatedBuilder(
            animation: Listenable.merge([_enter, _turn, _leave]),
            builder: (context, _) {
              final come = Move.out.transform(_enter.value), go = Curves.easeIn.transform(_leave.value);
              final away = box.maxHeight * (_leaving == Grade.forgot ? 1 : -1);
              final y = 26 * (1 - come) + _dy + (_leaving == null ? 0 : (away - _dy) * go);
              return Opacity(
                opacity: come * (1 - go),
                child: Transform.translate(
                  offset: Offset(0, y),
                  child: Transform.scale(scale: .97 + .03 * come, child: _sides()),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// The side that is not up lies under the other one, cut to its shape. It is really drawn there: a web page
  /// that is not on the screen draws nothing, and the card would turn to an empty side.
  /// What is on a side [moves] only while the card itself does not: both at once is too much for a smooth turn.
  static Widget _kept(String name, Widget side, {required bool up, required bool moves}) => ClipRRect(
    key: ValueKey(name),
    clipBehavior: up ? Clip.none : Clip.antiAlias,
    borderRadius: BorderRadius.circular(Corner.panel),
    child: ExcludeSemantics(excluding: !up, child: TickerMode(enabled: moves, child: side)),
  );

  Widget _sides() {
    final t = _turn.value, showBack = t >= .5 && widget.back != null;
    final still = _dy == 0 && _leaving == null && _enter.isCompleted;
    final strength = (_dy.abs() / _enough).clamp(0.0, 1.0);
    return Stack(
      fit: StackFit.expand,
      children: [
        Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 1 / 1600)
            ..rotateY(showBack ? pi * (1 - t) : -pi * t),
          child: widget.keepBoth && widget.back != null
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    if (showBack) _kept('front', widget.front, up: false, moves: false),
                    _kept('back', widget.back!, up: showBack, moves: t == 1 && still),
                    if (!showBack) _kept('front', widget.front, up: true, moves: t == 0 && still),
                  ],
                )
              : (showBack ? widget.back : widget.front),
        ),
        // Each stamp is on the half of the card that is still on the screen.
        if (_dy < 0 && widget.throws == Throws.upAndDown)
          Align(alignment: const Alignment(0, .5), child: _Stamp(widget.upWord, good: true, strength: strength)),
        if (_dy > 0 && widget.throws == Throws.upAndDown)
          Align(alignment: const Alignment(0, -.5), child: _Stamp(widget.downWord, good: false, strength: strength)),
      ],
    );
  }
}

/// Says what letting go will do.
class _Stamp extends StatelessWidget {
  const _Stamp(this.label, {required this.good, required this.strength});
  final String label;
  final bool good;
  final double strength;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return IgnorePointer(
      child: Opacity(
        opacity: strength,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
          decoration: BoxDecoration(color: good ? look.good : look.bad, borderRadius: BorderRadius.circular(18)),
          child: Text(label, style: Letters.count.copyWith(color: look.card)),
        ),
      ),
    );
  }
}
