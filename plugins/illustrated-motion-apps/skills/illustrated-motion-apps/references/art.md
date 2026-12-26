# Art

Contents: the format, building a character, expressions, stickers, scenes,
colour, type, checking.

## The format

Drawings live in `assets/art/*.txt`, one shape per line, back to front. They stay
sharp at any size, weigh a few hundred bytes, and any part can move.

```
@name                          starts a drawing
f RRGGBB <path>                fill
s RRGGBB width <path>          round-capped stroke
d RRGGBB width on off <path>   dashed stroke
clip <path>  ...  endclip      everything between is cut to the shape
eye x,y rx,ry tilt pupil       eye that can look and blink
?tag <any line>                drawn only while that tag is active
```

| Path | Points | For |
|---|---|---|
| `S` | smooth, closed | bodies, leaves, hair: nearly everything |
| `C` | smooth, open | mouths, brows, creases |
| `P` / `L` | straight, closed / open | buildings, signs / lines |
| `E` | `x,y rx ry tilt` | cheeks, highlights |
| `R` | `x y w h radius` | cards, screens |
| `B` | `x,y:bulge` | a run of outward arcs: clouds, curls, wool |

`x,y!` makes a corner in a smooth path. Use as few points as describe the shape:
8 for a body, 5 or 6 for a leaf. Too many points is what makes drawn curves lumpy.

If the user has SVGs, keep them: use their path data in `Path`, or a package.
Where parts must move, split them by part instead of by colour.

## Building a character

Work on a 400 x 400 square with the feet on a common line, so that all of them
stand on the same floor.

1. **Silhouette first.** Fill it in one colour and look at it 40 px tall. If it
   cannot be told from the others, change the shape and not the details.
2. **One big form and one feature** that sticks out of it: a leaf, a hat, ears.
3. **Shade by clipping.** Clip to the body and lay one darker band across the
   bottom. One lighter ellipse at the upper left. That is enough; three or more
   shades per shape starts to look like clip art.
4. **Face low and close together** reads as young and friendly. Eyes at about half
   height, cheeks just under and outside them, mouth small and between them.
5. **Overlap, never touch.** Parts either clearly overlap or have clear space.
6. **Break symmetry** once: a tilted leaf, a parting, one raised brow.

Vary within a cast: one tall, one wide, one round; different feature on each; the
same eyes, line weight and shading throughout. That is what makes them a family.

Give important characters their own eyes and proportions. The starter's critters
are samples: replace them rather than shipping them.

A cast that is seen side by side (days of the week, categories) needs more than new colours: change the
outline, the eyes and one thing it wears or holds. Test it filled in black at 40 px.

Clothes are part of the silhouette. For clothes of a real culture look up the names and the cut of
each piece, keep pattern and drape right, and ask someone who wears them before release.

## Expressions

Keep the parts that change on tagged lines and pass the tags when painting:

```
?calm  s 6b3a1c 7 C 178,268 200,280 222,268
?happy f 6b3a1c S 170,262! 200,268 230,262! 222,296 200,304 178,296
```

Most feeling comes from the brows, the lids and the mouth, in that order. Under about 60 pt leave brows and
lashes out: a small stroke near the eye reads as angry or sad. Cheeks and eye shape are safe. A change
of face looks right when it happens under a blink or a hop, which hides the swap.

## Stickers

`Art.paint(border: 9)` draws the white die-cut edge by stroking the outline behind
the art, with a hairline round it. Keep the border the same width **on screen**
for every sticker by dividing by the scale. Add a soft shadow, and let the sticker
tilt a few degrees. Clipped shading is left out of the outline automatically.

## Scenes

Decide what the scene says in one glance, then draw three depths: something large
and cropped in front, the subject, and a simple back. Tint far things towards the
background colour. Repeat shapes at uneven spacing. Leave a calm area where text
will go. Detail goes near the subject and nowhere else.

For scenes too intricate for the text format, write a paint function with the same
rules, taking its progress as an argument so that it can open, grow or fold.

## Colour

One paper colour, one ink colour (never pure black), one accent per section, and
the art's own palette of 5 to 8. Shade by shifting hue as well as darkening:
orange goes towards red, green towards blue. Keep text at a contrast of 4.5:1 or
better, 3:1 for large text; art may be softer.

## Type

Use the real system font. On Apple's phones that is SF Pro Text below 20 pt and Display
above, each with its own tracking. Native text does this by itself; on a canvas or in Flutter add it
(`Pen.text` in the Flutter starter does). Do not bundle Apple's
font files; its licence does not allow shipping them. For a rounded face, ask the
system for it at run time, or bundle an open font such as Nunito.

On a canvas position text by its baseline. Use tabular figures for numbers that change.
Uppercase labels need extra tracking, large bold titles less.

## Checking

Render a sheet of all drawings and look at it, large (about 600 px) and small (40 px), on light and dark, after
each drawing. Any way to make a picture from code will do: a preview, a snapshot test, a page in the browser. In the
Flutter starter it is `OUT=/tmp/art flutter test tool/art_sheet_test.dart`.

Ask: does each read at 40 px? Do they look like one hand? Any gaps, kinks or
slivers? Is the face centred in its body? Two or three rounds are normal; the
first attempt is a sketch.
