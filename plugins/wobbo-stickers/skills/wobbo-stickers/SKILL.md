---
name: wobbo-stickers
description: Add animated stickers, mascots and characters to a Flutter app with the wobbo package, and draw new ones as .sticker text files that blink, wave, change mood, answer taps and follow a number such as a charge, a rating or a score. Use whenever someone works with wobbo or a .sticker file, or wants a mascot, an animated character, a friendly empty, error or success state, an animated avatar, badge or battery in a Flutter app, even if they do not name the package. Not for photos, Lottie or Rive files, and only for Flutter.
---

# Wobbo stickers

Wobbo draws characters from small text files. There are 231 to pick from, and a
new one is 15 to 40 lines that you can write, look at and correct.

## Choose the job

- **Show a sticker that exists.** Look for it first: the names are in
  `STICKERS.md` of the package, https://github.com/cscoderr/wobbo/blob/main/STICKERS.md.
  Do not draw what is already there.
- **Draw a new one.** Follow "Draw" below. Read `references/format.md` first: it
  is the whole format.
- **Change one.** Edit the app's own file. For a ready-made one, `wobbo copy panda
  my_panda` puts its text in the app under a new name; edit that.

## Put it in the app

```sh
flutter pub add wobbo
```

```dart
await Stickers.load(['assets/pip.sticker']);   // in main, before runApp; own files only when there are any

Sticker('pip', size: 120, mood: Mood.happy, onTap: greet)
Sticker('battery', inputs: {'charge': 40})     // needs wobbo 0.2.0
```

- List your own `.sticker` files under `flutter: assets:` in `pubspec.yaml`.
- `StickerController` has `go(Mood.sad)`, `play(Act.spin)`, `fire('dinner')` and
  `set('charge', 40)`. Keep it in the State, not in `build`.
- Wrap the app in `LookAtPointer` and every sticker watches the finger.
- Give a sticker that says something a `semanticLabel`. Without one, and without
  a tap, screen readers skip it.
- For a tour, a dialog, an empty page, a password field or a recap, use the
  package's own part (`showTour`, `showStickerDialog`, `StickerEmpty`,
  `PeekingPassword`, `showRecap`) before building one. `showRecap` only gives the
  pages: which facts they tell comes from this app and from what this user did, so
  build the list each time and leave out what has nothing to say.

## Draw

1. **Decide in one line** who it is, its one distinguishing feature, and what it
   does in the app. A feature that shows at 48 px beats three that do not.
2. **Block in** the big shapes on the 300 x 300 canvas, back to front: far limbs,
   body, belly, near limbs, face. Leave about 20 units free at each side.
3. **Face.** Two eyes about 60 to 75 apart, `rx` 20 to 26, `ry` a little larger,
   pupil about two thirds of `rx`, tilts of 4 and -4. Cheeks just outside and
   below. Draw `?calm`, `?happy` and `?sad` mouths; the other moods come from those.
4. **Shade with two or three tones** of one colour, not outlines: a lighter
   belly, a darker underside in a `clip`. Never draw the white border.
5. **Look at it** (below), and correct what you see.
6. **Then movement.** One moving part is usually enough. Put its `part` point
   at the joint. Rest between waves: `move hello 2.8 arm turn 0 24 -6 24 0 0 0`.
   Give a tap an answer: `on tap laugh` with `state laugh then calm 1.6`.
7. **Numbers**, when the app has one: `input`, `tie`, `when`. Order `when` lines
   from the most urgent, because the first true one wins. For something that
   fills up, tie `tall`, with the part's point at the bottom.

Make original characters. Do not copy a brand's mascot or a character from a film
or game; draw your own in the same mood instead.

## Look at it

Reading coordinates does not tell you how it looks. Use the `wobbo` command:

```sh
dart pub global activate wobbo_cli                       # once
dart pub global run wobbo_cli:wobbo new pip              # a working sticker to start from, listed in pubspec.yaml
dart pub global run wobbo_cli:wobbo check                # mistakes, by file and line
dart pub global run wobbo_cli:wobbo sheet assets/pip.sticker -o /tmp/pip.png
```

`sheet` draws it at several sizes on white and on dark, in every mood, at five
moments of its moves, and at five values of every input. It prints what each row
shows. It needs no Flutter and takes about a second. `wobbo help` lists the rest,
such as `list`, `copy` and `export`.

Open the picture and check:

- Is it clear who it is at the smallest size, and on the dark ground?
- Do the mouths differ, and sit under the eyes and not on them?
- Does a limb stay joined to the body at both ends of its movement?
- Does anything stick out of the canvas and get cut off by its neighbours?
- At both ends of each input, is it right, and is the state the one you meant?

Correct and look again, usually two or three times. Show the person the last
picture, and say which file it is in and how to use it.

## Finish

Run `flutter analyze` and the app's tests. Stickers never stop blinking, so
`pumpAndSettle` waits for ever: use `pump(const Duration(seconds: 1))`. In tests,
await `Stickers.load()` in `setUpAll`.

The person can watch it move, and change with every save, with
`wobbo preview assets/pip.sticker`. That command runs until it is stopped.
People who would rather draw by hand can open the file in Wobbo Studio,
https://wobbostudio.serverpod.space/studio/.
