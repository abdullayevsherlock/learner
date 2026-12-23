import 'package:flutter/material.dart';

import '../data/models.dart';
import '../look.dart';

/// A little screen where the thing on the card happens, again and again.
class DemoScreen extends StatefulWidget {
  const DemoScreen(this.demo, {super.key});
  final Demo demo;

  @override
  State<DemoScreen> createState() => _DemoScreenState();
}

class _DemoScreenState extends State<DemoScreen> with SingleTickerProviderStateMixin {
  late final _time = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat();

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return ExcludeSemantics(
      child: Container(
        height: 250,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: look.card2, borderRadius: BorderRadius.circular(14)),
        child: AnimatedBuilder(
          animation: _time,
          builder: (context, _) => switch (widget.demo) {
            Demo.snackbar => _snackbar(look, _time.value),
            Demo.skeleton => _skeleton(look, _time.value),
          },
        ),
      ),
    );
  }

  /// 0 → 1 between two moments of the loop.
  static double _during(double t, double from, double to) => Move.out.transform(((t - from) / (to - from)).clamp(0, 1));

  /// A row is deleted, and a message with Undo comes and goes.
  Widget _snackbar(Look look, double t) {
    final gone = _during(t, .08, .18) - _during(t, .92, 1), up = _during(t, .16, .26) - _during(t, .78, .9);
    final row = _bar(look, height: 38);
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            spacing: 12,
            children: [
              row,
              Opacity(opacity: 1 - gone, child: FractionalTranslation(translation: Offset(-.6 * gone, 0), child: row)),
              row,
            ],
          ),
        ),
        Positioned(
          left: 14,
          right: 14,
          bottom: 14 - 80 * (1 - up),
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: look.cardInk, borderRadius: BorderRadius.circular(9)),
            child: DefaultTextStyle.merge(
              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: look.card),
              child: const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Message deleted'), Text('Undo')]),
            ),
          ),
        ),
      ],
    );
  }

  /// Grey shapes breathe, then the real rows take their place.
  Widget _skeleton(Look look, double t) {
    final loaded = _during(t, .6, .68) - _during(t, .96, 1);
    final breath = .55 + .45 * (1 - (2 * ((t * 5) % 1) - 1).abs());
    Widget row(String name, String line, Color colour) => Row(
      spacing: 14,
      children: [
        SizedBox.square(
          dimension: 46,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Color.lerp(look.cardInk.withValues(alpha: .16 * breath), colour, loaded),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        Expanded(
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Opacity(
                opacity: (1 - loaded) * breath,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [_bar(look, height: 14, width: 120), _bar(look, height: 12, width: 190)],
                ),
              ),
              Opacity(
                opacity: loaded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, maxLines: 1, style: Letters.name.copyWith(fontSize: 15)),
                    Text(line, maxLines: 1, overflow: TextOverflow.ellipsis, style: Letters.small.copyWith(fontSize: 13, color: look.cardInk2)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 20,
        children: [
          row('Anna', 'The meeting moved to four', look.categories[0].fill),
          row('Bob', 'I sent you the file', look.categories[1].fill),
          row('Kate', 'See you tomorrow', look.categories[3].fill),
        ],
      ),
    );
  }

  Widget _bar(Look look, {required double height, double width = double.infinity}) => Container(
    height: height,
    width: width,
    decoration: BoxDecoration(color: look.cardInk.withValues(alpha: .13), borderRadius: BorderRadius.circular(7)),
  );
}
