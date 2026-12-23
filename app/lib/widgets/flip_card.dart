import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/models.dart';
import '../look.dart';

/// A card that turns over, and flies away when it is answered.
/// Drag it left for "forgot" and right for "got it"; a short drag springs back.
class FlipCard extends StatefulWidget {
  const FlipCard({super.key, required this.front, this.back, required this.open, required this.canSwipe, required this.onGone});
  final Widget front;
  final Widget? back;
  final bool open;
  final bool canSwipe;
  final ValueChanged<Grade> onGone; // called when the card has left the screen

  @override
  State<FlipCard> createState() => FlipCardState();
}

class FlipCardState extends State<FlipCard> with TickerProviderStateMixin {
  static const _enough = 100.0; // how far a drag has to go to count
  static const _fast = 900.0; // or how fast

  late final _enter = AnimationController(vsync: this, duration: Move.enter)..forward();
  late final _flip = AnimationController(vsync: this, duration: Move.flip);
  late final _back = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
  late final _leave = AnimationController(vsync: this, duration: Move.leave);

  double _dx = 0, _from = 0;
  Grade? _leaving;

  @override
  void initState() {
    super.initState();
    _back.addListener(() => setState(() => _dx = _from * (1 - Move.spring.transform(_back.value))));
  }

  @override
  void didUpdateWidget(FlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open && !oldWidget.open) _flip.forward();
  }

  @override
  void dispose() {
    for (final c in [_enter, _flip, _back, _leave]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Sends the card away: left, right, or up for a thought.
  Future<void> leave(Grade grade) async {
    if (_leaving != null) return;
    _back.stop();
    setState(() => _leaving = grade);
    HapticFeedback.lightImpact();
    await _leave.forward().orCancel.catchError((_) {});
    if (mounted) widget.onGone(grade);
  }

  void _drag(DragUpdateDetails d) {
    if (_leaving != null) return;
    _back.stop();
    final was = _dx.abs() > _enough;
    setState(() => _dx += d.delta.dx);
    if (_dx.abs() > _enough && !was) HapticFeedback.selectionClick();
  }

  void _drop(DragEndDetails d) {
    if (_leaving != null) return;
    final speed = d.velocity.pixelsPerSecond.dx;
    final thrown = speed.abs() > _fast && speed.sign == _dx.sign && _dx.abs() > 24;
    if (_dx.abs() > _enough || thrown) {
      leave(_dx < 0 ? Grade.forgot : Grade.good);
    } else {
      _springBack();
    }
  }

  void _springBack() {
    _from = _dx;
    _back.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => GestureDetector(
      onHorizontalDragUpdate: widget.canSwipe ? _drag : null,
      onHorizontalDragEnd: widget.canSwipe ? _drop : null,
      onHorizontalDragCancel: widget.canSwipe ? _springBack : null,
      child: AnimatedBuilder(
        animation: Listenable.merge([_enter, _flip, _leave]),
        builder: (context, _) {
          final come = Move.out.transform(_enter.value), go = Curves.easeIn.transform(_leave.value);
          var x = _dx, y = 26 * (1 - come), turn = _dx / 26 * pi / 180, size = .97 + .03 * come;
          switch (_leaving) {
            case Grade.forgot || Grade.good:
              final side = _leaving == Grade.good ? 1 : -1;
              x += (side * box.maxWidth * 1.25 - x) * go;
              turn += (side * 12 * pi / 180 - turn) * go;
            case Grade.seen:
              y -= 34 * go;
              size -= .03 * go;
            case null:
          }
          return Opacity(
            opacity: come * (1 - go),
            child: Transform.translate(
              offset: Offset(x, y),
              child: Transform.rotate(
                angle: turn,
                child: Transform.scale(scale: size, child: _sides()),
              ),
            ),
          );
        },
      ),
    ),
  );

  Widget _sides() {
    final t = Move.out.transform(_flip.value), showBack = t >= .5 && widget.back != null;
    final strength = (_dx.abs() / _enough).clamp(0.0, 1.0);
    return Stack(
      fit: StackFit.expand,
      children: [
        Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 1 / 1600)
            ..rotateY(showBack ? pi * (1 - t) : -pi * t),
          child: showBack ? widget.back : widget.front,
        ),
        if (_dx < 0) Positioned(top: 82, right: 22, child: _Stamp('Forgot', good: false, strength: strength)),
        if (_dx > 0) Positioned(top: 82, left: 22, child: _Stamp('Got it', good: true, strength: strength)),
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
    return Opacity(
      opacity: strength,
      child: Transform.rotate(
        angle: (good ? -7 : 7) * pi / 180,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(color: good ? look.good : look.bad, borderRadius: BorderRadius.circular(18)),
          child: Text(label, style: Letters.count.copyWith(color: look.card)),
        ),
      ),
    );
  }
}
