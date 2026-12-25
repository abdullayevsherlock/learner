# Not decided

Ideas of the owner from 2026-12-25. **Do not build them before the owner decides.** The backend's side of both is in
`../m-sync-api/.claude/memory/notes/later.md`.

**Feedback on a card.** The owner did not like something on a card, or wants it changed a little: they write a few
words on the card, and go through all the feedback with Claude later.

- Claude's suggestion: a new list `feedback` (`card_id`, `text`, done or not) next to `notes`. Claude reads it and
  proposes the changed card.
- It also needs Claude to change a card the owner already has. The contract leaves that for later.

**Should a dropped card really go away?** Now it does not: it stays with the state `dropped`, and the app does not show
it. So Claude can see it and does not make the same card twice.

- Claude's suggestion: keep it so. The other choice is to delete it for real.
