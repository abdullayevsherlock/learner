import 'package:flutter/foundation.dart' show ChangeNotifier, FlutterError, FlutterErrorDetails;

import 'models.dart';
import 'paste.dart';
import 'schedule.dart';
import 'starter.dart';
import 'store.dart';

/// Everything the screens show. It is all in memory; every change is also saved in the [Store].
class Deck extends ChangeNotifier {
  Deck({
    required List<Category> categories,
    required this.subs,
    List<Flashcard> cards = const [],
    List<Note> notes = const [],
    List<Review> reviews = const [],
    this.newPerDay = 10,
    DateTime Function()? now,
    Store? store,
  }) : _categories = categories,
       _cards = {for (final c in cards) c.id: c},
       _notes = {for (final n in notes) n.id: n},
       _now = now ?? DateTime.now,
       _store = store {
    reviews.forEach(_remember);
  }

  static Future<Deck> open(Store store, {DateTime Function()? now}) async {
    await store.addMissing('cats', starterCategories.map((c) => c.toJson()));
    await store.addMissing('subs', starterSubs.map((s) => s.toJson()));
    await store.addMissing('cards', starterCards.map((c) => c.toJson()));

    int place(int a, int b, String nameA, String nameB) => a != b ? a - b : nameA.compareTo(nameB);
    final categories = [for (final j in await store.all('cats')) Category.fromJson(j)]..sort((a, b) => place(a.pos, b.pos, a.name, b.name));
    final byId = {for (final c in categories) c.id: c};
    final subs = [for (final j in await store.all('subs')) Sub.fromJson(j, byId)]..sort((a, b) => place(a.pos, b.pos, a.name, b.name));
    final subById = {for (final s in subs) s.id: s};
    // A place this phone does not know keeps its id, so saving the card does not lose it.
    Sub subOf(String? id) => id == null ? noSub : subById[id] ??= Sub(id: id, name: noSub.name, parents: const [noCategory]);
    return Deck(
      categories: categories,
      subs: subs,
      cards: [for (final j in await store.all('cards')) Flashcard.fromJson(j, subOf)],
      notes: [for (final j in await store.all('notes')) Note.fromJson(j)],
      reviews: [for (final j in await store.all('reviews')) Review.fromJson(j)],
      now: now,
      store: store,
    );
  }

  final List<Category> _categories;
  final List<Sub> subs;
  final Map<String, Flashcard> _cards;
  final Map<String, Note> _notes;
  final Map<String, Memory> _memory = {}; // by card
  final Set<DateTime> _days = {}; // days with a review
  final int newPerDay; // how many cards that were never reviewed come into Today in a day
  final DateTime Function() _now;
  final Store? _store;

  /// Told when something could not be saved, so the owner knows.
  void Function()? onSaveFailed;

  // ---------- Today ----------

  /// First the cards that come back, the longest waiting first; then some new ones.
  List<Flashcard> get today {
    final day = dayOf(_now()), back = <Flashcard>[], fresh = <Flashcard>[];
    var started = 0; // new ones that were already begun today
    for (final card in cards) {
      final memory = _memory[card.id];
      if (memory == null) {
        fresh.add(card);
      } else {
        if (memory.firstDay == day) started++;
        if (!memory.due.isAfter(day)) back.add(card);
      }
    }
    final order = {for (final (i, c) in back.indexed) c.id: i};
    back.sort((a, b) {
      final byDay = _memory[a.id]!.due.compareTo(_memory[b.id]!.due);
      return byDay != 0 ? byDay : order[a.id]! - order[b.id]!;
    });
    final room = newPerDay - started;
    return [...back, if (room > 0) ...fresh.take(room)];
  }

  /// New cards that do not fit in today.
  int get waiting => cards.where((c) => !_memory.containsKey(c.id)).length - today.where((c) => !_memory.containsKey(c.id)).length;

  bool get startedToday => _days.contains(dayOf(_now()));

