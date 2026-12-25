import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show ChangeNotifier, FlutterError, FlutterErrorDetails;

import 'deck.dart';
import 'models.dart';
import 'store.dart';

enum SyncState { notYet, syncing, done, away, wrongKey, failed }

/// Keeps the phone and the backend (`m-sync-api`, on the monoblock) the same. The rules are in the
/// contract, `lrn-contract.md`.
///
/// It syncs when the app opens, a few seconds after a change, and when the backend says that something
/// is new. No screen ever waits for it.
class Sync extends ChangeNotifier {
  Sync(this._deck, this._store, {required this.url, required this.key, this.last, this.pause = const Duration(seconds: 3)}) {
    _deck.onChange = () => _soon(pause);
  }

  /// The address and the key are given when the app is built (`tool/build.sh`), because this repo is
  /// public. Null without a key: then the app is only on the phone.
  static Future<Sync?> start(Deck deck, Store store) async {
    const key = String.fromEnvironment('LRN_KEY');
    const url = String.fromEnvironment('LRN_URL', defaultValue: 'http://10.42.0.1:8140/api/lrn');
    return key == '' ? null : Sync(deck, store, url: url, key: key, last: await store.lastSync());
  }

  final Deck _deck;
  final Store _store;
  final String url, key;
  final Duration pause; // from a change to its sync

  SyncState state = SyncState.notYet;
  DateTime? last; // when it worked the last time
  int waiting = 0; // changes that are not sent, when it did not work
  String problem = ''; // what went wrong, when it failed

  int _opened = 0; // how many times the app came to the screen; an old connection stops itself
  bool _open = false, _again = false;
  Future<void>? _running;
  WebSocket? _socket;
  Timer? _timer;

  /// The app is on the screen.
  void open() {
    if (_open) return;
    _open = true;
    _listen(++_opened);
    sync();
  }

  /// The app left the screen.
  void close() {
    _open = false;
    _socket?.close();
    _socket = null;
    if (_timer?.isActive ?? false) sync(); // what was just done, before Android stops the app
  }

  void _soon(Duration wait) {
    if (_timer?.isActive ?? false) return;
    _timer = Timer(wait, sync);
  }

  /// One at a time. If it is asked for during a sync, one more comes after.
  Future<void> sync() {
    _timer?.cancel();
    _again = true;
    return _running ??= _work();
  }

  Future<void> _work() async {
    _set(SyncState.syncing);
    var now = SyncState.done;
    try {
      while (_again) {
        _again = false;
        await _once();
      }
    } on _Refused catch (e) {
      now = e.code == 401 ? SyncState.wrongKey : SyncState.failed;
      problem = 'The monoblock answered ${e.code}: ${e.message}.';
      if (e.code >= 500 && _open) _soon(const Duration(minutes: 1));
    } on IOException {
      now = SyncState.away;
    } on TimeoutException {
      now = SyncState.away;
    } catch (e, stack) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: stack));
      now = SyncState.failed;
      problem = 'Something is wrong in the app: ${e.runtimeType}.';
    }
    if (now != SyncState.done) waiting = await _store.countUnsent();
    _running = null;
    _set(now);
    if (_again && _open) _soon(pause); // asked for while this one was failing
  }

  Future<void> _once() async {
    await _deck.saved;
    var sent = await _store.unsent();
    Json answer;
    try {
      answer = await _post(sent);
    } on _Refused catch (e) {
      if (e.code != 409) rethrow;
      await _store.sendAllAgain();
      sent = await _store.unsent();
      answer = await _post(sent);
    }
    final at = DateTime.now();
    if (await _store.receive(answer, sent: sent, at: at)) await _deck.reload();
    last = at;
  }

  Future<Json> _post(Json body) async {
    final client = _client();
    try {
      return await () async {
        final request = await client.postUrl(Uri.parse('$url/sync'));
        _key.forEach(request.headers.set);
        request.headers.contentType = ContentType.json;
        request.write(jsonEncode(body));
        final answer = await request.close();
        final text = await answer.transform(utf8.decoder).join();
        if (answer.statusCode != 200) {
          Object? error;
          try {
            error = (jsonDecode(text) as Map)['error'];
          } on Object {
            // not from the backend, or it is broken: the code says enough
          }
          throw _Refused(answer.statusCode, '${error ?? 'no reason'}');
        }
        return jsonDecode(text) as Json;
      }().timeout(const Duration(minutes: 1));
    } finally {
      client.close(force: true);
    }
  }

  /// Stays connected while the app is open. The backend says "changed" right after connecting and after
  /// every change. If the connection drops, it tries again, waiting a little longer each time.
  Future<void> _listen(int opened) async {
    bool wanted() => _open && opened == _opened;
    const first = Duration(seconds: 2), longest = Duration(seconds: 30);
    var wait = first;
    while (wanted()) {
      final client = _client();
      try {
        final WebSocket socket;
        try {
          socket = await WebSocket.connect('${url.replaceFirst('http', 'ws')}/live', headers: _key, customClient: client).timeout(const Duration(seconds: 10));
        } finally {
          client.close(force: true); // a connected socket does not need it any more
        }
        if (!wanted()) {
          socket.close();
          return;
        }
        socket.pingInterval = const Duration(seconds: 20); // so a lost Wi-Fi is noticed
        _socket = socket;
        wait = first;
        await for (final _ in socket) {
          if (wanted()) sync();
        }
      } on Object {
        // Not there. The sync itself says so in Settings.
      }
      if (!wanted()) return;
      await Future<void>.delayed(wait);
      wait = wait * 2 > longest ? longest : wait * 2;
    }
  }

  Map<String, String> get _key => {'Authorization': 'Bearer $key'};
  static HttpClient _client() => HttpClient()..connectionTimeout = const Duration(seconds: 3);

  void _set(SyncState now) {
    state = now;
    notifyListeners();
  }
}

/// The backend answered, but not with 200.
class _Refused implements Exception {
  const _Refused(this.code, this.message);
  final int code;
  final String message;
}
