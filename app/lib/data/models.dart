/// What the app is made of. The fields are the ones in the contract with the backend
/// (`lrn-contract.md`), so what is saved on the phone can be sent as it is.
library;

import 'package:uuid/uuid.dart';

String newId() => const Uuid().v4();

/// The id of something the app starts with. The same on every phone, so installing again makes no doubles.
String starterId(String name) => const Uuid().v5(Namespace.url.value, 'learner/$name');

/// Everything the app starts with has this old time, so any real change is newer and wins.
const starterTime = '2026-01-01T00:00:00.000Z';

/// A time the way it is saved and sent: UTC with milliseconds. As text they sort by time too.
String stamp(DateTime time) => DateTime.fromMillisecondsSinceEpoch(time.millisecondsSinceEpoch, isUtc: true).toIso8601String();

/// The time of a change: now, but always later than [before], even if the phone's clock is behind.
String stampAfter(String before, DateTime now) {
  final next = DateTime.parse(before).add(const Duration(milliseconds: 1));
  return stamp(now.isAfter(next) ? now : next);
}

typedef Json = Map<String, Object?>;

class Category {
  const Category({required this.id, required this.name, required this.emoji, required this.colour, this.pos = 0});
  Category.fromJson(Json j)
    : id = j['id'] as String,
      name = j['name'] as String,
      emoji = j['emoji'] as String,
      colour = j['colour'] as int,
      pos = j['pos'] as num;

  final String id, name, emoji;
  final int colour; // which of Look.categories
  final num pos; // the smaller one is shown first

  // After a sync the same category is a new object.
  @override
  bool operator ==(Object other) => other is Category && other.id == id;
  @override
  int get hashCode => id.hashCode;

  Json toJson() => {
    'id': id, 'name': name, 'emoji': emoji, 'colour': colour, 'pos': pos, //
    'created_at': starterTime, 'updated_at': starterTime, 'deleted_at': null,
  };
}

/// A subcategory lives in one category. It may also show in a second one, which is rare.
class Sub {
  const Sub({required this.id, required this.name, required this.parents, this.pos = 0});
  Sub.fromJson(Json j, Map<String, Category> categories)
    : id = j['id'] as String,
      name = j['name'] as String,
      parents = _known(j['cat_ids'] as List, categories),
      pos = j['pos'] as num;

  final String id, name;
  final List<Category> parents; // the first one is its home
  final num pos;
  Category get home => parents.first;

  @override
  bool operator ==(Object other) => other is Sub && other.id == id;
  @override
  int get hashCode => id.hashCode;

  static List<Category> _known(List<Object?> ids, Map<String, Category> categories) {
    final found = [for (final id in ids) ?categories[id]];
    return found.isEmpty ? const [noCategory] : found;
  }

  Json toJson() => {
    'id': id, 'name': name, 'cat_ids': [for (final p in parents) p.id], 'pos': pos, //
    'created_at': starterTime, 'updated_at': starterTime, 'deleted_at': null,
  };
}

/// Where a card is when nobody chose a place for it, or its place is gone.
const noCategory = Category(id: '', name: 'No place yet', emoji: '🗂️', colour: 5);
const noSub = Sub(id: '', name: 'Choose one', parents: [noCategory]);

/// How a card is reviewed.
enum Kind {
  word('Words', seconds: 20),
  picture('Look and name', seconds: 20),
  say('Say it yourself', seconds: 45),
  question('How it works', seconds: 25),
  html('One of a kind', seconds: 30), // Claude drew the whole card as a small web page
  thought('One thought', seconds: 30); // only read again, never graded

  const Kind(this.title, {required this.seconds});
  final String title; // its line in Today's plan
  final int seconds; // a guess, for "about 6 minutes"
}

/// The little moving pictures a picture card can show.
enum Demo { snackbar, skeleton }

/// Where a card is: waiting for the owner, being reviewed, or not wanted.
enum CardState { inbox, active, dropped }

