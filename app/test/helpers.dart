import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learner/data/deck.dart';
import 'package:learner/data/models.dart';
import 'package:learner/data/starter.dart';
import 'package:learner/data/versions.dart';
import 'package:learner/look.dart';
import 'package:learner/main.dart';

/// The real letters, so a text that does not fit is found here.
Future<void> loadLetters() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(rootBundle.load('assets/fonts/$f.ttf'));
    }
    await loader.load();
  }

  await load(Letters.rounded, ['MPLUSRounded1c-Medium', 'MPLUSRounded1c-Bold', 'MPLUSRounded1c-ExtraBold']);
  await load(Letters.book, ['Literata-600', 'Literata-650']);
}

/// The starter cards, all kept already and all in Today. Nothing is saved.
Deck keptDeck() => Deck(
  categories: starterCategories,
  subs: starterSubs,
  cards: [for (final c in starterCards) c.moved(DateTime.now(), state: CardState.active)],
  newPerDay: 100,
);

/// The real list of versions. [online] is what GitHub answers.
final versionList = File('assets/versions.json').readAsStringSync();
Versions knownVersions({Future<String> Function()? online}) => Versions(Version.read(versionList), ask: online ?? () async => versionList);

Future<Deck> start(WidgetTester t, {Size size = const Size(411, 914), double letters = 1, Brightness light = Brightness.dark, Deck? cards, Versions? versions}) async {
  t.view.physicalSize = size * 2;
  t.view.devicePixelRatio = 2;
  t.view.padding = const FakeViewPadding(top: 80, bottom: 48);
  t.view.viewPadding = const FakeViewPadding(top: 80, bottom: 48);
  t.platformDispatcher.platformBrightnessTestValue = light;
  t.platformDispatcher.textScaleFactorTestValue = letters;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
  final deck = cards ?? keptDeck();
  await t.pumpWidget(LearnerApp(deck: deck, versions: versions ?? knownVersions()));
  await t.pump();
  return deck;
}

/// The picture cards move forever, so waiting for everything to stop is not possible.
Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tap(WidgetTester t, String text) async {
  await t.tap(find.text(text).last);
  await settle(t);
}
