# Architecture

Contents: how it fits together, structure, performance, accessibility and
platform manners, screens, other frameworks.

## How it fits together

`Stage` receives touches and paints one `Scene` through a `Pen`. The scene owns
plain state and springs. The clock moves the springs and asks for a repaint. While
painting, the scene registers touchable areas with `Pen.hit`; the same list
decides what a touch means and what VoiceOver reads.

Everything is measured in points on a canvas 402 wide, whatever the screen.
`height` and `safe` vary, so hang things from the top, the bottom or a proportion
of the height, never from a fixed 874.

`Grab.end` is called for every press on a grabbable area, also without a drag, so
it is the one place to settle things. `replaying` is true during a demo: silence
haptics, sound and network there.

## Structure

Give each feature a class with its own springs, its actions and `paint(Pen)`, in
its own file. The scene keeps the current screen and calls them in depth order.
Aim for files under about 400 lines. Keep content in a data file, apart from
drawing. Real apps need loading, empty and error states: draw those too.

## Performance

- **Sleep.** The clock stops when all springs have settled. Test it, as the starter
  does. A screen that always redraws is hot and drains the battery.
- **Avoid layers.** `Pen.group` (saveLayer), blur and large mask filters cost the
  most. Use `fade` for simple shapes, and draw blurred things once into a picture.
- **Do not build paths each frame** if they do not change. The art engine keeps
  them; do the same in hand-written scenes with `static final`.
- **Skip what cannot be seen**: off screen, or under .4% opacity.
- **Cache complicated art** that only moves, as a `ui.Picture`, or as an image at
  the largest size shown, not scaled up from a small one.
- Judge speed on a real phone with `flutter run --profile`. The simulator and
  debug builds say nothing about it. The budget is 8 ms a frame at 120 Hz.

## Accessibility and platform manners

- Labels on everything touchable, values for what changes, 44 pt targets (the pen
  enlarges small ones). When something covers the screen, stop registering what is
  beneath it, or VoiceOver will read it.
- Reduce Motion: springs lose their bounce by themselves; also drop hops, sways,
  parallax and long flights. Keep fades: the user still needs to see what changed.
- Text on a canvas does not grow with Dynamic Type. Either read
  `MediaQuery.textScalerOf` and lay out for it, or use widgets where people read
  at length. Tell the user if it is not handled.
- Edge swipe goes back; sheets drag down; nothing essential sits only behind a
  gesture. Respect safe areas. Consider dark mode, or say it is not covered.
- Android: back button through `PopScope`, and its own system font.

## Screens

The canvas fits the width and shrinks if less than 700 pt of height remain, so it
is centred on tablets. That is correct but plain; an app meant for iPad deserves
its own layout. Test SE, a current iPhone, Pro Max and iPad.

## Other frameworks

The numbers, art rules and checks carry over. What to use:

| | SwiftUI | React Native | Web |
|---|---|---|---|
| Springs | `.spring(response:dampingFraction:)`, same numbers | Reanimated `withSpring` with stiffness, damping | Motion, or the closed-form spring |
| Drawing | `Canvas`, `Path` | Skia | Canvas, or SVG for a few pieces |
| Finger speed | `DragGesture` `velocity` | Gesture Handler `velocityX` | pointer events, last 50 ms |
| Exact frames | own clock in `TimelineView` | shared value for time | own clock, not CSS transitions |
| Reduce Motion | `accessibilityReduceMotion` | `useReducedMotion` | `prefers-reduced-motion` |

With mass 1: `stiffness = (2*pi / response)^2`, `damping = 4*pi * d / response`.
For .4 and .85 that is 247 and 26.7.
