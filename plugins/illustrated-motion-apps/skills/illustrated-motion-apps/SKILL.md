---
name: illustrated-motion-apps
description: Build playful, illustrated, gesture-driven mobile apps and screens to a professional standard - sticker-style characters and vector scenes drawn in code, interruptible spring animation, flicks, 3D card flips, staggered reveals, coins and rewards, idle life - and check them frame by frame. Covers a single screen or a complete app, from choosing the screens to a design system. Use this whenever someone wants an app, screen or component to feel animated, bouncy, tactile, alive, delightful or hand-illustrated; wants to recreate an app or interaction from a video, screen recording or tweet; wants a habit, health, money, fitness or learning app that people enjoy opening; wants mascots, badges, avatars, stickers or empty-state art made as vectors; or says an existing animation feels stiff, janky, laggy, cheap or "off", even if they never say "spring" or "illustration". Flutter-first with a ready starter; the method and numbers also apply to SwiftUI, React Native and web.
---

# Illustrated motion apps

This is a way of building screens where the drawing, the motion and the touch
feel like one thing. It comes from three Flutter apps (a social leaderboard matched to
a video frame by frame, an illustrated day planner, and a calorie app taken through many
rounds of criticism) and from 19 studied recordings of other people's work.

The mascot is optional. The method is for any screen where objects are touched; without a
character leave out the idle life and keep the rest.

What makes such work look professional is rarely a clever effect. It is that
nothing ever jumps, everything can be interrupted, the art shares one hand, and
someone checked the frames instead of trusting that the code was right.

## Choose the job

- **Recreate** something from a video or recording: read
  `references/study-and-verify.md` first. The video decides; do not design.
- **Design** something new: read `references/art.md` and `references/motion.md`,
  then write down the four decisions under "Before drawing" below. Pick the kind of screen from
  `references/use-cases.md`; take sizes and parts from `references/design-system.md` unless the
  project has its own.
- **A whole app**: read `references/whole-app.md` first, agree on its table of screens with the
  user, then build one screen to the end before the next.
- **Improve** an existing screen: find the cause before touching numbers, with
  the table "When it feels wrong" in `references/motion.md`. Keep the project's
  own framework and structure; bring over only the pieces that are needed.

## Start

For a new Flutter app:

```
scripts/new_app.sh /path/to/my_app com.their.org
```

That gives a working app with a small sample scene (three critters to flick,
pet and feed) and 30 passing tests. Run it, look at it, then replace the sample.

| File | What it is |
|---|---|
| `lib/core/motion.dart` | One clock, springs, flick landing, rubber band |
| `lib/core/pen.dart` | Drawing, text and touchable areas in design points |
| `lib/core/stage.dart` | Touch handling, VoiceOver, scaling to any screen |
| `lib/core/art.dart` | Vector drawings from small text files |
| `lib/core/kit.dart` | Colours by job, gaps, corners, and a check that they can be read |
| `lib/shared/widgets/controls.dart` | Button, dial, rolling digits, hold, slide, sheet, bubble, steps, tabs |
| `lib/core/part.dart` | Pages as a list of named parts |
| `lib/shared/widgets/island.dart` | Message that drops out of the camera island |
| `lib/shared/widgets/peeper.dart` | A small character that looks over an edge |
| `lib/core/demo.dart` | Scripted touches: live playback and exact frames |
| `lib/app.dart`, `lib/script.dart`, `assets/art/` | The sample: replace these |
| `test/`, `tool/art_sheet_test.dart` | Checks to keep and adapt |

For an existing Flutter app, copy `assets/starter/lib/core/` and `lib/shared/` in and put a
`Stage` where the illustrated part goes. Normal widgets remain the right choice
for forms, long text, text input and settings; a canvas gives those up. For
other frameworks see `references/architecture.md`.

## Before drawing (new designs)

Decide these and tell the user in a few lines. They stop the result from
looking like a collection of effects.

1. **The hand**: outline or none, how round, how many shades per shape, how eyes
   work, palette. One set of rules for every drawing.
2. **The job first**: what someone must understand in two seconds. For an app people use to get something
   done, the number and the action lead and the character supports; otherwise it reads as a game. See
   "A tool, not a game" in `references/whole-app.md`.
3. **The physical idea**: what the interface is made of (stickers on paper,
   tiles, a dial). Motion follows from it: stickers pop and peel, paper folds.
