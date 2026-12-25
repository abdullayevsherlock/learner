import 'dart:async';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../data/models.dart';
import '../look.dart';
import 'pieces.dart';

/// One side of an `html` card. The card's own page fills all of it, the band on top too.
///
/// The page only shows and moves. Every touch goes to the card around it, so it flips and swipes like any
/// other card. It has no network, and it stands still while its side is not up (that comes in as [TickerMode]).
class HtmlSide extends StatefulWidget {
  const HtmlSide({super.key, required this.card, required this.html, required this.plain});
  final Flashcard card;
  final String html;
  final Widget plain; // instead of the page, where there is no web view (in the tests)

  @override
  State<HtmlSide> createState() => _HtmlSideState();
}

class _HtmlSideState extends State<HtmlSide> {
  WebViewController? _web;
  String _page = '';
  bool _ready = false, _up = false;
  Timer? _late;

  @override
  void initState() {
    super.initState();
    if (WebViewPlatform.instance == null) return;
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (_) => NavigationDecision.prevent,
          // The page says itself when it is drawn. If its own script broke that, it is shown anyway.
          onPageFinished: (_) => _late = Timer(const Duration(milliseconds: 600), _drawn),
        ),
      )
      ..addJavaScriptChannel('Learner', onMessageReceived: (_) => _drawn());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The letters grow as in the rest of the app, and stop at the same point.
    if (_web?.platform case final AndroidWebViewController android) android.setTextZoom((MediaQuery.textScalerOf(context).scale(1) * 100).round());
    _load();
    final up = TickerMode.of(context);
    if (up == _up) return;
    _up = up;
    if (_ready) _tell();
  }

  @override
  void didUpdateWidget(HtmlSide old) {
    super.didUpdateWidget(old);
    _load();
  }

  @override
  void dispose() {
    _late?.cancel();
    super.dispose();
  }

  /// Again only when something on it changed: the card, its place, or day and night.
  void _load() {
    final page = htmlPage(widget.html, card: widget.card, look: Look.of(context));
    if (page == _page) return;
    _page = page;
    _ready = false;
    _late?.cancel();
    _web?.loadHtmlString(page, baseUrl: 'file:///android_asset/flutter_assets/assets/');
  }

  void _drawn() {
    _late?.cancel();
    if (_ready || !mounted) return;
    setState(() => _ready = true);
    _tell();
  }

  void _tell() => _web?.runJavaScript('learnerUp($_up)');

  @override
  Widget build(BuildContext context) {
    final web = _web;
    if (web == null) return widget.plain;
    return Panel(
      child: IgnorePointer(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // A little too big: its size is rounded down to whole pixels, and a thin line would stay open.
            Positioned(left: 0, top: 0, right: -1, bottom: -1, child: WebViewWidget(controller: web)),
            // The page is drawn under this cover until it is ready. Nothing fades on a side that is not up
            // (no animation runs there), so its cover goes at once, and the card turns to a finished page.
            AnimatedOpacity(
              opacity: _ready ? 0 : 1,
              duration: _up ? const Duration(milliseconds: 180) : Duration.zero,
              child: ColoredBox(color: Look.of(context).card),
            ),
          ],
        ),
      ),
    );
  }
}

WebViewController? _warm;

/// Starts the phone's web view before the first html card needs it: the first start is the slow one.
void warmUpPages() {
  if (_warm == null && WebViewPlatform.instance != null) _warm = WebViewController()..loadHtmlString('');
}

/// The whole page around a card's own [html]: the app's letters and colours to use, and nothing from outside.
/// What a card can count on is in the contract, so add here, but do not rename.
String htmlPage(String html, {required Flashcard card, required Look look}) {
  final band = look.colourOf(card.sub.home.colour);
  final place = '${card.sub.home.name}, ${card.sub.name}'.replaceAll(RegExp(r'[\\"<\n]'), ' ');
  final colours = {
    'card': look.card, 'card2': look.card2, 'ink': look.cardInk, 'ink2': look.cardInk2, 'mark': look.mark, //
    'accent': look.accent, 'accent-ink': look.accentInk, 'good': look.good, 'bad': look.bad, 'band': band.fill, 'band-ink': band.ink,
  };
  String font(String family, int weight, String file) =>
      '@font-face{font-family:$family;font-weight:$weight;src:url(fonts/$file.ttf)}';
  return '''
<!DOCTYPE html><html lang="en"><head><meta charset="utf-8">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline'; font-src file: data:; img-src data:; media-src data:">
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>
${font(Letters.rounded, 500, 'MPLUSRounded1c-Medium')}
${font(Letters.rounded, 700, 'MPLUSRounded1c-Bold')}
${font(Letters.rounded, 800, 'MPLUSRounded1c-ExtraBold')}
${font(Letters.book, 600, 'Literata-600')}
${font(Letters.book, 700, 'Literata-650')}
:root{color-scheme:${look.lightCard ? 'light' : 'dark'};--place:"$place";${[for (final c in colours.entries) '--${c.key}:${_css(c.value)}'].join(';')}}
*{box-sizing:border-box}
html,body{height:100%;margin:0;overflow:hidden}
body{padding:22px;background:var(--card);color:var(--ink);font:500 16px/1.42 ${Letters.rounded},sans-serif}
html:not(.up) *,html:not(.up) ::before,html:not(.up) ::after{animation-play-state:paused!important}
</style>
<script>
function learnerUp(up){document.documentElement.classList.toggle('up',up);dispatchEvent(new Event(up?'up':'down'))}
addEventListener('load',()=>document.fonts.ready.then(()=>requestAnimationFrame(()=>requestAnimationFrame(()=>Learner.postMessage('drawn')))))
</script></head><body>
$html
</body></html>''';
}

String _css(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
