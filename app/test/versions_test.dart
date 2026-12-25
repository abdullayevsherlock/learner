import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learner/data/versions.dart';

import 'helpers.dart';

/// The list with one more version on top, like GitHub has it after a new one is out.
String withNewer() => jsonEncode([
  {'version': '9.0.0', 'build': 900, 'date': '2027-01-02', 'title': 'Something new', 'changes': ['One thing']},
  ...jsonDecode(versionList) as List,
]);

void main() {
  setUpAll(loadLetters);

  test('the list says the same version as pubspec.yaml, and every version is one more', () {
    final list = Version.read(versionList);
    final pubspec = RegExp(r'^version: (\S+)$', multiLine: true).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1);
    expect('${list.first.name}+${list.first.build}', pubspec, reason: 'a new version needs a line in assets/versions.json');
    expect(list.map((v) => v.build), [for (var i = list.length; i > 0; i--) i]);
    for (final v in list) {
      expect(v.changes, isNotEmpty);
    }
  });

  test('is it the newest one?', () async {
    Future<Check> check(Future<String> Function() online) async {
      final versions = knownVersions(online: online);
      await versions.refresh();
      return versions.check;
    }

    expect(await check(() async => versionList), Check.newest);
    expect(await check(() async => jsonEncode((jsonDecode(versionList) as List).skip(1).toList())), Check.newest, reason: 'GitHub is behind');
    expect(await check(() async => withNewer()), Check.old);
    expect(await check(() async => throw const SocketException('off')), Check.noInternet);
    expect(await check(() async => throw const HttpException('404')), Check.failed);
    expect(await check(() async => '<html>sign in to the Wi-Fi</html>'), Check.failed);
    expect(await check(() async => '[]'), Check.failed);
  });

  for (final (size, letters) in [(const Size(411, 914), 1.0), (const Size(360, 640), 1.3)]) {
    testWidgets('Settings shows the version, and every change can be read: ${size.width.toInt()}, letters x$letters', (t) async {
      final versions = knownVersions(online: () async => withNewer()), mine = versions.mine;
      await start(t, size: size, letters: letters, versions: versions);
      await tap(t, 'Progress');
      expect(find.text('Version ${mine.name}'), findsOneWidget);
      await tap(t, 'Settings');
      expect(find.textContaining('9.0.0 is out.'), findsOneWidget);
      await tap(t, 'What changed');
      expect(find.text(mine.changes.first), findsNothing, reason: 'closed at first');
      for (final v in versions.all) {
        await t.scrollUntilVisible(find.text(v.title), 80, scrollable: find.byType(Scrollable).hitTestable().first);
        await t.ensureVisible(find.text(v.title)); // found can also mean: just under the edge
        await settle(t);
        await tap(t, v.title);
        await t.scrollUntilVisible(find.text(v.changes.last), 80, scrollable: find.byType(Scrollable).hitTestable().first);
      }
    });
  }

  testWidgets('without internet it says so, and a tap looks again', (t) async {
    var online = false;
    await start(t, versions: knownVersions(online: () async => online ? versionList : throw const SocketException('off')));
    await tap(t, 'Progress');
    await tap(t, 'Settings');
    expect(find.textContaining('No internet'), findsOneWidget);
    online = true;
    await tap(t, 'Version ${Version.read(versionList).first.name}');
    expect(find.text('You have the newest one'), findsOneWidget);
  });
}
