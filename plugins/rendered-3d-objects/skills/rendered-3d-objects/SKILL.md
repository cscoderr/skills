---
name: rendered-3d-objects
description: Make small 3D objects - badges, medals, rewards, products, collectibles, tactile icons - that look like clay, enamel, wool or metal, turn under the finger, and run in any app or website as pre-rendered pictures instead of a 3D engine. Includes a renderer that needs only a C compiler and Python, eight example objects, and a ready turntable widget for Flutter. Use whenever someone wants a 3D badge, a trophy or product they can spin, a 360 view, an unlock or unboxing moment, a "claymorphic" or realistic object in an app, or shows a video with such objects, even if they do not say "3D render". Not for games, AR, or models the user must zoom into or change.
---

# Rendered 3D objects

An object on a phone that turns under the finger looks like it needs a 3D engine.
It does not. Render it once from 36 angles, put the angles in one picture, and show
the one that matches the finger. It looks better than live 3D, because each picture
can take as long as it needs, and it costs the phone one image.

## Is this the right tool?

| The user needs | Use |
|---|---|
| To turn an object left and right, or watch it turn | This skill |
| One picture that never turns | One frame from here: `turntable.py look`, or an illustration |
| Any angle, zoom, or changing parts and colours | A real 3D engine |
| A flat card or ticket that flips | Two pictures and a perspective matrix, no render |
| A cute character that talks and changes mood | Vectors: `wobbo-stickers` or `illustrated-motion-apps` |

## Work in this order

1. **Decide the set.** One line per object: what it is, and why it belongs to this
   moment. Objects say something specific ("the lantern: ten nights with lights out
   on time"), not "Badge 3". If the
   request does not name them, propose a list and ask before rendering: each one takes minutes. Choose 2 or 3 materials for the whole set.
2. **Describe the first object** as a short `.h` file. Start from the nearest of
   `scripts/objects/`: `star` (metal), `lantern` (enamel and light), `sheep` (wool),
   `clock` (many parts), `mug` (pattern), `moon` (clay and knitting),
   `burger` (soft layers), `jollof` (hundreds of grains in a bowl). Read
   `references/pipeline.md` for the shapes and materials.
3. **Look at it**, from four sides, on light and dark, and small:

   ```
   scripts/turntable.py look my_object.h /tmp/look.png --quick
   ```

   Open the picture. Correct, look again; three rounds are normal. `--quick` is grainy
   but shows the shape; leave it out for the last look. Finish one
   object fully before starting the others, since it sets the style.
4. **Render all angles** (1 to 3 minutes each on a 10-core laptop, and up to 10
   for hundreds of small parts, so run it in the background):

   ```
   scripts/turntable.py make my_object.h app/assets/objects/my_object.webp --size 480 --still 192
   ```

5. **Put it in the app.** The picture works in any framework; you choose how to show
   it, see below. Then build the screen
   from `references/screens.md`: a shelf, a detail that turns, or an unlock.
6. **Check** with the list at the end.

## In the app

What `make` gives is one picture, a grid of all angles, so any framework can show it. The grid has
`columns = ceil(sqrt(frames))` (6 for 36), frame 0 faces the viewer, and they run row by row. For a turn `t` (1 is once round):

```
i = floor(t * frames) mod frames      cell = image width / columns
x = (i mod columns) * cell            y = floor(i / columns) * cell
```

Draw that cell: a clipped image, a canvas draw with a source rectangle, or `background-position` on the web. Drag:
`t += dx / (2 * width shown)`, then let it coast. Add arrow keys, a label and steps for screen readers.

In Flutter this is done already; copy `assets/turntable.dart`:

```dart
final star = await Turntable.load('assets/objects/star.webp');   // when the detail opens
TurntableView(star, label: 'Gold star', size: 240)               // drag, flick, arrow keys, VoiceOver
star.dispose();                                                  // when it closes
```

In a painter of your own, or in a `Stage` from `illustrated-motion-apps`, call
`star.paint(canvas, rect, turns)` and drive `turns` with that app's own spring.

## Rules

- **The light never turns.** The object turns inside a fixed studio. If highlights
  travel with the surface, it looks like a sticker on a ball. The renderer does this.
- **Every object in one set shares** the lamp, the tilt (10 degrees), the frame count
  and the margin. Change one and re-render all. The exception is what lies in a bowl or
  on a plate: `--tilt 32`, or its rim hides it.
- **Frame size is twice the size shown in points.** Shown at 240 pt: `--size 480`.
  On a 3x screen that is slightly soft, which nobody sees while it moves.
- **36 frames for a finger, 24 for a decoration that only peeks round.** Under 24 the
  steps show. Between two angles, lay
  the next one over the current one, which stays **solid**, so a slow turn does not tick. Never fade
  one out while the other fades in: the object turns see-through. In a painter of your own,
  let it settle on a whole frame, where its edge is sharp.
- **One atlas in memory at a time.** 36 frames of 480 px are 33 MB. Lists and shelves
  use the `_still` pictures.
- **A finger across the object is half a turn.** Let it coast after a flick, and stop
  dead when touched.
- **Say that it turns.** Swing it 20 degrees and back once when it opens. A hint in
  words is needed only if a test person misses it.
- **A drag is never the only way**: arrow keys and screen reader steps are in the
  Flutter widget; elsewhere add them. Next and previous need buttons too.
- **Ground it.** A soft ellipse under a standing object, further down and paler under
  a floating one. An object without a shadow is a cut-out.
- **Quiet surroundings.** One flat colour behind it, one title, one fact, one button.
  Two rendered heroes on a screen compete.

## Check

- Watch all frames once: `turntable.py` warns if one touches the edge of its cell.
- From the side and the back, is it still finished? People turn it round at once.
- At 64 px, can the objects of the set be told apart by outline alone?
- Locked ones: clearly locked, with what unlocks them in words, not only grey.
- Reduce Motion: no swing, no coasting, no flash. The object can still be turned.
- Turn it fast on a real phone in profile mode, and open and close it ten times while
  watching memory.

Report what was rendered and how, the size on disk and in memory, and what was not
tried on a device.

## Reference files

- `references/pipeline.md`: writing an object, materials, sizes, other renderers.
- `references/screens.md`: the shelf, the detail sheet, the unlock moment and money
  or gift objects, with sizes and timings.
