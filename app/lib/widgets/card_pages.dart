import 'package:flutter/material.dart';

/// Cards next to each other. A small swipe of the thumb is enough to go to the next one:
/// Flutter's own pages want half of the screen.
class CardPages extends StatefulWidget {
  const CardPages({super.key, required this.controller, required this.count, required this.onPage, required this.card});
  final PageController controller;
  final int count;
  final ValueChanged<int> onPage;
  final Widget Function(int i) card;

  @override
  State<CardPages> createState() => _CardPagesState();
}

class _CardPagesState extends State<CardPages> {
  double? _from; // the page where the finger came down

  @override
  Widget build(BuildContext context) => NotificationListener<ScrollStartNotification>(
    onNotification: (n) {
      if (n.depth == 0) _from = n.dragDetails == null ? null : widget.controller.page?.roundToDouble();
      return false;
    },
    child: PageView.builder(
      controller: widget.controller,
      clipBehavior: Clip.none, // a card that is thrown flies over the whole screen
      pageSnapping: false, // or Flutter's own rule comes before ours
      physics: _EasyPhysics(() => _from),
      itemCount: widget.count,
      onPageChanged: widget.onPage,
      itemBuilder: (context, i) => Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: widget.card(i)),
    ),
  );
}

class _EasyPhysics extends PageScrollPhysics {
  const _EasyPhysics(this.from, {super.parent});
  final double? Function() from;

  static const _enough = .12; // of the screen
  static const _flick = 150.0;

  @override
  _EasyPhysics applyTo(ScrollPhysics? ancestor) => _EasyPhysics(from, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    final start = from();
    if (start == null || position.outOfRange) return super.createBallisticSimulation(position, velocity);
    final moved = position.pixels / position.viewportDimension - start;
    final flicked = velocity.abs() > _flick, back = flicked && velocity.sign != moved.sign;
    final goes = !back && (flicked || moved.abs() > _enough);
    final target = ((start + (goes ? moved.sign : 0)) * position.viewportDimension).clamp(position.minScrollExtent, position.maxScrollExtent);
    if ((target - position.pixels).abs() < .5) return null;
    return ScrollSpringSimulation(spring, position.pixels, target, velocity, tolerance: toleranceFor(position));
  }
}
