/// What the app is made of. Step 2 saves these on the phone; now they come from sample.dart.
library;

class Category {
  const Category({required this.id, required this.name, required this.emoji, required this.colour});
  final String id, name, emoji;
  final int colour; // which of Look.categories
}

/// A subcategory lives in one category. It may also show in a second one, which is rare.
class Sub {
  const Sub({required this.id, required this.name, required this.parents});
  final String id, name;
  final List<Category> parents; // the first one is its home
  Category get home => parents.first;
}

/// How a card is reviewed.
enum Kind {
  word('Words', seconds: 20),
  picture('Look and name', seconds: 20),
  say('Say it yourself', seconds: 45),
  question('How it works', seconds: 25),
  thought('One thought', seconds: 30); // only read again, never graded

  const Kind(this.title, {required this.seconds});
  final String title; // its line in Today's plan
  final int seconds; // a guess, for "about 6 minutes"
}

/// The little moving pictures a picture card can show.
enum Demo { snackbar, skeleton }

class Flashcard {
  const Flashcard({
    required this.id,
    required this.sub,
    required this.kind,
    required this.title,
    this.ask,
    this.answer,
    this.example,
    this.exampleLabel,
    this.sound,
    this.part,
    this.uzbek,
    this.code,
    this.points = const [],
    this.demo,
    this.from,
  });

  final String id;
  final Sub sub;
  final Kind kind;
  final String title; // the word, the name, or the quote
  final String? ask; // the question on the front
  final String? answer;
  final String? example; // *stars* make a word strong
  final String? exampleLabel;
  final String? sound; // how to say it
  final String? part; // verb, noun…
  final String? uzbek;
  final String? code; // a command or a shortcut
  final List<String> points; // what a good answer says
  final Demo? demo;
  final String? from; // where the card came from, or who said the quote
}

enum Grade { forgot, good, seen }
