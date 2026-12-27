# Architecture

Contents: principles, structure, what to use in each framework, names used in these notes, the spring as maths, performance,
accessibility and platform manners, screens.

These are principles, not a layout to copy. Use the framework, state handling and folder names the project has.

## Principles

1. **State changes at once, the picture follows.** A tap changes plain state; springs chase it. Never wait for an
   animation to finish before the state is true.
2. **One clock** for what moves together, that a test can step. It sleeps when nothing moves.
3. **Interruptible.** A new target keeps the present position and speed. If the framework's own animation starts
   again from zero, use another one.
4. **One owner for what crosses parts.** Food that flies from a list to a character belongs to neither. Put it in
   a layer above both (an overlay, a shared canvas), and ask both where they are.
5. **Sums apart from drawing.** Goals, plans and recaps are plain functions with tests of their own.
6. **Hang things** from the top, the bottom or a share of the height, never from one phone's size.

## Structure

Someone who opens a page should read *what is on it*, not how it is drawn. One possible shape, by feature:

```
core or shared     motion, colours, controls used by more than one feature
data               what is saved, and sums (no drawing)
features/<name>    state and actions  |  the page: a list of named parts  |  one file per part
```

- Name parts after what is seen (`WaterGlass`, `DistanceFlag`), with one line of comment.
- State and springs live in one place per feature, not in the parts.
- A part moves to `shared` when a second feature needs it, not before. `core` never imports a feature.
- About 150 lines a part and 400 for the state of a feature are signs to split, not limits.
- Drawn parts and ordinary components follow the same rule, so a page reads the same whichever they are.
- If a part looks like a component of the framework and is not, say so in the readme.
- Keep content in a data file, apart from drawing. Real apps need loading, empty and error states: draw those too.

Moving drawing code between files: see "Changing code, not looks" in `study-and-verify.md`.

## What to use

| | SwiftUI | Jetpack Compose | React Native | Flutter | Web |
|---|---|---|---|---|---|
| Springs | `.spring(response:dampingFraction:)`, same numbers | `spring(dampingRatio, stiffness)` with `Animatable` | Reanimated `withSpring` | `SpringSimulation`, or the starter's `Spring` | Motion, or the maths below |
| Ordinary parts | Views | Composables | Components | Widgets | Elements |
| Drawing | `Canvas`, `Path` | `Canvas`, `Path` | Skia, or SVG | `CustomPainter`, or the starter's `Stage` | SVG for a few pieces, else canvas |
| Finger speed | `DragGesture` `velocity` | `VelocityTracker` | Gesture Handler `velocityX` | `DragEndDetails.velocity` | pointer events, last 50 ms |
| Exact frames | own clock in `TimelineView` | test `mainClock` | shared value for time | `tester.pump(duration)` | own clock, not CSS transitions |
| Reduce Motion | `accessibilityReduceMotion` | animator duration scale is 0 | `useReducedMotion` | `MediaQuery.disableAnimations` | `prefers-reduced-motion` |

Names change between versions: look up the ones you use.

## Names used in these notes

The other files use short names from the Flutter starter. They stand for a behaviour; build it with what your
framework has, under any name you like.

| Name | Means |
|---|---|
| `Spring(clock, start, response, damping)` | A value that chases a target and can be interrupted |
| `clock.after(s, f)`, `clock.run(f)` | Do something after animation time; do something each frame until it says stop |
| `clock.hold(s, pace)` | Stop or slow all motion for a moment |
| `Digits` | A number whose digits roll one by one |
| `Island` | A message that comes from the top edge |
| `Peeper` | A small character that looks over an edge |
| `Pen.text`, `Pen.para`, `Pen.hit` | One line of text, text that wraps and grows, a touch area with a label |
| `scene.type` | The user's text size, 1 when normal |

## The spring as maths

All numbers in this skill are *response* (about the seconds it takes) and *damping* (1 never overshoots). For APIs
that want something else, with mass 1:

`stiffness = (2*pi / response)^2`, `damping coefficient = 4*pi * damping / response`.
For .4 and .85 that is 247 and 26.7. Compose wants the stiffness and the damping itself (.85).

If nothing fits, this is exact for any step size, `x` position, `v` speed, `dt` seconds, for damping under 1:

```
w  = 2*pi / response          wd = w * sqrt(1 - damping^2)
d  = x - target               b  = (v + damping*w*d) / wd
e  = exp(-damping*w*dt)       c  = cos(wd*dt)    s = sin(wd*dt)
off = e * (d*c + b*s)
v   = -damping*w*off + e*wd*(b*c - d*s)
x   = target + off
```

For damping 1: `b = v + w*d`, `e = exp(-w*dt)`, `off = (d + b*dt)*e`, `v = b*e - w*off`, `x = target + off`.

## Performance

- **Sleep.** Nothing redraws when nothing moves. Test it. A screen that always redraws is hot and drains the battery.
- **Keep the clock above all pages.** Many frameworks pause what a new page covers. A clock that lives in the first
  page stops there, and everything on the second stands still.
- **Avoid layers.** Group opacity, blur and large masks cost the most. Draw blurred things once into a picture.
- **Do not build paths each frame** if they do not change.
- **Skip what cannot be seen**: off screen, or under .4% opacity.
- **Redraw only what moves.** With components, keep the moving value out of the part that builds the page.
- **Cache complicated art** that only moves, at the largest size shown, not scaled up from a small one.
- Judge speed on a real phone in a release or profile build. The simulator and debug builds say nothing about it.
  The budget is 8 ms a frame at 120 Hz.

## Accessibility and platform manners

- Labels on everything touchable, values for what changes, 44 pt targets. Ordinary components bring much of this;
  on a canvas you add all of it. When something covers the screen, what is beneath it must not be read or touched.
- Reduce Motion: no bounce, hops, sways, parallax or long flights. Keep fades: the user still needs to see what changed.
- Text grows with the user's text size. Lay out from the height it has, not from a guess. See "Text size" in
  `design-system.md`.
- What a finger holds, slides or turns needs another way for a screen reader and a keyboard.
- What is hidden must not take touches. Opacity 0 is still there for the finger: move it away or turn its touches off.
- Edge swipe goes back; sheets drag down; nothing essential sits only behind a gesture. Respect safe areas.
  Consider dark mode, or say it is not covered.
- Android: Back closes what is on top, and leaves the app only when nothing is open. Use its own system font.

## Screens

Test the smallest phone, a current one, the largest and a tablet. Scaling a phone layout up on a tablet is correct
but plain; an app meant for tablets deserves its own layout.
