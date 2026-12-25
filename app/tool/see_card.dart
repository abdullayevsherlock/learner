// Writes the pages of html cards as the app would show them, for tool/see-card.sh. It is run by `flutter test`,
// because the colours and the page come from the app's own code.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:learner/data/models.dart';
import 'package:learner/data/starter.dart';
import 'package:learner/look.dart';
import 'package:learner/widgets/html_side.dart';

void main() => test('see a card', () {
  final out = Platform.environment['OUT']!, assets = '${Directory.current.path}/assets/';
  final cards = (jsonDecode(File(Platform.environment['CARD']!).readAsStringSync()) as Json)['cards'] as List;
  for (final (n, Json card) in cards.cast<Json>().indexed) {
    final sub = starterSubs.firstWhere((s) => s.name == card['place'], orElse: () => noSub);
    final shown = Flashcard(id: '$n', sub: sub, kindName: 'html', body: card['body'] as Json);
    final frames = StringBuffer();
    // The owner's phone by day and by night, and the worst case: a small phone with big letters.
    for (final (look, width, height, letters) in [(Look.day, 371, 722, 1.0), (Look.night, 371, 722, 1.0), (Look.day, 320, 444, 1.3)]) {
      for (final front in [true, false]) {
        final name = '$n-$width-${look.lightCard ? 'day' : 'night'}-${front ? 'front' : 'back'}.html';
        final page = htmlPage((front ? shown.frontHtml : shown.backHtml)!, card: shown, look: look, front: front, letters: letters);
        File('$out/$name').writeAsStringSync(
          page
              .replaceFirst('<meta charset="utf-8">', '<meta charset="utf-8"><base href="file://$assets">')
              .replaceFirst('</body>', "<script>addEventListener('load',()=>setTimeout(()=>{learnerUp(true);document.getAnimations().forEach(a=>{a.pause();a.currentTime=1000*location.hash.slice(1)})},300))</script></body>"),
        );
        frames.write('<iframe data-src="$name" width="$width" height="$height"></iframe>');
      }
    }
    File('$out/$n.html').writeAsStringSync(
      '<!DOCTYPE html><meta charset="utf-8"><style>body{margin:16px;background:#0b7582;display:flex;gap:16px;align-items:flex-start}'
      'iframe{flex:none;border:0;border-radius:24px}</style>$frames'
      '<script>for(const f of document.querySelectorAll("iframe"))f.src=f.dataset.src+location.hash</script>',
    );
  }
});
