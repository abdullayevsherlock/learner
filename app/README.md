# Learner, the app

Flutter, for Android (8.0 and newer). The look comes from [../look-lab](../look-lab/README.md).

## Where it is

| Step | What | State |
|---|---|---|
| 1 | The final look with sample cards: Today, a review with flipping and swiping, Library | **done**, 2026-12-22; gestures, sound and SWE from the owner's feedback, 2026-12-23 |
| 2 | Real cards: saved on the phone, FSRS decides when they come back, the "+" button, Inbox | **done**, 2026-12-24 |
| 3 | Sync with the monoblock | next |
| 4 | "Add this to Learner": Claude makes the card | |
| 5 | Progress, and backups to Telegram | |

Everything is saved the way the contract with the backend says (`lrn-contract.md`, see [../CLAUDE.md](../CLAUDE.md)):
the ids, the times, and what is not sent yet (`unsent`). Step 3 only adds the sending.

## How cards come and go

- **New cards wait in the Inbox**, the 20 that came with the app too. Up = keep, down = drop, sideways = look
  at the others first. A tap on a category shows only its cards. What is not decided stays there.
- **"+"** saves a rough note. Until the sync works, it is also how Claude's cards get in: the owner copies
  this and pastes it there. `sub` is a subcategory's name; the fields of `body` are in the contract.

  ```json
  {"cards": [{"kind": "word", "sub": "New words", "body": {"title": "candid", "answer": "Honest.", "uzbek": "ochiq"}}]}
  ```

- **FSRS** gets whole days, and a day starts at 4 in the morning. At most 10 new cards a day come into
  Today (`Deck.newPerDay`). A forgotten card stays in Today until it is remembered.
- A day has its check mark when at least one card was answered.
- Not there yet: changing or removing a card that was kept, and adding or renaming categories.

## A new version

Every APK the owner gets is a new version, so they can see what they have (Progress, then Settings):

1. Raise `version` in `pubspec.yaml`: `0.3.0+3` becomes `0.4.0+4`. The number after `+` always goes up by one.
2. Put it on top of `assets/versions.json`: one line for the owner, then every change they can notice, in plain
   words. A test fails if the two files do not agree.
3. Build, send it on Telegram, and push. The app compares itself with that file **on GitHub**, so before the push
   it can't know about the new version.

## How it feels in the hand (the owner, 2026-12-23, after using step 1)

They hold the phone in the right hand and use the thumb. What is used most sits low and to the right.

- **Flipping:** tap the card, as many times as you like.
- **Answering:** swipe **up** = got it, **down** = forgot. A short flick is enough. Swiping right was hard for them.
- **Left and right only look:** right goes to older cards, left comes back. Nothing is answered there.
- **An English word:** its sound key is big, low on the right, at the same place on both sides. On the
  back: **the Uzbek translation first and biggest**, then the meaning, then the example. The meaning
  and the example have a sound key too.
- **A set of cards** can be skimmed: open any card and go left and right. Nothing is counted.

## Later

Saying an answer out loud, search and a Mnemonics category come after step 5. In the lab they are only
pictures, so the app has no buttons for them yet.

## Run it

```bash
flutter test                                                  # every card on two screen sizes, day and night
flutter build apk --release --target-platform android-arm64   # build/app/outputs/flutter-apk/app-release.apk
tool/test-phone.sh                                            # a test phone without a window
adb -s emulator-5580 install -r build/app/outputs/flutter-apk/app-release.apk
adb -s emulator-5580 exec-out screencap -p > screen.png
tool/test-phone.sh stop
```

`adb` is in `~/Library/Android/sdk/platform-tools/`.

## The code

| | |
|---|---|
| `lib/look.dart` | every colour, letter size, corner and movement. Change the look here |
| `lib/data/` | what a card is (`models.dart`), everything the screens show (`deck.dart`), the database (`store.dart`), when a card comes back (`schedule.dart`), pasted cards (`paste.dart`), what the app starts with (`starter.dart`), the versions (`versions.dart`) |
| `lib/screens/` | one file per screen |
| `lib/widgets/` | the shared pieces, the card that flips and swipes, the two sides of each kind of card |

- Gradle is 9.4.1, newer than Flutter's default, because this Mac's Android Studio has Java 25.
- **The app has its own signing key**, in `~/.android/learner/` on the Mac, never in this repo. Without that
  key an update can't be installed over the app: it has to be removed first, and its cards with it.
- **The tables have a version** (`store.dart`). Changing them needs an `onUpgrade`, or the cards are lost.
- The fonts are cut down to Latin, Cyrillic and pronunciation signs. Both are under the SIL Open Font
  License, next to the files.
