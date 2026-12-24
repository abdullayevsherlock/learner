/// What the app starts with: the categories, and some cards that wait in the inbox.
/// This repo is public: no real cards here. The names given to [starterId] never change.
library;

import 'models.dart';

final _english = Category(id: starterId('english'), name: 'English', emoji: '💬', colour: 0, pos: 0);
final _books = Category(id: starterId('books'), name: 'Books', emoji: '📖', colour: 1, pos: 1);
final _swe = Category(id: starterId('swe'), name: 'SWE', emoji: '💻', colour: 2, pos: 2);
final _design = Category(id: starterId('design'), name: 'Design', emoji: '🎨', colour: 3, pos: 3);

final starterCategories = [_english, _books, _swe, _design];

final _words = Sub(id: starterId('words'), name: 'New words', parents: [_english], pos: 0);
final _phrases = Sub(id: starterId('phrases'), name: 'Phrases', parents: [_english], pos: 1);
final _better = Sub(id: starterId('better'), name: 'Say it better', parents: [_english], pos: 2);
final _quotes = Sub(id: starterId('quotes'), name: 'Quotes', parents: [_books], pos: 3);
final _summaries = Sub(id: starterId('summaries'), name: 'Summaries', parents: [_books], pos: 4);
final _apis = Sub(id: starterId('apis'), name: 'APIs', parents: [_swe], pos: 5);
final _databases = Sub(id: starterId('databases'), name: 'Databases', parents: [_swe], pos: 6);
final _systems = Sub(id: starterId('systems'), name: 'System design', parents: [_swe], pos: 7);
final _go = Sub(id: starterId('go'), name: 'Go', parents: [_swe], pos: 8);
final _network = Sub(id: starterId('network'), name: 'Network', parents: [_swe], pos: 9);
final _git = Sub(id: starterId('git'), name: 'Git', parents: [_swe], pos: 10);
final _shortcuts = Sub(id: starterId('shortcuts'), name: 'Tools and shortcuts', parents: [_swe], pos: 11);
final _bigTech = Sub(id: starterId('bigtech'), name: 'Big tech', parents: [_swe], pos: 12);
final _components = Sub(id: starterId('components'), name: 'Component names', parents: [_design], pos: 13);
final _designWords = Sub(id: starterId('designwords'), name: 'Design words', parents: [_design], pos: 14);

final starterSubs = [
  _words, _phrases, _better, _quotes, _summaries, _apis, _databases, _systems, //
  _go, _network, _git, _shortcuts, _bigTech, _components, _designWords,
];

Flashcard _card(String name, Sub sub, Kind kind, Json body) => Flashcard(
  id: starterId('card/$name'),
  sub: sub,
  kindName: kind.name,
  body: {'from': 'Came with the app', ...body},
  state: CardState.inbox,
);

