/// When a card comes back. Nothing of this is saved: it is worked out from the reviews.
library;

import 'package:fsrs/fsrs.dart' as fsrs;

import 'models.dart';

/// The day a moment belongs to. A day starts at 4 in the morning, so reviewing late at night still
/// counts for the evening before. It is a UTC date only so that every day is 24 hours long.
DateTime dayOf(DateTime time) {
  final t = time.toLocal();
  return DateTime.utc(t.year, t.month, t.hour < 4 ? t.day - 1 : t.day);
}

/// What the reviews of one card say. FSRS gets whole days, not hours: a card done on Monday evening
/// and on Tuesday morning was remembered for one day.
class Memory {
  // No fuzz: the same reviews must always give the same days, on every phone. No steps of minutes: a
  // forgotten card stays in Today anyway, until it is remembered.
  static final _fsrs = fsrs.Scheduler(learningSteps: const [], relearningSteps: const [], enableFuzzing: false);

  var _card = fsrs.Card(cardId: 0, due: DateTime.utc(2000));
  late final DateTime firstDay;
  late DateTime lastDay;
  late Grade last;
  bool _any = false;

  void add(Review review) {
    final day = dayOf(DateTime.parse(review.at));
    if (!_any) firstDay = day;
    _any = true;
    lastDay = day;
    last = review.grade;
    final rating = review.grade == Grade.forgot ? fsrs.Rating.again : fsrs.Rating.good;
    _card = _fsrs.reviewCard(_card, rating, reviewDateTime: day).card;
  }

  /// The day the card comes back.
  DateTime get due => last == Grade.forgot ? lastDay : _card.due;
}
