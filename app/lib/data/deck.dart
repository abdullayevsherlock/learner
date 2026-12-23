import 'package:flutter/foundation.dart' show ChangeNotifier;

import 'models.dart';
import 'sample.dart';

/// All the cards, and what was reviewed today. Nothing is saved yet: closing the app starts over.
class Deck extends ChangeNotifier {
  Deck({this.categories = sampleCategories, this.subs = sampleSubs, this.cards = sampleCards});

  final List<Category> categories;
  final List<Sub> subs;
  final List<Flashcard> cards;
  final List<bool> lastSixDays = sampleWeek;

  final Set<String> _done = {}; // remembered or read today

  List<Flashcard> get today => [for (final c in cards) if (!_done.contains(c.id)) c];
  bool get startedToday => _done.isNotEmpty;

  /// A forgotten card stays in Today; the others are done.
  void grade(Flashcard card, Grade grade) {
    grade == Grade.forgot ? _done.remove(card.id) : _done.add(card.id);
    notifyListeners();
  }

  void startOver() {
    _done.clear();
    notifyListeners();
  }

  List<Sub> subsOf(Category category) => [for (final s in subs) if (s.parents.contains(category)) s];
  List<Flashcard> cardsOf(Sub sub) => [for (final c in cards) if (c.sub == sub) c];
  List<Flashcard> cardsIn(Category category) => [for (final c in cards) if (c.sub.parents.contains(category)) c];
  int dueOf(Iterable<Flashcard> some) => some.where((c) => !_done.contains(c.id)).length;
}

int minutesFor(Iterable<Flashcard> cards) {
  final seconds = cards.fold(0, (sum, c) => sum + c.kind.seconds);
  return (seconds / 60).ceil();
}

String countOf(int n, String word) => '$n $word${n == 1 ? '' : 's'}';
