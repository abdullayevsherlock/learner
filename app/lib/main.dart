import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/deck.dart';
import 'data/store.dart';
import 'data/versions.dart';
import 'look.dart';
import 'screens/home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(LearnerApp(deck: await Deck.open(await Store.open()), versions: await Versions.load()));
}

class LearnerApp extends StatelessWidget {
  const LearnerApp({super.key, required this.deck, required this.versions});
  final Deck deck;
  final Versions versions;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Learner',
    debugShowCheckedModeBanner: false,
    theme: _theme(Look.day, Brightness.light),
    darkTheme: _theme(Look.night, Brightness.dark),
    // Bigger phone letters are followed up to a point; past it the cards stop fitting.
    builder: (context, child) => MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: child!),
    home: HomeScreen(deck: deck, versions: versions),
  );

  static ThemeData _theme(Look look, Brightness brightness) => ThemeData(
    brightness: brightness,
    fontFamily: Letters.rounded,
    scaffoldBackgroundColor: look.ground.last,
    textTheme: TextTheme(bodyMedium: Letters.body.copyWith(color: look.ink)), // what a Text looks like by default
    splashFactory: InkSparkle.splashFactory,
    splashColor: look.cardInk.withValues(alpha: .08),
    highlightColor: look.cardInk.withValues(alpha: .05),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: look.mark,
      selectionColor: look.mark.withValues(alpha: .3),
      selectionHandleColor: look.mark,
    ),
  );
}