  /// The last six days and today: was anything reviewed?
  List<(DateTime, bool)> get week {
    final day = dayOf(_now());
    return [
      for (var ago = 6; ago >= 0; ago--)
        if (day.subtract(Duration(days: ago)) case final d) (d, _days.contains(d)),
    ];
  }

  /// A forgotten card stays in Today until it is remembered.
  void grade(Flashcard card, Grade grade, {Duration took = Duration.zero}) {
    final review = Review(id: newId(), cardId: card.id, grade: grade, tookMs: took.inMilliseconds, at: stamp(_now()));
    _remember(review);
    _save('reviews', [review.toJson()]);
    notifyListeners();
  }

  void _remember(Review review) {
    (_memory[review.cardId] ??= Memory()).add(review);
    _days.add(dayOf(DateTime.parse(review.at)));
  }

  /// The app came back to the screen; it may be another day.
  void refresh() => notifyListeners();

  // ---------- Library ----------

  List<Flashcard> get cards => [for (final c in _cards.values) if (c.state == CardState.active) c];

  List<Category> get categories => [..._categories, if (cards.any((c) => !c.hasPlace)) noCategory];
  List<Sub> subsOf(Category category) =>
      category == noCategory ? {for (final c in cards) if (!c.hasPlace) c.sub}.toList() : [for (final s in subs) if (s.parents.contains(category)) s];
  List<Flashcard> cardsOf(Sub sub) => [for (final c in cards) if (c.sub == sub) c];
  List<Flashcard> cardsIn(Category category) => [for (final c in cards) if (c.sub.parents.contains(category)) c];
  int dueOf(Iterable<Flashcard> some) {
    final due = {for (final c in today) c.id};
    return some.where((c) => due.contains(c.id)).length;
  }

  // ---------- Inbox ----------

  List<Flashcard> get inbox => [for (final c in _cards.values) if (c.state == CardState.inbox) c];

  /// Newest first.
  List<Note> get notes => _notes.values.toList().reversed.toList();

  /// Keeps a card, drops it, puts it back in the inbox, or gives it another place.
  void move(Flashcard card, {CardState? state, Sub? sub}) => _putCards([_cards[card.id]!.moved(_now(), state: state, sub: sub)]);

  /// Saves what was written under "+". Cards pasted as JSON go to the inbox, anything else is a note.
  /// Answers how many new cards came, or null for a note. Throws [BadCards].
  int? add(String text) {
    final pasted = readCards(text, subs: subs, now: _now());
    if (pasted == null) {
      final at = stamp(_now());
      _putNote(Note(id: newId(), text: text.trim(), createdAt: at, updatedAt: at));
      return null;
    }
    final before = _cards.length;
    _putCards({for (final c in pasted) if (!_cards.containsKey(c.id)) c.id: c}.values);
    return _cards.length - before;
  }

  void changeNote(Note note, String text) => _putNote(note.changed(_now(), text: text.trim()));
  void deleteNote(Note note) => _putNote(note.changed(_now(), deleted: true));

  void _putNote(Note note) {
    note.deletedAt == null ? _notes[note.id] = note : _notes.remove(note.id);
    _save('notes', [note.toJson()]);
    notifyListeners();
  }

  void _putCards(Iterable<Flashcard> cards) {
    for (final c in cards) {
      _cards[c.id] = c;
    }
    _save('cards', [for (final c in cards) c.toJson()]);
    notifyListeners();
  }

  Future<void> _save(String list, List<Json> items) async {
    try {
      await _store?.save(list, items);
    } catch (e, stack) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: stack));
      onSaveFailed?.call();
    }
  }
}

int minutesFor(Iterable<Flashcard> cards) {
  final seconds = cards.fold(0, (sum, c) => sum + c.kind.seconds);
  return (seconds / 60).ceil();
}

String countOf(int n, String word) => '$n $word${n == 1 ? '' : 's'}';
