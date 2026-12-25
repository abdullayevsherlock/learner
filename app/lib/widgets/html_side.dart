import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../data/models.dart';
import '../look.dart';
import 'pieces.dart';

/// One side of an `html` card: a page that fills all of it, the band on top too.
///
/// The page only shows and moves. Every touch goes to the card around it, so it flips and swipes like any
/// other card. It has no network, and it stands still while its side is not up (that comes in as [TickerMode]).
class HtmlSide extends StatefulWidget {
  const HtmlSide({super.key, required this.card, required this.front, required this.plain});
  final Flashcard card;
  final bool front;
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
    // The page gets the size of the letters from the app, so the phone must not change them once more.
    if (_web?.platform case final AndroidWebViewController android) android.setTextZoom(100);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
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

  /// Again only when something it was told changed: the card, its place, the letters, or day and night.
  void _load() {
    final card = widget.card, front = widget.front;
    final page = htmlPage(
      (front ? card.frontHtml : card.backHtml) ?? '',
      card: card,
      look: Look.of(context),
      front: front,
      letters: MediaQuery.textScalerOf(context).scale(1),
    );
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

/// The whole page around a card's own [html]. The app tells it everything it could need, the way a widget gets its
/// arguments: as CSS variables, as classes on `html`, and as `app` for a script. **It only tells.** What the card
/// does with it is up to the card. One that wants the look of the app's own cards asks for `assets/card.css`.
///
/// What a card can count on is in the contract, so add here, but do not rename.
String htmlPage(String html, {required Flashcard card, required Look look, required bool front, double letters = 1}) {
  final sub = card.sub, band = look.colourOf(sub.home.colour), night = !look.lightCard;
  final colours = {
    'card': look.card, 'card2': look.card2, 'lip': look.cardLip, 'ink': look.cardInk, 'ink2': look.cardInk2, //
    'mark': look.mark, 'accent': look.accent, 'accent-ink': look.accentInk, 'good': look.good, 'bad': look.bad,
    'band': band.fill, 'band-ink': band.ink,
    for (final (i, c) in look.categories.indexed) ...{'c$i': c.fill, 'c$i-ink': c.ink},
  };
  final texts = {'place': '${sub.home.name}, ${sub.name}', 'emoji': sub.home.emoji, 'from': card.from ?? ''};
  final variables = [
    for (final c in colours.entries) '--${c.key}:${_css(c.value)}',
    for (final t in texts.entries) '--${t.key}:"${t.value.replaceAll(RegExp(r'[\\"<\n]'), ' ')}"',
    '--letters:$letters',
  ];
  final app = {
    'night': night, 'side': front ? 'front' : 'back', 'letters': letters, //
    'category': sub.home.name, 'sub': sub.name, 'emoji': sub.home.emoji,
    'card': {'title': card.title, 'ask': card.ask, 'answer': card.answer, 'from': card.from},
    'colours': {for (final c in colours.entries) c.key: _css(c.value)},
  };
  String font(String family, int weight, String file) => '@font-face{font-family:$family;font-weight:$weight;src:url(fonts/$file.ttf)}';
  return '''
<!DOCTYPE html><html lang="en" class="${night ? 'night' : 'day'} ${front ? 'front' : 'back'}"><head><meta charset="utf-8">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline' file:; script-src 'unsafe-inline'; font-src file: data:; img-src data:; media-src data:">
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>
${font(Letters.rounded, 500, 'MPLUSRounded1c-Medium')}
${font(Letters.rounded, 700, 'MPLUSRounded1c-Bold')}
${font(Letters.rounded, 800, 'MPLUSRounded1c-ExtraBold')}
${font(Letters.book, 600, 'Literata-600')}
${font(Letters.book, 700, 'Literata-650')}
:root{color-scheme:${night ? 'dark' : 'light'};${variables.join(';')};font-size:calc(16px*var(--letters))}
*{box-sizing:border-box}
html,body{height:100%;margin:0;overflow:hidden}
body{background:var(--card);color:var(--ink);font-family:${Letters.rounded},sans-serif}
html:not(.up) *,html:not(.up) ::before,html:not(.up) ::after{animation-play-state:paused!important}
</style>
<script>
const app=${jsonEncode(app).replaceAll('<', r'\u003c')};
function learnerUp(up){document.documentElement.classList.toggle('up',up);dispatchEvent(new Event(up?'up':'down'))}
function learnerFit(){ // a part of card.css: nothing scrolls on a card, so what is too much gets smaller
  const main=document.querySelector('main');
  if(!main||!document.querySelector('link[href="card.css"]'))return;
  for(let fit=1;fit>.55;fit-=.05){
    document.documentElement.style.setProperty('--fit',fit);
    const box=main.getBoundingClientRect(),style=getComputedStyle(main);
    const right=box.right-parseFloat(style.paddingRight)+1,bottom=box.bottom-parseFloat(style.paddingBottom)+1;
    if([...main.children].every(c=>{const r=c.getBoundingClientRect();return r.bottom<=bottom&&r.right<=right&&c.scrollWidth<=c.clientWidth+1}))break;
  }
}
addEventListener('load',()=>document.fonts.ready.then(()=>{learnerFit();requestAnimationFrame(()=>requestAnimationFrame(()=>window.Learner?.postMessage('drawn')))}))
</script></head><body>
$html
</body></html>''';
}

String _css(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
