---
name: illustrated-motion-apps
description: Build playful, illustrated, gesture-driven mobile apps and screens to a professional standard - sticker-style characters and vector scenes drawn in code, interruptible spring animation, flicks, 3D card flips, staggered reveals, coins and rewards, idle life - and check them frame by frame. Covers a single screen or a complete app, from choosing the screens to a design system. Use this whenever someone wants an app, screen or component to feel animated, bouncy, tactile, alive, delightful or hand-illustrated; wants to recreate an app or interaction from a video, screen recording or tweet; wants a habit, health, money, fitness or learning app that people enjoy opening; wants mascots, badges, avatars, stickers or empty-state art made as vectors; or says an existing animation feels stiff, janky, laggy, cheap or "off", even if they never say "spring" or "illustration". For any framework (SwiftUI, Jetpack Compose, React Native, Flutter, web). Has an optional Flutter starter.
---

# Illustrated motion apps

This is a way of building screens where the drawing, the motion and the touch
feel like one thing, in whatever framework the app uses. It comes from five apps (a social leaderboard matched to
a video frame by frame, an illustrated day planner, and a calorie app, a habit tracker and a practice crypto wallet taken
through many rounds of criticism) and from 19 studied recordings of other people's work.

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
- **A whole app**: read `references/whole-app.md` first. **Ask before you guess**: three or four questions,
  in one go, about what only the owner knows (who it is for, how playful, mascot, recap, rewards, login). Then
  agree on its table of screens, and build one screen to the end before the next.
- **Improve** an existing screen: find the cause before touching numbers, with
  the table "When it feels wrong" in `references/motion.md`. Keep the project's
  own framework and structure; bring over only the pieces that are needed.

## Decide how to build it

This skill is about how things look, move and feel. **It does not choose your framework or your widgets; you do**,
from the project, the request and what the team knows. Decide these three and say why in one line each:

1. **Framework.** An existing project has already decided. For a new one: what the user named, else what their
   other projects use, else ask. SwiftUI, Jetpack Compose, React Native, Flutter and the web can all do this work.
2. **What is an ordinary component and what is drawn.** Per part, not per app:

   | Ordinary components (widgets, views, elements) tend to win for | Drawing on a canvas tends to win for |
   |---|---|
   | Lists, forms, typed text, long text, settings, navigation | Characters, scenes, charts of your own shape |
   | Anything the platform already does well: scrolling, selection, focus | Things that fly from one place to another, or overlap everything |
   | A team that has to maintain it, an app that exists already | Many moving pieces under one clock |

   Most apps are a mix. All of one kind is fine too when there is a reason; write the reason down.
3. **State and structure.** Whatever the project uses. If it has nothing, the simplest usual way of that framework.
   `references/architecture.md` has the principles that hold in all of them.

Then keep that choice. Do not bring in a second way of doing things because an example here does it differently.

If the choice is Flutter, there is a ready starter: read `references/flutter.md`. It is one way to build this,
with everything on one canvas, not the required one. If it is React Native, read `references/react-native.md`. Otherwise carry over the numbers, the art rules and the checks;
`references/architecture.md` says what to use for each, and has the spring as plain maths.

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
   art, large and small, before any motion. Motion never rescues weak art.
2. **State, then springs.** Change plain state at once on touch; let springs chase
   it. Animating the state itself is what makes taps get lost or doubled.
3. **Touch.** Follow the finger exactly, carry its speed into the release, let it
   catch anything that is moving.
4. **Choreography.** Offsets of 2 to 5 frames between parts, one overshoot, small
   reactions such as a shadow, a glance or a squash.
5. **Idle life.** Blinks and glances, sparse enough that the clock still sleeps.
6. **Demo script.** Add touches to a script as each feature lands, so
   there is always a repeatable run to look at.

The rules that matter most, each learned from a real bug:

- Everything that moves together runs from one clock that a test can step. A stray timer or an animation
  with a clock of its own cannot be stepped, so it breaks replay and tests.
- What can be touched, what is seen and what a screen reader reads must come from one place. Components give
  you that; on a canvas, register the touch area where the thing is painted, with a label.
- Paint order is depth order, for the picture and for touches. After adding any
  layer, check what now covers the tab bar, the input field and open sheets.
- Several quick taps are the normal case. Anything made per tap (a flying berry,
  a message) needs its own spring, not a shared one.
- Split early: state and motion apart from drawing, a page that only lists named parts, and one file
  per part. Whoever opens the page should read what is on it. See `references/architecture.md`.
- Never teach a gesture with a grey button. Show the gesture; bring the button when it works.
- What is hidden must not take touches. Something at opacity 0 still does.
- Name places by what they are for. The picture may be a metaphor, the label may not.

## Verify

Reading the code does not tell you how it looks. Do all of these:

1. The project's own linter clean and its tests passing, with tests for
   the new screen: four screen sizes, Reduce Motion, interrupting, random touches,
   VoiceOver, sleeping when idle.
2. Look at frames of every transition, 1 to 3 frames apart, not only the ends.
   `scripts/capture.sh` takes them from the iOS simulator for any framework; drawing
   them in a test is quicker where the framework allows it.
3. **Every page and state on one sheet**, side by side. The plain page, and the two that look the same, only show there. See "No plain page"
   in `references/whole-app.md`.
4. For a recreation, compare with `scripts/sheet.py` and measure with
   `scripts/align.py`. See `references/study-and-verify.md`.
5. Use the app by hand with real touches: flick hard past every edge, tap things
   mid-flight, open two things at once, go back halfway. In the leaderboard this
   found a blank map and overlapping objects that every scripted replay missed.
   The simpod skill can drive the simulator if it is available; a UI test works too.
6. Install the **normal** build at the end. A demo build left on the device looks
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
- One reusable sticker or mascot in a Flutter app: `wobbo-stickers`.
- A film of the finished app: `product-demo-film`.

Use them if they are installed; otherwise do the simple version and say what is missing.

## Reference files

- `references/whole-app.md`: what to ask the owner first, looking like a tool and not a game, no plain page, choosing screens, layers, gestures, naming, rewards, recaps (only for apps that earn one), settings and privacy, the page that makes a thing,
  money and trust, and care with weight and food.
- `references/use-cases.md`: kinds of screens, how each is built, numbers, usual mistakes.
- `references/design-system.md`: colour, type, space, components, states, iPhone and Android, conflicts
  between guidelines.
- `references/reference-index.md`: what was studied, what was taken from it and how sure it is.
- `references/motion.md`: spring recipes with measured values, gestures,
  choreography, 3D flips, idle life, and a table of causes when it feels wrong.
- `references/art.md`: the drawing format, building a character, scenes,
  stickers, colour, type.
- `references/architecture.md`: the principles in any framework, what to use in each, the spring as maths,
  performance, accessibility, platform manners, screen sizes.
- `references/flutter.md`: the optional Flutter starter, its files, its canvas engine and its commands.
- `references/react-native.md`: springs, styles, pages that open, trays, piles and the web build in React Native.
- `references/study-and-verify.md`: taking a video apart, measuring motion,
  comparing frames, filming the finished app, scripts and their traps.
