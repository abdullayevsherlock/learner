import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:flutter/services.dart' show rootBundle;

/// One version of the app and what changed in it.
class Version {
  const Version({required this.name, required this.build, required this.date, required this.title, required this.changes});
  Version.fromJson(Map<String, Object?> j)
    : name = j['version'] as String,
      build = j['build'] as int,
      date = DateTime.parse(j['date'] as String),
      title = j['title'] as String,
      changes = (j['changes'] as List).cast<String>().toList();

  final String name, title;
  final int build; // one more in every version
  final DateTime date;
  final List<String> changes;

  /// The newest first.
  static List<Version> read(String json) =>
      [for (final j in jsonDecode(json) as List) Version.fromJson(j as Map<String, Object?>)]..sort((a, b) => b.build - a.build);
}

enum Check { notYet, checking, newest, old, noInternet, failed }

/// Every version up to this one, and whether a newer one is out.
///
/// The list is `assets/versions.json`. The app has it inside, and the same file on GitHub (the repo is
/// public) says what the newest version is. It is only asked when Settings opens.
class Versions extends ChangeNotifier {
  Versions(this._known, {Future<String> Function() ask = _askGitHub}) : _ask = ask, mine = _known.first;

  static Future<Versions> load() async => Versions(Version.read(await rootBundle.loadString('assets/versions.json')));

  List<Version> _known;
  final Future<String> Function() _ask;
  final Version mine; // the one on this phone
  Check check = Check.notYet;

  /// Newest first. Also the ones that are not on this phone yet, once they are known.
  List<Version> get all => _known;
  Version get newest => _known.first;

  Future<void> refresh() async {
    if (check == Check.checking) return;
    _set(Check.checking);
    try {
      final online = Version.read(await _ask());
      if (online.first.build > mine.build) _known = online;
      _set(online.first.build > mine.build ? Check.old : Check.newest);
    } on SocketException {
      _set(Check.noInternet);
    } catch (_) {
      _set(Check.failed);
    }
  }

  void _set(Check now) {
    check = now;
    notifyListeners();
  }

  static Future<String> _askGitHub() async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    try {
      return await () async {
        final request = await client.getUrl(Uri.https('raw.githubusercontent.com', '/abdullayevsherlock/learner/main/app/assets/versions.json'));
        final answer = await request.close();
        if (answer.statusCode != 200) throw HttpException('${answer.statusCode}');
        return await answer.transform(utf8.decoder).join();
      }().timeout(const Duration(seconds: 10));
    } finally {
      client.close(force: true);
    }
  }
}
