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

Someone who opens a page should read *what is on it*, not how it is drawn. Give each feature
three folders:

```
lib/
  core/                          engine: motion, pen, stage, art, kit, part
  shared/widgets/                used by more than one feature: main_button, dial, tab_bar ...
  app/                           the scene that holds the features, and the theme
  data/                          what is saved, and sums such as a plan (no drawing, tested alone)
  features/move/
    models/move_controller.dart  springs, state, actions, where things are (no drawing)
    view/move_page.dart          the list of parts, and nothing else
    widgets/                     spinning_planet.dart, flag.dart, week_bars.dart ...
```

If the project has its own folder names, use those. A part moves to `shared/widgets/` when a second
feature needs it, not before. `core/` never imports a feature.

```dart
/// Walk around a planet. Every kilometre earns coins.
class MovePage extends StandingPage {
  const MovePage(this.move);
  final MoveController move;

  @override
  List<Part> build() => [Sky(move), SpinningPlanet(move), PathCoins(move), DistanceFlag(move)];

  @override
  List<Part> buildFront() => [PathGrass(move), WalkedButton(move), CoinPurse(move)];
}
```

- `lib/core/part.dart` has `Part` (one named drawing), `PartStack` (a part made of parts) and
  `StandingPage` (`build` goes behind the character, `buildFront` in front). The list is back to
  front, like the children of a `Stack`.
- A part is made fresh each frame, so it holds **no state**: springs live in the controller.
- Name parts after what is seen (`WaterGlass`, `RedCurtain`), one line of comment on each. Two or three
  small ones that belong together may share a file. Aim for under 150 lines a part, 400 a controller.
- They look like widgets but are not. **Say so in the readme.** They share one canvas because food,
  coins and the character cross from one part to the next. Where nothing crosses, real widgets are better.
- A small base class per feature (`abstract class MovePart extends Part`) gives its parts the
  controller, `app` and `clock` without repeating them.
- Do not name a controller field on the scene `move`, `down` or `up`: those are the scene's touch methods.

The scene keeps the current screen, asks the pages to paint in depth order, and owns what they share
(character, data, messages). Buttons, dials, sheets and the like are in `shared/widgets/controls.dart`; one object
per control, made in the controller. In a larger app give each control its own file.

What is not a spring (a hold filling up, loose objects) runs through `clock.run`, which
keeps the clock awake until it returns false. Keep content in a data file, apart from
drawing. Real apps need loading, empty and error states: draw those too.

Moving drawing code between files: see "Changing code, not looks" in `study-and-verify.md`.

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
- `Pen.text` does not grow with the user's text size. `Pen.para` wraps and grows; lay out
  from the height it returns, and use `scene.type` for the rest. See "Text size" in
  `design-system.md`. Use widgets where people read at length.
- What a finger holds or slides needs `assist` in `Pen.hit`, which is what a screen
  reader's double tap does; a dial needs `adjust`. A button that waits for something has
  `enabled: false` and says what for.
- Edge swipe goes back; sheets drag down; nothing essential sits only behind a
  gesture. Respect safe areas. Consider dark mode, or say it is not covered.
- Android: say in `canBack` when there is something to close, and Back comes to `back()`;
  otherwise it leaves the app. Use its own system font.
- An open `Sheet` clears the touch areas beneath it. Do the same for your own overlays:
  `p.hits.clear()` before they are painted.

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
