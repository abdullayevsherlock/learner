import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learner/data/store.dart';
import 'package:learner/data/sync.dart';
import 'package:learner/main.dart';

import 'helpers.dart';

/// Shows a state without any network.
class _Fixed extends Sync {
  _Fixed(super.deck, super.store) : super(url: '', key: '');
  @override
  void open() {}
  @override
  void close() {}
  void show(SyncState now, {int waiting = 0, DateTime? last, String problem = ''}) {
    state = now;
    this.waiting = waiting;
    this.last = last;
    this.problem = problem;
    notifyListeners();
  }
}

class _NoStore extends Fake implements Store {}

void main() {
  setUpAll(loadLetters);

  for (final (size, letters) in [(const Size(411, 914), 1.0), (const Size(360, 640), 1.3)]) {
    testWidgets('Settings says how the sync is: ${size.width.toInt()}, letters x$letters', (t) async {
      final deck = await start(t, size: size, letters: letters), sync = _Fixed(deck, _NoStore());
      await t.pumpWidget(LearnerApp(key: UniqueKey(), deck: deck, versions: knownVersions(), sync: sync));
      await tap(t, 'Progress');
      await tap(t, 'Settings');
      expect(find.text('It has not synced yet.'), findsOneWidget);

      final now = DateTime.now();
      sync.show(SyncState.done, last: DateTime(now.year, now.month, now.day, 9, 5));
      await settle(t);
      expect(find.text('Everything is synced'), findsOneWidget);
      expect(find.text('Last time: today at 09:05.'), findsOneWidget);

      sync.show(SyncState.away, waiting: 1, last: DateTime(2026, 9, 3, 21, 40));
      await settle(t);
      expect(find.text('1 change waits for its Wi-Fi. Last time: 3 September at 21:40.'), findsOneWidget);
      sync.show(SyncState.away, waiting: 12);
      await settle(t);
      expect(find.text('12 changes wait for its Wi-Fi. It has not synced yet.'), findsOneWidget);

      sync.show(SyncState.failed, problem: 'The monoblock answered 500: something went wrong.');
      await settle(t);
      expect(find.textContaining('something went wrong. Tell Claude.'), findsOneWidget);
      sync.show(SyncState.wrongKey);
      await settle(t);
      expect(find.textContaining('key. Tell Claude.'), findsOneWidget);
    });
  }
}
