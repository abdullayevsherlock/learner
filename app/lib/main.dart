import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/deck.dart';
import 'data/models.dart';
import 'data/store.dart';
import 'data/sync.dart';
import 'data/versions.dart';
import 'look.dart';
import 'screens/home.dart';
import 'widgets/html_side.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final store = await Store.open(), deck = await Deck.open(store);
  runApp(LearnerApp(deck: deck, versions: await Versions.load(), sync: await Sync.start(deck, store)));
  void warmUp() {
    if (!deck.cards.followedBy(deck.inbox).any((c) => c.kind == Kind.html)) return;
    deck.removeListener(warmUp);
    Timer(const Duration(seconds: 1), warmUpPages); // not while the first screen is being drawn
  }

  deck.addListener(warmUp); // the first html card can come with a sync
  warmUp();
}

class LearnerApp extends StatelessWidget {
  const LearnerApp({super.key, required this.deck, required this.versions, this.sync});
  final Deck deck;
  final Versions versions;
  final Sync? sync; // null when the app was built without the key

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Learner',
    debugShowCheckedModeBanner: false,
    theme: _theme(Look.day, Brightness.light),
    darkTheme: _theme(Look.night, Brightness.dark),
    // Bigger phone letters are followed up to a point; past it the cards stop fitting.
    builder: (context, child) => MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: child!),
    home: HomeScreen(deck: deck, versions: versions, sync: sync),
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