final starterCards = [
  _card('articulate', _words, Kind.word, {
    'title': 'articulate',
    'sound': '/ɑːrˈtɪkjuleɪt/',
    'part': 'verb',
    'answer': 'To say a thought clearly, in good words.',
    'example': 'I know the answer, but I can’t *articulate* it.',
    'uzbek': 'fikrni aniq ifodalash',
  }),
  _card('snackbar', _components, Kind.picture, {
    'title': 'Snackbar',
    'ask': 'What is this called?',
    'demo': 'snackbar',
    'answer': 'A short message at the bottom that goes away by itself. On the web it is often called a toast.',
    'example_label': 'In a prompt',
    'example': 'After delete, show a *snackbar* with Undo for 5 seconds.',
  }),
  _card('idempotency', _apis, Kind.say, {
    'title': 'Idempotency',
    'ask': 'Explain idempotency to a new teammate, in two sentences.',
    'answer': 'Doing it twice leaves the same result as doing it once. So if the network fails, the client can safely send the same request again.',
    'points': ['Same result when repeated', 'Safe to retry', 'A real example'],
  }),
  _card('candid', _words, Kind.word, {
    'title': 'candid',
    'sound': '/ˈkændɪd/',
    'part': 'adjective',
    'answer': 'Honest, even when it is not easy to hear.',
    'example': 'Can I be *candid*? The plan won’t work.',
    'uzbek': 'ochiq, rostgo‘y',
  }),
  _card('flags', _bigTech, Kind.question, {
    'title': 'Feature flags',
    'ask': 'How can a team release code that nobody sees yet?',
    'answer': 'With feature flags. The code ships turned off, then opens for 1% of people, then for everyone. If something breaks, they turn it off without a new release.',
  }),
  _card('systems', _quotes, Kind.thought, {
    'title': 'You do not rise to the level of your goals. You fall to the level of your systems.',
    'ask': 'Where did you see this in your week?',
    'from': 'James Clear, Atomic Habits',
  }),
  _card('wrap', _phrases, Kind.word, {
    'title': 'to wrap your head around',
    'part': 'phrase',
    'answer': 'To understand something hard.',
    'example': 'I can’t *wrap my head around* this bug.',
    'uzbek': 'tushunib yetish',
  }),
  _card('skeleton', _components, Kind.picture, {
    'title': 'Skeleton screen',
    'ask': 'What is this called?',
    'demo': 'skeleton',
    'answer': 'Grey shapes shown while the real content loads, so waiting feels shorter.',
    'example_label': 'In a prompt',
    'example': 'While the list loads, show a *skeleton screen*, not a spinner.',
  }),
  _card('softreset', _git, Kind.question, {
    'title': 'Soft reset',
    'ask': 'How do you undo the last commit, but keep the changes?',
    'answer': 'The commit goes away and its changes stay staged, ready to commit again.',
    'code': 'git reset --soft HEAD~1',
  }),
  _card('429', _apis, Kind.question, {
    'title': 'Status 429',
    'ask': 'What does the status code 429 mean?',
    'answer': 'Too many requests. Wait, then try again. The Retry-After header can say how long.',
  }),
  _card('reluctant', _words, Kind.word, {
    'title': 'reluctant',
    'sound': '/rɪˈlʌktənt/',
    'part': 'adjective',
    'answer': 'Not really wanting to do something, so doing it slowly.',
    'example': 'She was *reluctant* to share the news.',
    'uzbek': 'istar-istamas',
  }),
  _card('wal', _databases, Kind.say, {
    'title': 'Write-ahead log',
    'ask': 'Why does a database write every change twice?',
    'answer': 'The change goes to a log first, then to the tables. After a crash the database replays the log, so nothing that was saved is lost.',
    'points': ['The log comes first', 'It is replayed after a crash', 'Saved means safe'],
  }),
  _card('openfile', _shortcuts, Kind.question, {
    'title': 'Quick open',
    'ask': 'In VS Code, how do you open any file by its name?',
    'answer': 'Type a few letters of the name, then Enter. Add a colon and a number to land on that line.',
    'code': 'Cmd + P',
  }),
  _card('dns', _network, Kind.question, {
    'title': 'DNS',
    'ask': 'What happens first when you open a site by its name?',
    'answer': 'DNS turns the name into an IP address. The answer is kept for a while, so the next visit is faster.',
  }),
  _card('reopentab', _shortcuts, Kind.question, {
    'title': 'Reopen a tab',
    'ask': 'You closed a Chrome tab by mistake. How do you get it back?',
    'answer': 'Press it again for the tab you closed before that.',
    'code': 'Cmd + Shift + T',
  }),
  _card('risk', _better, Kind.question, {
    'title': 'I’d suggest',
    'ask': 'Say it better: “I think we should wait.”',
    'answer': '“I’d suggest we wait.” It sounds sure of itself, and still polite.',
  }),
  _card('hashing', _systems, Kind.question, {
    'title': 'Consistent hashing',
    'ask': 'A cache server is added. How do you avoid moving every key?',
    'answer': 'Consistent hashing. Servers and keys sit on one ring, and a key belongs to the next server on it. A new server takes only the keys just before it.',
  }),
  _card('hierarchy', _designWords, Kind.question, {
    'title': 'Visual hierarchy',
    'ask': 'What makes the eye see one thing first?',
    'answer': 'Visual hierarchy: size, weight, colour and space say what matters most.',
    'example_label': 'In a prompt',
    'example': 'Make the price first in the *visual hierarchy*, then the name.',
  }),
  _card('forget', _summaries, Kind.question, {
    'title': 'Spacing',
    'ask': 'Why review a card just before you forget it?',
    'answer': 'Because remembering with a little effort makes the memory stronger. Reviewing too early changes almost nothing.',
  }),
  _card('select', _go, Kind.question, {
    'title': 'select',
    'ask': 'In Go, what does select do when two channels are ready?',
    'answer': 'It picks one of them at random, so no channel is always first.',
  }),
];
