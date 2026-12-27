# React Native

Contents: when to read it, springs, styles, pages that open, trays and messages, touch, drawn and rendered art,
piles, haptics, filming and testing on the web, traps, checks.

Optional. Read this only when the app is built with React Native. It comes from one app, the wallet Satchi (Expo with
Reanimated, Gesture Handler and SVG). Names and options change between versions: look up the ones the project has.

## Springs

One function turns this skill's *response* and *damping* into what Reanimated wants. Name the recipes once.

```ts
export const sp = (response: number, damping = 1): WithSpringConfig => {
  'worklet';
  return {
    mass: 1,
    stiffness: Math.pow((2 * Math.PI) / response, 2),
    damping: (4 * Math.PI * damping) / response,
    reduceMotion: ReduceMotion.System,
  };
};
export const S = { press: sp(0.22), tab: sp(0.3, 0.86), open: sp(0.4, 0.9), close: sp(0.32), pop: sp(0.41, 0.5) };
```

- Passing the finger's speed on: `withSpring(to, { ...S.open, velocity: e.velocityY })`, in the unit of the value. A value that
  counts turns or pages needs the speed divided by the width of one.
- Setting `.value` to a new spring keeps position and speed. Do not reset it first.
- Entering animations: `FadeInDown.delay(30 + i * 45).springify()`, for the first 7 parts only. The rest are simply there.
- What runs in a frame callback or a gesture is a worklet, and so is every function it calls.
- Lint rules made for plain React may complain about assigning `.value`. Turn that one rule off, not the linter.

## Styles

- A page has no styles inside its markup. They are constants under it (`const styles = StyleSheet.create({...})`), and what
  several pages use is in one shared file.
- Colours of a theme: make both sheets once and pick one, `themed(k).box`, not new objects on each render.
- Only what is known at run time stays at the element: a measured size, an animated value.

## Pages that open

The native stack gives the system's push, which is right for many apps. If pages should grow out of what was touched, use
the **JavaScript stack**: it lets you write the opening, and swiping back runs the same thing backwards under the finger.

1. Each pressable measures itself on press and remembers its place.
2. The page starts at that place, at 20 to 44% of its size, with round corners, and travels in a curve: x leads, y follows.
3. The page behind steps back to 90%, gets round corners and darkens to about 40%.
4. Opened without a touch (a link, a notification): a plain rise.
5. Reduce Motion: a fade.

Remember the place **per opened page** (by route key), or going back shrinks into the wrong thing.

## Trays and messages

- One tray and one message for the whole app, above every page, held in a small store. Not a modal in each page.
- A tray springs to the height of what it holds, up to 86% of the screen. A tray opened from a tray takes its place and has a back button.
- While a tray or lock is up, hide the pages below from the screen reader on both systems:
  `accessibilityElementsHidden` and `importantForAccessibility="no-hide-descendants"`.
- Android's Back closes the tray first.
- A message must not repeat what the open page already says, or cover its title.

## Touch

- A finger on an object takes the object, a finger beside it scrolls the page: `Gesture.Pan().manualActivation(true)`, and decide on
  the first touch whether something is under it.
- `activeOffset` and `failOffset` on every pan inside a scrolling page.
- **Something that is invisible can still be touched.** A pinned bar at opacity 0 took all taps in the corner where Settings was. Move
  it off the screen, or set `pointerEvents: 'none'`, while it is hidden.

## Art

- SVG is fine for charts, icons and simple characters. Many moving SVG parts are slow; rendered pictures are not.
- A turning object is one picture with all angles: a clipping view of one cell, and the picture inside moved by `translateX` and
  `translateY` from a derived whole number. See `rendered-3d-objects`.
- On Android an image fades in by default: `fadeDuration={0}` for anything that is swapped or animated.
- Real logos (coins, banks, networks) as their own files. A redrawn logo looks wrong at once.

## Piles

Loose objects run in one `useFrameCallback` over one shared array, not one component with its own physics each. How to make them come to rest:
"Hold and physics" in `use-cases.md`. Keep the step a plain function, so that a test can drop 60 piles without a phone.

## Haptics

One small file with `pick`, `land`, `good` and `no`. Pages call these and never the library.

## The web build

The same app in a browser is the quickest way to look at every page, and to film it. It is not a phone:

- Safe areas are 0, there is no keyboard and no haptics. Say so in the report.
- A page can grow to the height of its content, so a bar at the bottom ends up below the screen. Give the stack's card `height: '100%'`.
- Editing files while frames are taken reloads the page.
- A tab that was visited stays mounted: `document.querySelector` finds the hidden one first.

## Checks

- [ ] Types, linter and formatter clean; the sums and the physics tested without a phone
- [ ] Every page at 320 wide, light and dark, with the longest numbers and with hidden ones
- [ ] Every press target was tried with the page at rest **and** scrolled, since bars that come and go cover things
- [ ] A release build on a real phone, on both systems, or the report says which was not tried
