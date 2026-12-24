import 'package:flutter/material.dart';

/// The whole look of the app: colours, letters, corners and movement.
/// It is the owner's pick from the look lab (../look-lab/README.md). Screens take everything from here.
class Look {
  const Look._({
    required this.ground,
    required this.ink,
    required this.ink2,
    required this.card,
    required this.card2,
    required this.cardInk,
    required this.cardInk2,
    required this.cardLip,
    required this.accent,
    required this.accentInk,
    required this.accentLip,
    required this.mark,
    required this.good,
    required this.bad,
    required this.shadow,
    required this.categories,
    required this.lightCard,
  });

  /// Follows the phone's day or night setting.
  static Look of(BuildContext context) =>
      MediaQuery.platformBrightnessOf(context) == Brightness.dark ? night : day;

  final List<Color> ground; // the background, top to bottom
  final Color ink, ink2; // words on the ground: strong, quiet
  final Color card, card2; // panels, and boxes inside panels
  final Color cardInk, cardInk2; // words on panels: strong, quiet
  final Color cardLip; // the edge under a raised panel
  final Color accent, accentInk, accentLip; // the main button
  final Color mark; // accent-coloured words and marks on a panel
  final Color good, bad;
  final Color shadow;
  final List<CategoryColour> categories;
  CategoryColour colourOf(int category) => categories[category % categories.length];
  final bool lightCard; // panels are light, so system icons on them must be dark

  static const day = Look._(
    ground: [Color(0xFF0B7582), Color(0xFF085C68)],
    ink: Color(0xFFFFFDF6),
    ink2: Color(0xFFDDF1F0),
    card: Color(0xFFFFF9EC),
    card2: Color(0xFFF3EAD6),
    cardInk: Color(0xFF0B3A42),
    cardInk2: Color(0xFF4A666A),
    cardLip: Color(0xFFCED3CA),
    accent: Color(0xFFF6BC3C),
    accentInk: Color(0xFF3A2600),
    accentLip: Color(0xFFB57F0C),
    mark: Color(0xFF0A6A77),
    good: Color(0xFF1C6E40),
    bad: Color(0xFFAC3227),
    shadow: Color(0x6B0B3A42),
    lightCard: true,
    categories: [
      CategoryColour(Color(0xFFBCD8FE), Color(0xFF112844)),
      CategoryColour(Color(0xFFFEC8B3), Color(0xFF401C0E)),
      CategoryColour(Color(0xFFB2E4C0), Color(0xFF0A3019)),
      CategoryColour(Color(0xFFFBC3DE), Color(0xFF3C1A2D)),
      CategoryColour(Color(0xFFDDCCFF), Color(0xFF2C2040)),
      CategoryColour(Color(0xFF9CE5E9), Color(0xFF042E30)),
    ],
  );

  static const night = Look._(
    ground: [Color(0xFF0C3B43), Color(0xFF062830)],
    ink: Color(0xFFF7F0E0),
    ink2: Color(0xFFA3C4C6),
    card: Color(0xFF134852),
    card2: Color(0xFF1D5863),
    cardInk: Color(0xFFF7F0E0),
    cardInk2: Color(0xFFB7D3D4),
    cardLip: Color(0xFF0C2D33),
    accent: Color(0xFFF6BC3C),
    accentInk: Color(0xFF3A2600),
    accentLip: Color(0xFFA8760C),
    mark: Color(0xFFFFD071),
    good: Color(0xFF86DBA0),
    bad: Color(0xFFFFA598),
    shadow: Color(0x99000000),
    lightCard: false,
    categories: [
      CategoryColour(Color(0xFF285D9D), Color(0xFFF0F6FD)),
      CategoryColour(Color(0xFF984725), Color(0xFFFFF2ED)),
      CategoryColour(Color(0xFF086D39), Color(0xFFEEF8F0)),
      CategoryColour(Color(0xFF8D3F6B), Color(0xFFFDF1F7)),
      CategoryColour(Color(0xFF684C96), Color(0xFFF6F3FE)),
      CategoryColour(Color(0xFF08686C), Color(0xFFEAF8F9)),
    ],
  );
}

/// A category's band, and the words on it.
class CategoryColour {
  const CategoryColour(this.fill, this.ink);
  final Color fill, ink;
}

/// Corner sizes.
class Corner {
  static const panel = 24.0;
  static const key = 20.0;
  static const button = 15.0;
  static const pill = 14.0;
  static const box = 13.0;
}

/// Movement.
class Move {
  static const out = Cubic(.22, 1, .36, 1);
  static const spring = Cubic(.34, 1.5, .64, 1);
  static const flip = Duration(milliseconds: 620);
  static const enter = Duration(milliseconds: 420);
  static const leave = Duration(milliseconds: 320);
  static const open = Duration(milliseconds: 360);
}

/// Letters. `rounded` is for the app; `book` is for words, quotes and questions on a card.
class Letters {
  static const rounded = 'MPLUSRounded';
  static const book = 'Literata';

  static const title = TextStyle(fontSize: 32, height: 1.12, fontWeight: FontWeight.w800, letterSpacing: -.38);
  static const heading = TextStyle(fontSize: 20, height: 1.25, fontWeight: FontWeight.w800, letterSpacing: -.14);
  static const name = TextStyle(fontSize: 16.5, height: 1.28, fontWeight: FontWeight.w700);
  static const body = TextStyle(fontSize: 15.5, height: 1.42, fontWeight: FontWeight.w500, letterSpacing: 0);
  static const small = TextStyle(fontSize: 14, height: 1.38, fontWeight: FontWeight.w500);
  static const meaning = TextStyle(fontSize: 20, height: 1.4, fontWeight: FontWeight.w500);
  static const count = TextStyle(fontSize: 22, height: 1.2, fontWeight: FontWeight.w800, letterSpacing: -.26, fontFeatures: [FontFeature.tabularFigures()]);
  static const key = TextStyle(fontSize: 18, height: 1.2, fontWeight: FontWeight.w800);

  /// A command or a shortcut.
  static const code = TextStyle(fontFamily: 'monospace', fontSize: 17, height: 1.4, fontWeight: FontWeight.w700);

  /// A word or a quote.
  static TextStyle word(double size, {double height = 1.06}) =>
      TextStyle(fontFamily: book, fontSize: size, height: height, fontWeight: FontWeight.w600, letterSpacing: size * -.015);

  /// A question.
  static const question = TextStyle(fontFamily: book, fontSize: 27, height: 1.24, fontWeight: FontWeight.w700, letterSpacing: -.4);
}
