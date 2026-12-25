import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learner/data/deck.dart';
import 'package:learner/data/models.dart';
import 'package:learner/data/starter.dart';
import 'package:learner/look.dart';
import 'package:learner/screens/review.dart';
import 'package:learner/widgets/html_side.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import 'helpers.dart';

Flashcard _page(Json body, {String id = 'a', Sub? sub}) => Flashcard(id: id, sub: sub ?? starterSubs.first, kindName: 'html', body: {'title': 'Stampede', 'ask': 'What is this?', 'answer': 'A stampede.', ...body});
final whole = _page({'front': '<b>front</b>', 'back': '<b>back</b>'});

void main() {
  setUpAll(loadLetters);
  tearDown(_FakeWeb.pages.clear);

  test('without one of its sides it is a simple card', () {
    expect(whole.kind, Kind.html);
    expect(_page({'front': '<b>x</b>'}).kind, Kind.question);
    expect(_page({'front': '<b>x</b>', 'back': 5}).kind, Kind.question);
  });

  test('the page is told everything: colours, day or night, its place, side, letters and texts', () {
    final day = htmlPage('<b>x</b>', card: whole, look: Look.day, front: true);
    expect(day, allOf(contains('--card:#fff9ec'), contains('--ink:#0b3a42'), contains('--place:"English, New words"'), contains('--letters:1.0'), contains('<b>x</b>')));
    expect(day, allOf(contains('class="day front"'), contains('"night":false'), contains('"side":"front"'), contains('"ask":"What is this?"')));
    expect(day, contains("default-src 'none'"), reason: 'no way out to the network');
    final night = htmlPage('', card: whole, look: Look.night, front: false, letters: 1.3);
    expect(night, allOf(contains('--card:#134852'), contains('class="night back"'), contains('"night":true'), contains('--letters:1.3')));
  });

  test('it is only told: the look of the other cards comes when the card asks for it', () async {
    final page = htmlPage('<b>x</b>', card: whole, look: Look.day, front: true);
    expect(page, isNot(anyOf(contains('<link'), contains('class="band"'))));
    expect(page.split('<body>').last.trim(), startsWith('<b>x</b>'));
    expect(await rootBundle.loadString('assets/card.css'), contains('.band::after'));
  });

  test('odd names and texts do not break the page', () {
    final odd = Sub(id: 's', name: r'a"b\c</style>', parents: [starterCategories.first]);
    final page = htmlPage('', card: _page({'answer': '</script><i>'}, sub: odd), look: Look.day, front: true);
    expect(page, contains('--place:"English, a b c /style>"'));
    expect(page, isNot(contains('</script><i>')));
  });

  testWidgets('where there is no web view, the card is simple and can be answered', (t) async {
    final deck = await _review(t);
    expect(find.text('What is this?'), findsOneWidget);
    await tap(t, 'Show answer');
    expect(find.text('A stampede.'), findsOneWidget);
    await tap(t, 'Got it');
    expect(find.text('Done for today'), findsOneWidget);
    expect(deck.today, isEmpty);
  });

  testWidgets('both pages load once, and only the side that is up moves', (t) async {
    WebViewPlatform.instance = _FakePlatform();
    addTearDown(() => _FakeWeb.pages.clear());
    await _review(t);
    expect(_FakeWeb.pages, hasLength(2));
    _FakeWeb side(String name) => _FakeWeb.pages.singleWhere((p) => p.loaded.single.contains('<b>$name</b>'));
    final front = side('front'), back = side('back');
    for (final p in [front, back]) {
      p.say!(const JavaScriptMessage(message: 'drawn'));
    }
    await settle(t);
    expect([front.told, back.told], [['learnerUp(true)'], ['learnerUp(false)']]);
    final covers = t.widgetList<FadeTransition>(find.descendant(of: find.byType(HtmlSide), matching: find.byType(FadeTransition)));
    expect([for (final c in covers) c.opacity.value], [0, 0], reason: 'the back is ready before the card turns');

    await t.tapAt(const Offset(200, 400)); // the page takes no touches: the card turns
    await settle(t);
    expect((front.told.last, back.told.last), ('learnerUp(false)', 'learnerUp(true)'));
    expect(find.text('Got it'), findsOneWidget);
    await t.tapAt(const Offset(200, 400));
    await settle(t);
    expect((front.told.last, back.told.last), ('learnerUp(true)', 'learnerUp(false)'));
    expect(_FakeWeb.pages, hasLength(2), reason: 'turning makes no new pages');

    t.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await settle(t);
    expect((front.loaded.length, back.loaded.length), (2, 2), reason: 'day has other colours');

    await t.fling(find.byType(ReviewScreen), const Offset(0, -300), 1500);
    await settle(t);
    expect(find.text('Done for today'), findsOneWidget);
  });
}

Future<Deck> _review(WidgetTester t) async {
  final deck = Deck(categories: starterCategories, subs: starterSubs, cards: [whole]);
  await start(t, cards: deck);
  await tap(t, 'Start');
  return deck;
}

class _FakePlatform extends WebViewPlatform {
  @override
  PlatformWebViewController createPlatformWebViewController(PlatformWebViewControllerCreationParams params) => _FakeWeb(params);
  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(PlatformNavigationDelegateCreationParams params) => _FakeGate(params);
  @override
  PlatformWebViewWidget createPlatformWebViewWidget(PlatformWebViewWidgetCreationParams params) => _FakeWidget(params);
}

class _FakeWeb extends PlatformWebViewController {
  _FakeWeb(super.params) : super.implementation() {
    pages.add(this);
  }
  static final pages = <_FakeWeb>[];
  final loaded = <String>[], told = <String>[];
  void Function(JavaScriptMessage)? say;

  @override
  Future<void> loadHtmlString(String html, {String? baseUrl}) async => loaded.add(html);
  @override
  Future<void> runJavaScript(String javaScript) async => told.add(javaScript);
  @override
  Future<void> addJavaScriptChannel(JavaScriptChannelParams params) async => say = params.onMessageReceived;
  @override
  Future<void> setJavaScriptMode(JavaScriptMode mode) async {}
  @override
  Future<void> setBackgroundColor(Color color) async {}
  @override
  Future<void> setPlatformNavigationDelegate(PlatformNavigationDelegate handler) async {}
}

class _FakeGate extends PlatformNavigationDelegate {
  _FakeGate(super.params) : super.implementation();
  @override
  Future<void> setOnNavigationRequest(NavigationRequestCallback onNavigationRequest) async {}
  @override
  Future<void> setOnPageFinished(PageEventCallback onPageFinished) async {}
}

class _FakeWidget extends PlatformWebViewWidget {
  _FakeWidget(super.params) : super.implementation();
  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