4. **The one moment**: the single interaction people will show a friend. Spend
   the effort there and keep everything around it quiet.

Make original characters. A reference sets a level of craft, not a cast to copy;
if the user asks for a recreation of someone's work, do it, and say plainly in
the report that the characters and design belong to its maker and need credit or
permission before release. Use the user's own photos and text for people.

## Build

Work in this order; each step is checkable before the next.

1. **Still picture.** Layout, type and art at rest. Look at rendered PNGs of the
   art, large and small, before any motion: `OUT=/tmp/x flutter test
   tool/art_sheet_test.dart`. Motion never rescues weak art.
2. **State, then springs.** Change plain state at once on touch; let springs chase
   it. Animating the state itself is what makes taps get lost or doubled.
3. **Touch.** Follow the finger exactly, carry its speed into the release, let it
   catch anything that is moving.
4. **Choreography.** Offsets of 2 to 5 frames between parts, one overshoot, small
   reactions such as a shadow, a glance or a squash.
5. **Idle life.** Blinks and glances, sparse enough that the clock still sleeps.
6. **Demo script.** Add touches to `lib/script.dart` as each feature lands, so
   there is always a repeatable run to look at.

The rules that matter most, each learned from a real bug:

- Everything runs from the one clock. A stray `Timer`, `Future.delayed` or
  `AnimationController` cannot be stepped, so it breaks replay and tests.
- Register a touch area where the thing is painted, with a label. Then what can be
  touched, what is seen and what VoiceOver reads cannot drift apart.
- Paint order is depth order, for the picture and for touches. After adding any
  layer, check what now covers the tab bar, the input field and open sheets.
- Several quick taps are the normal case. Anything made per tap (a flying berry,
  a message) needs its own spring, not a shared one.
- Split early: a controller with the springs, a page that only lists named parts, and one file
  per part. Whoever opens the page should read what is on it. See `references/architecture.md`.
- Never teach a gesture with a grey button. Show the gesture; bring the button when it works.
- Name places by what they are for. The picture may be a metaphor, the label may not.

## Verify

Reading the code does not tell you how it looks. Do all of these:

1. `flutter analyze` clean and `flutter test` passing, with the tests adapted to
   the new scene: four screen sizes, Reduce Motion, interrupting, random touches,
   VoiceOver, sleeping when idle.
2. Look at frames of every transition, 1 to 3 frames apart, not only the ends.
   `scripts/capture.sh` takes them from the simulator; the art sheet tool with
   `FRAMES=` is quicker and needs no simulator.
3. For a recreation, compare with `scripts/sheet.py` and measure with
   `scripts/align.py`. See `references/study-and-verify.md`.
4. Use the app by hand with real touches: flick hard past every edge, tap things
   mid-flight, open two things at once, go back halfway. In the leaderboard this
   found a blank map and overlapping objects that every scripted replay missed.
   The simpod skill can drive the simulator if it is available; a UI test works too.
5. Install the **normal** build at the end. A demo build left on the device looks
   like a broken app to whoever opens it.

If something could not be checked, say which thing and why.

## Report

Keep it short, and separate what is known from what is assumed:

- **Verified**: what was checked and how, with the numbers.
- **Differs**: every known difference from the reference or the request.
- **Invented**: anything made up because the source did not show it.

## Other skills

- First run, questions, permissions, paywall: `mascot-onboarding`.
- Objects that turn in 3D: `rendered-3d-objects`.
- One reusable sticker or mascot for a widget app: `wobbo-stickers`.

Use them if they are installed; otherwise do the simple version and say what is missing.

## Reference files

- `references/whole-app.md`: looking like a tool and not a game, choosing screens, layers, gestures, naming, rewards, recaps, settings, and
  care with weight and food.
- `references/use-cases.md`: kinds of screens, how each is built, numbers, usual mistakes.
- `references/design-system.md`: colour, type, space, components, states, iPhone and Android, conflicts
  between guidelines.
- `references/reference-index.md`: what was studied, what was taken from it and how sure it is.
- `references/motion.md`: spring recipes with measured values, gestures,
  choreography, 3D flips, idle life, and a table of causes when it feels wrong.
- `references/art.md`: the drawing format, building a character, scenes,
  stickers, colour, type.
- `references/architecture.md`: how the pieces fit, performance, accessibility,
  platform manners, screen sizes, other frameworks.
- `references/study-and-verify.md`: taking a video apart, measuring motion,
  comparing frames, scripts and their traps.
