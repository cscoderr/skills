# The Flutter starter

Contents: when to use it, start, files, how it fits together, structure, performance, accessibility, checks.

Optional. Read this only when the app is built with Flutter **and** you decided to use the starter.

## When to use it

It draws everything on **one canvas** inside a single widget (`Stage`). That is a choice with a price:

| Good | The price |
|---|---|
| Things cross the whole screen and overlap everything | Not the way most Flutter code looks; new people need an explanation |
| One clock: any moment can be stopped, replayed and tested | No text fields, selection, scroll views, themes or widget inspector inside it |
| Same picture on every phone | Screen reader support is written by hand |

Other ways that are just as right, and often better in an existing app:

- **Ordinary widgets**, stateless or stateful, with the springs from `lib/core/motion.dart` or `SpringSimulation`,
  and a `CustomPaint` for the character, a scene or a chart.
- **A mix**: normal pages, and a `Stage` only for the one illustrated screen or card.

Nom and Nod, the example apps, use one canvas for all of it. Do not copy that without a reason of your own.

## Start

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

For an existing app, copy `assets/starter/lib/core/` and `lib/shared/` in and put a `Stage` where the
illustrated part goes, or take only `motion.dart` and `art.dart`.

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


## Structure with parts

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
keeps the clock awake until it returns false.

## Performance

- The clock stops when all springs have settled; the starter tests it.
- `Pen.group` (saveLayer), blur and large mask filters cost the most. Use `fade` for simple shapes.
- The art engine keeps its paths; do the same in hand-written scenes with `static final`.
- Cache complicated art that only moves as a `ui.Picture`.
- Judge speed with `flutter run --profile` on a real phone.

## Accessibility

- `Pen.hit` takes a label, a value, and enlarges small targets. What a finger holds or slides needs `assist`, which
  is what a screen reader's double tap does; a dial needs `adjust`. A button that waits has `enabled: false` and says
  what for.
- Springs lose their bounce by themselves with Reduce Motion; drop hops, sways and long flights yourself.
- `Pen.text` does not grow with the user's text size. `Pen.para` wraps and grows; lay out from the height it
  returns, and use `scene.type` for the rest. Use widgets where people read at length or type.
- Android: say in `canBack` when there is something to close, and Back comes to `back()`; otherwise it leaves the app.
- An open `Sheet` clears the touch areas beneath it. Do the same for your own overlays: `p.hits.clear()` before
  they are painted.
- The canvas fits the width and shrinks if less than 700 pt of height remain, so it is centred on tablets.

## Checks

- `flutter analyze`, `flutter test`.
- `OUT=/tmp/x flutter test tool/art_sheet_test.dart` draws the art, large and small. With `FRAMES=` it draws moments
  of a transition, without a simulator.
- Add touches to `lib/script.dart` as features land. No `Timer`, `Future.delayed` or `AnimationController` inside a
  `Stage`: they cannot be stepped.