/// [body] is what is on the card. It is kept whole, with the fields this app does not know too, and a
/// field that is missing never breaks a screen.
class Flashcard {
  const Flashcard({
    required this.id,
    required this.sub,
    required this.kindName,
    required this.body,
    this.state = CardState.active,
    this.createdAt = starterTime,
    this.updatedAt = starterTime,
  });
  Flashcard.fromJson(Json j, Sub Function(String? id) subOf)
    : id = j['id'] as String,
      sub = subOf(j['sub_id'] as String?),
      kindName = j['kind'] as String,
      body = switch (j['body']) {
        final Map<Object?, Object?> body => body.cast(),
        _ => const {}, // the backend does not check it, and one bad card must not stop the app
      },
      state = CardState.values.asNameMap()[j['state']] ?? CardState.dropped,
      createdAt = j['created_at'] as String,
      updatedAt = j['updated_at'] as String;

  final String id;
  final Sub sub;
  final String kindName;
  final Json body;
  final CardState state;
  final String createdAt, updatedAt;

  /// A kind this app does not know, or a page without one of its sides, is shown simply.
  Kind get kind => switch (Kind.values.asNameMap()[kindName]) {
    null => Kind.question,
    Kind.html when frontHtml == null || backHtml == null => Kind.question,
    final kind => kind,
  };
  bool get hasPlace => sub.home != noCategory;

  String get title => _text('title') ?? '?'; // the word, the name, or the quote
  String get ask => _text('ask') ?? title; // the question on the front
  String? get hint => _text('ask'); // on a thought it is optional
  String get answer => _text('answer') ?? '';
  String? get example => _text('example'); // *stars* make a word strong
  String? get exampleLabel => _text('example_label');
  String? get sound => _text('sound'); // how to say it
  String? get part => _text('part'); // verb, noun…
  String? get uzbek => _text('uzbek');
  String? get code => _text('code'); // a command or a shortcut
  String? get from => _text('from'); // where the card came from, or who said the quote
  String? get frontHtml => _text('front'); // the two sides of an html card
  String? get backHtml => _text('back');
  Demo? get demo => Demo.values.asNameMap()[_text('demo')];

  /// What a good answer says.
  List<String> get points => switch (body['points']) {
    final List<Object?> list => list.whereType<String>().toList(),
    _ => const [],
  };

  String? _text(String field) => switch (body[field]) {
    final String text when text.trim().isNotEmpty => text,
    _ => null,
  };

  Flashcard moved(DateTime now, {CardState? state, Sub? sub}) => Flashcard(
    id: id,
    sub: sub ?? this.sub,
    kindName: kindName,
    body: body,
    state: state ?? this.state,
    createdAt: createdAt,
    updatedAt: stampAfter(updatedAt, now),
  );

  Json toJson() => {
    'id': id, 'sub_id': sub.id.isEmpty ? null : sub.id, 'kind': kindName, 'state': state.name, 'body': body, //
    'created_at': createdAt, 'updated_at': updatedAt, 'deleted_at': null,
  };
}

/// Something rough the owner wrote down. Claude turns it into cards later.
class Note {
  const Note({required this.id, required this.text, required this.createdAt, required this.updatedAt, this.deletedAt});
  Note.fromJson(Json j)
    : id = j['id'] as String,
      text = j['text'] as String,
      createdAt = j['created_at'] as String,
      updatedAt = j['updated_at'] as String,
      deletedAt = j['deleted_at'] as String?;

  final String id, text, createdAt, updatedAt;
  final String? deletedAt;

  Note changed(DateTime now, {String? text, bool deleted = false}) {
    final at = stampAfter(updatedAt, now);
    return Note(id: id, text: text ?? this.text, createdAt: createdAt, updatedAt: at, deletedAt: deleted ? at : null);
  }

  Json toJson() => {'id': id, 'text': text, 'created_at': createdAt, 'updated_at': updatedAt, 'deleted_at': deletedAt};
}

enum Grade { forgot, good, seen }

/// One answer to a card. Only added, never changed.
class Review {
  const Review({required this.id, required this.cardId, required this.grade, required this.tookMs, required this.at});
  Review.fromJson(Json j)
    : id = j['id'] as String,
      cardId = j['card_id'] as String,
      grade = Grade.values.asNameMap()[j['grade']] ?? Grade.good,
      tookMs = j['took_ms'] as int,
      at = j['at'] as String;

  final String id, cardId, at;
  final Grade grade;
  final int tookMs;

  Json toJson() => {'id': id, 'card_id': cardId, 'grade': grade.name, 'took_ms': tookMs, 'at': at};
}
