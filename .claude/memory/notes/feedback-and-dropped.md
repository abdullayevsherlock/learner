# Feedback on a card, and dropped cards

Decided by the owner, 2026-12-25.

**Feedback on a card: yes**, step 6 in `app/README.md`. The owner did not like something on a card, or wants it changed
a little: they write a few words on the card, and go through all the feedback with Claude later.

- A new list `feedback` (`card_id`, `text`, done or not) next to `notes`. Claude reads it and proposes the changed card.
- It also needs Claude to change a card the owner already has. The contract has neither yet: add both there first.

**A dropped card stays**, with the state `dropped`, and the app does not show it. So Claude can see it and does not make
the same card twice.
