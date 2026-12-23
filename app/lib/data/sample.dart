/// Sample cards, so the look can be tried on a phone. This repo is public: no real cards here.
library;

import 'models.dart';

const english = Category(id: 'english', name: 'English', emoji: '💬', colour: 0);
const books = Category(id: 'books', name: 'Books', emoji: '📖', colour: 1);
const backend = Category(id: 'backend', name: 'Backend', emoji: '⚙️', colour: 2);
const design = Category(id: 'design', name: 'Design', emoji: '🎨', colour: 3);
const bigTech = Category(id: 'bigtech', name: 'Big tech', emoji: '🏙️', colour: 4);

const sampleCategories = [english, books, backend, design, bigTech];

const _words = Sub(id: 'words', name: 'New words', parents: [english]);
const _phrases = Sub(id: 'phrases', name: 'Phrases', parents: [english]);
const _better = Sub(id: 'better', name: 'Say it better', parents: [english]);
const _quotes = Sub(id: 'quotes', name: 'Quotes', parents: [books]);
const _summaries = Sub(id: 'summaries', name: 'Summaries', parents: [books]);
const _apis = Sub(id: 'apis', name: 'APIs', parents: [backend]);
const _databases = Sub(id: 'databases', name: 'Databases', parents: [backend]);
const _systems = Sub(id: 'systems', name: 'System design', parents: [backend, bigTech]);
const _go = Sub(id: 'go', name: 'Go', parents: [backend]);
const _components = Sub(id: 'components', name: 'Component names', parents: [design]);
const _designWords = Sub(id: 'designwords', name: 'Design words', parents: [design]);
const _howBuilt = Sub(id: 'howbuilt', name: 'How they build', parents: [bigTech]);

const sampleSubs = [
  _words, _phrases, _better, _quotes, _summaries, _apis, //
  _databases, _systems, _go, _components, _designWords, _howBuilt,
];

/// The six days before today: done or not.
const sampleWeek = [true, true, false, true, true, true];

/// In the order they come up in a review.
const sampleCards = [
  Flashcard(
    id: 'articulate', sub: _words, kind: Kind.word, title: 'articulate', sound: '/ɑːrˈtɪkjuleɪt/', part: 'verb',
    answer: 'To say a thought clearly, in good words.', example: 'I know the answer, but I can’t *articulate* it.',
    uzbek: 'fikrni aniq ifodalash', from: 'Sample card',
  ),
  Flashcard(
    id: 'snackbar', sub: _components, kind: Kind.picture, title: 'Snackbar', ask: 'What is this called?', demo: Demo.snackbar,
    answer: 'A short message at the bottom that goes away by itself. On the web it is often called a toast.',
    exampleLabel: 'In a prompt', example: 'After delete, show a *snackbar* with Undo for 5 seconds.', from: 'Sample card',
  ),
  Flashcard(
    id: 'idempotency', sub: _apis, kind: Kind.say, title: 'Idempotency',
    ask: 'Explain idempotency to a new teammate, in two sentences.',
    answer: 'Doing it twice leaves the same result as doing it once. So if the network fails, the client can safely send the same request again.',
    points: ['Same result when repeated', 'Safe to retry', 'A real example'], from: 'Sample card',
  ),
  Flashcard(
    id: 'candid', sub: _words, kind: Kind.word, title: 'candid', sound: '/ˈkændɪd/', part: 'adjective',
    answer: 'Honest, even when it is not easy to hear.', example: 'Can I be *candid*? The plan won’t work.',
    uzbek: 'ochiq, rostgo‘y', from: 'Sample card',
  ),
  Flashcard(
    id: 'flags', sub: _howBuilt, kind: Kind.question, title: 'Feature flags', ask: 'How can a team release code that nobody sees yet?',
    answer: 'With feature flags. The code ships turned off, then opens for 1% of people, then for everyone. If something breaks, they turn it off without a new release.',
    from: 'Sample card',
  ),
  Flashcard(
    id: 'systems', sub: _quotes, kind: Kind.thought,
    title: 'You do not rise to the level of your goals. You fall to the level of your systems.',
    ask: 'Where did you see this in your week?', from: 'James Clear, Atomic Habits',
  ),
  Flashcard(
    id: 'wrap', sub: _phrases, kind: Kind.word, title: 'to wrap your head around', part: 'phrase',
    answer: 'To understand something hard.', example: 'I can’t *wrap my head around* this bug.',
    uzbek: 'tushunib yetish', from: 'Sample card',
  ),
  Flashcard(
    id: 'skeleton', sub: _components, kind: Kind.picture, title: 'Skeleton screen', ask: 'What is this called?', demo: Demo.skeleton,
    answer: 'Grey shapes shown while the real content loads, so waiting feels shorter.',
    exampleLabel: 'In a prompt', example: 'While the list loads, show a *skeleton screen*, not a spinner.', from: 'Sample card',
  ),
  Flashcard(
    id: '429', sub: _apis, kind: Kind.question, title: 'Status 429', ask: 'What does the status code 429 mean?',
    answer: 'Too many requests. Wait, then try again. The Retry-After header can say how long.', from: 'Sample card',
  ),
  Flashcard(
    id: 'reluctant', sub: _words, kind: Kind.word, title: 'reluctant', sound: '/rɪˈlʌktənt/', part: 'adjective',
    answer: 'Not really wanting to do something, so doing it slowly.', example: 'She was *reluctant* to share the news.',
    uzbek: 'istar-istamas', from: 'Sample card',
  ),
  Flashcard(
    id: 'wal', sub: _databases, kind: Kind.say, title: 'Write-ahead log', ask: 'Why does a database write every change twice?',
    answer: 'The change goes to a log first, then to the tables. After a crash the database replays the log, so nothing that was saved is lost.',
    points: ['The log comes first', 'It is replayed after a crash', 'Saved means safe'], from: 'Sample card',
  ),
  Flashcard(
    id: 'risk', sub: _better, kind: Kind.question, title: 'I’d suggest', ask: 'Say it better: “I think we should wait.”',
    answer: '“I’d suggest we wait.” It sounds sure of itself, and still polite.', from: 'Sample card',
  ),
  Flashcard(
    id: 'hashing', sub: _systems, kind: Kind.question, title: 'Consistent hashing', ask: 'A cache server is added. How do you avoid moving every key?',
    answer: 'Consistent hashing. Servers and keys sit on one ring, and a key belongs to the next server on it. A new server takes only the keys just before it.',
    from: 'Sample card',
  ),
  Flashcard(
    id: 'hierarchy', sub: _designWords, kind: Kind.question, title: 'Visual hierarchy', ask: 'What makes the eye see one thing first?',
    answer: 'Visual hierarchy: size, weight, colour and space say what matters most.',
    exampleLabel: 'In a prompt', example: 'Make the price first in the *visual hierarchy*, then the name.', from: 'Sample card',
  ),
  Flashcard(
    id: 'forget', sub: _summaries, kind: Kind.question, title: 'Spacing', ask: 'Why review a card just before you forget it?',
    answer: 'Because remembering with a little effort makes the memory stronger. Reviewing too early changes almost nothing.', from: 'Sample card',
  ),
  Flashcard(
    id: 'select', sub: _go, kind: Kind.question, title: 'select', ask: 'In Go, what does select do when two channels are ready?',
    answer: 'It picks one of them at random, so no channel is always first.', from: 'Sample card',
  ),
];
