# From an idea to an atlas

Contents: writing an object, shapes, materials, when it looks wrong, sizes, objects that change, logos as
coins, other renderers.

## Writing an object

An object file has two functions. `shape` answers "how far is this point from the
surface, and which material is there". `look` gives the material.

```c
// A clay acorn with a rough cap.
static R shape(V p) {
  R o = {egg(add(p, v(0, .18f, 0)), v(.46f, .60f, .46f)), 0};
  float cap = smax(ball(sub(p, v(0, .12f, 0)), .56f), -(p.y - .12f), .06f);
  o = join(o, (R){cap, 1});
  return join(o, (R){stick(p, v(0, .62f, 0), v(.08f, .86f, 0), .05f), 1});
}
static M look(int m, V p) {
  if (m == 1) return (M){rgb(0x7A4B2C), .8f, 0, .2f, 0};
  return (M){rgb(0xD9964A), .3f, 0, .8f, 0};
}
```

y is up, x right, z towards the viewer. **Everything must fit in a ball of radius 1**;
what sticks out is cut off without a message in `look`, and warned about in `make`.

Work from big to small: the main mass, one feature that gives the outline, then two or
three small parts. 6 to 15 parts are enough. More reads as noise at 200 pt.

## Shapes

| Call | Gives |
|---|---|
| `ball(p, r)`, `egg(p, v(rx, ry, rz))` | sphere, ellipsoid |
| `stick(p, a, b, r)` | rod with round ends |
| `brick(p, v(hx, hy, hz), r)` | box, half sizes, rounded by r |
| `can(p, r, h, e)`, `cone(p, bottom, top, h, e)` | upright, half height h, edge rounded by e |
| `ring(p, big, thin)` | ring lying flat |
| `star2(x, y, r, in)` | flat star; see `star.h` for giving it depth |

| To | Do |
|---|---|
| Move | `sub(p, v(x, y, z))` before the call |
| Turn | `turnx`, `turny`, `turnz` in degrees, on p |
| Repeat left and right | `v(fabsf(p.x), p.y, p.z)` |
| Put side by side | `join(a, b)` keeps both materials |
| Melt together | `smin(a, b, k)`, k is the width of the join |
| Cut away | `smax(a, -b, k)`: a dent, a bowl, a hole |

Round every edge by at least .02. The highlight along an edge is what makes a render
look real; a perfectly sharp edge has none.

## Materials

`{colour, roughness, metal, coat, glow}`

| Material | Values |
|---|---|
| Enamel, glazed ceramic | colour, .1, 0, 1, 0 |
| Plastic, painted wood | colour, .4, 0, .6, 0 |
| Clay | colour, .7, 0, .3, 0 |
| Wool, felt, marshmallow | colour, .9, 0, 0, 0 |
| Gold | F2B53A, .34, 1, 0, 0 |
| Brass, polished | E9B765, .24, 1, 0, 0 |
| Lit glass, a screen | colour, 1, 0, 0, 1.2 |

Choose colours a little darker and more saturated than you want: the studio is bright.
Knitting and wool are shape, not colour: a small wave added to the distance
(`moon.h`), or many balls melted together (`sheep.h`).

## When it looks wrong

| You see | Because |
|---|---|
| Holes or torn thin parts | Steps too long: put `#define CAREFUL .5f` at the top of the file |
| Grain | Too few samples: `--samples 64`. Metal with roughness over .4 needs most |
| A face on the back | Turned the wrong way; `turnx(p, -90)` instead of 90 |
| A lit part is almost white | Glow over about 1.3; lower it, and deepen the colour |
| A black object | Colour below about 15% brightness has nothing to show. Raise it, add coat |
| Slow | Bumps everywhere: return early when p is far from the bumpy part, as `moon.h` does |
| A flat thing shows its underside | It leans the wrong way: `turnx(p, -34)` shows its top to the viewer |
| Creases near the ends of a bent shape | Distance to an arc breaks past its ends. Chain 20 or more rods of changing thickness instead, as a banana needs |
| Ragged edge inside a hole | A wave by angle gets very short near the middle. Fade it out there |
| Pieces that float | Overlap parts by .02 or more |

## Sizes

| Frames x size | On disk (WebP) | In memory |
|---|---|---|
| 24 x 320 px | about 200 KB, estimated | 10 MB |
| 36 x 480 px | 440 to 770 KB, measured on six objects | 33 MB |
| 36 x 640 px | about 1.1 MB, estimated | 59 MB |

Stay below 4096 px a side: some Android phones cannot show larger pictures. Memory is
width x height x 4 whatever the file size.

## An object that changes instead of turning

The same renderer makes a character with states, such as a purse that opens. Used in the wallet Satchi:

- Put a value in the object file (`#define OPEN 0.f` unless it is given) and render 6 to 8 steps of it at one angle. Pack them like angles. The app shows the step
  that is nearest to its spring, so opening can be interrupted.
- **Front and back as two pictures** if something goes inside: back, then the coins, then front. Render each with the other part left out.
- Parts that move by themselves (arms, a lid) get their own strip. Draw eyes and mouth in the app over the render, so they can blink and look.
- Shown larger than about 300 pt, render that size apart: a stretched one is soft on the most important page.
- Leave some clear lines round each cell. Without them a neighbour shines through at the edge.

## Flat logos as coins

A flat mark becomes a medal by turning its picture into two tables in the object file: its colours, and for each point the distance to the edge of the
mark, which raises it. One script then makes the whole set with the same rim and light. Keep the mark's own colours, use the owner's file and note where it came from. Small
places (lists, buttons) keep the flat original: at 24 pt the medal cannot be read.

## Other renderers

The app only needs the atlas: equal square cells, row by row, frame 0 facing the
viewer, turning to the right, clear background. If the user has Blender models or a
designer's files, render those there with the same rules: fixed lights and camera,
the object turning, a transparent film, 36 frames, long lens (80 mm or more), camera 10
degrees up. Then pack the frames. This route has not been tried with this skill, so
test it on one object first.

For fur, glass, liquid or a face with skin, use such a tool: this renderer has none.
Image generators are not suitable, since the object changes from angle to angle.
