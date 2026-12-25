# The idea

Decided by the owner, 2026-12-14 and 15. What is built so far is in `app/README.md`.

- **The owner is the first user and the first priority.** Anyone should be able to use it, but that is not a goal yet.
- **What goes in:** new things they learn, English words from the books they read, and the ideas of a book, not only
  its words.
- **No typing cards in one by one.** This is the main reason the app exists. Claude makes them: from a chat ("put
  this in as a flashcard"), from JSON, or from files such as a word list or notes on a book. The sync brings them to
  the Inbox (since 2026-12-25). **Not by copying JSON**: the owner refused to paste.
- **A card can be anything that shows the idea best**, HTML and animations too, not only text and pictures. Today the
  only moving pictures are the two built into the app (`Demo` in `models.dart`). The contract leaves files for later.

## Why not an existing app

**Anki was tried and refused**: its look and feel are not good enough. The goal is something powerful and truly
modern. Do not suggest going back to Anki or another app.

Worth borrowing from (checked 2026-12-14):

- **Anki**: card templates in HTML, CSS and JavaScript.
- **[Mochi](https://mochi.cards/docs/api/)**: cards in Markdown, and a REST API to add them.
- **[anki-mcp-server](https://github.com/ankimcp/anki-mcp-server)** and others like it: Claude adds many cards at once.
