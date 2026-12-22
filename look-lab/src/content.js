/* Sample content only: made-up numbers, no real cards. This repo is public. */
const CATS = [
  {id: 'english', name: 'English', icon: 'languages', emoji: '💬', kids: ['words', 'phrases', 'say']},
  {id: 'books', name: 'Books', icon: 'book-open', emoji: '📖', kids: ['quotes', 'summaries']},
  {id: 'backend', name: 'Backend', icon: 'server', emoji: '⚙️', kids: ['apis', 'databases', 'sysdesign', 'go']},
  {id: 'frontend', name: 'Frontend', icon: 'panels-top-left', emoji: '🎨', kids: ['components', 'designwords']},
  {id: 'bigtech', name: 'Big tech', icon: 'building-2', emoji: '🏙️', kids: ['sysdesign', 'howbuilt']},
  {id: 'growth', name: 'Growth', icon: 'sprout', emoji: '🌱', kids: ['goals', 'habits']},
];
/* n = cards, due = today, know = share remembered (null: thoughts, never graded) */
const SUBS = {
  words: {name: 'New words', n: 96, due: 8, know: .84, cards: ['articulate', 'candid', 'reluctant', 'subtle']},
  phrases: {name: 'Phrases', n: 31, due: 3, know: .71, cards: ['to wrap your head around', 'on second thought', 'it depends on']},
  say: {name: 'Say it better', n: 15, due: 1, know: .6, cards: ['“I think” → “I’d suggest”', '“very big” → “huge”', '“a problem” → “a risk”']},
  quotes: {name: 'Quotes', n: 22, due: 0, know: null, cards: ['Goals and systems', 'Small steps every day', 'Read to think']},
  summaries: {name: 'Summaries', n: 36, due: 2, know: .78, cards: ['How habits start', 'Why we forget', 'Deep work in one idea']},
  apis: {name: 'APIs', n: 34, due: 3, know: .81, cards: ['Idempotency', 'What does 429 mean?', 'PUT or PATCH?']},
  databases: {name: 'Databases', n: 28, due: 2, know: .68, cards: ['Write-ahead log', 'B-tree index', 'Isolation levels']},
  sysdesign: {name: 'System design', n: 18, due: 1, know: .55, cards: ['Consistent hashing', 'Load balancer', 'Cache or queue?']},
  go: {name: 'Go', n: 16, due: 0, know: .9, cards: ['What select does', 'nil map or empty map', 'Context deadlines']},
  components: {name: 'Component names', n: 23, due: 3, know: .74, cards: ['Snackbar', 'Skeleton screen', 'Bottom sheet']},
  designwords: {name: 'Design words', n: 18, due: 0, know: .7, cards: ['Contrast', 'White space', 'Hierarchy']},
  howbuilt: {name: 'How they build', n: 27, due: 1, know: .63, cards: ['Feature flags', 'Error budget', 'One big repo']},
  goals: {name: 'Goals', n: 9, due: 0, know: null, cards: ['Read before sleep', 'Learn one new thing a day', 'Speak up in meetings']},
  habits: {name: 'Habits', n: 24, due: 0, know: .8, cards: ['Two-minute rule', 'Same time, same place', 'Plan tomorrow tonight']},
};
const PLAN = [
  {name: 'Words', n: 12, min: 4, c: 0, sub: 'English'},
  {name: 'Look and name', n: 3, min: 1, c: 3, sub: 'Frontend'},
  {name: 'Say it yourself', n: 3, min: 2, c: 2, sub: 'Backend'},
  {name: 'How it works', n: 6, min: 2, c: 4, sub: 'Backend, Big tech, Books'},
];
const QUOTE = {text: 'You do not rise to the level of your goals. You fall to the level of your systems.', by: 'James Clear, Atomic Habits'};
/* one small session: every kind of card once, and a second word */
const SESSION = [
  {kind: 'word', c: 0, sub: 'New words', word: 'articulate', say: '/ɑːrˈtɪkjuleɪt/', part: 'verb',
    mean: 'To say a thought clearly, in good words.', ex: 'I know the answer, but I can’t <b>articulate</b> it.', uz: 'fikrni aniq ifodalash', from: 'From your reading, page 41'},
  {kind: 'picture', c: 3, sub: 'Component names', ask: 'What is this called?', word: 'Snackbar',
    mean: 'A short message at the bottom that goes away by itself. It can hold one action, like Undo.', ex: 'On the web, people often say <b>toast</b>.', from: 'From a chat with Claude'},
  {kind: 'say', c: 2, sub: 'APIs', ask: 'Explain idempotency to a new teammate, in two sentences.', word: 'Idempotency',
    mean: 'Doing it twice leaves the same result as doing it once. So if the network fails, the client can safely send the same request again.',
    points: ['Same result when repeated', 'Safe to retry', 'A real example'], from: 'From a chat with Claude'},
  {kind: 'thought', c: 1, sub: 'Quotes', word: QUOTE.text, by: QUOTE.by, ask: 'Where did you see this in your week?'},
  {kind: 'word', c: 0, sub: 'New words', word: 'candid', say: '/ˈkændɪd/', part: 'adjective',
    mean: 'Honest, even when it is not easy to hear.', ex: 'Can I be <b>candid</b>? The plan won’t work.', uz: 'ochiq, rostgo‘y', from: 'From your reading, page 58'},
];
const NEWCARDS = [
  {c: 2, sub: 'APIs', q: 'What does the status code 429 mean?', a: 'Too many requests. Wait, then try again. The Retry-After header can say how long.', from: 'Your chat about rate limits'},
  {c: 0, sub: 'Phrases', q: 'to wrap your head around', a: 'To understand something hard. “I can’t wrap my head around this bug.”', from: 'words.json'},
  {c: 3, sub: 'Component names', q: 'What is a skeleton screen?', a: 'Grey shapes shown while the real content loads, so waiting feels shorter.', from: 'Your chat about loading'},
  {c: 2, sub: 'Databases', q: 'Write-ahead log: why write twice?', a: 'The change goes to a log first. After a crash the database replays the log, so nothing saved is lost.', from: 'Book notes, chapter 3'},
];
const RAW = [{icon: 'link', t: 'Talk about consistent hashing, watch again'}, {icon: 'pencil', t: 'affect or effect? I mix them up'}];
const SLIPS = [
  {c: 2, t: 'Idempotency', times: 4, tip: 'Too much on one card. Split it into two.'},
  {c: 0, t: 'affect, effect', times: 3, tip: 'Learn them in one sentence, not alone.'},
  {c: 2, t: 'B-tree index', times: 3, tip: 'A picture would help here.'},
];
