# Motion

Contents: springs, recipes, gestures, choreography, special moves, idle life,
when it feels wrong.

## Springs

A spring has a target, a position and a speed. Changing the target keeps the
other two, which is why it can be interrupted at any moment. Use springs for
everything a user can cause. Use a fixed curve only for things nobody can
interrupt, such as a looped sparkle.

`Spring(clock, start, response: s, damping: d)`: response is roughly how long it
takes in seconds. Damping 1 stops dead, .85 has a hint of life, .5 is a toy.
`to` retargets, `snap` follows a finger, `kick` adds speed (hop, shake, wobble).

Tie bounce to meaning. Things with weight or character may bounce; surfaces,
fades, colours and the camera should not. If everything bounces, nothing does.

## Recipes

Values from the two source apps. Start here, then adjust by looking.

| What | Response | Damping |
|---|---|---|
| Press down or release tint | .22 | 1 |
| Fade in or out, colour change | .20 to .30 | 1 |
| Tab indicator, segmented control | .30 | .86 |
| Sheet or card opening | .40 | .88 to .92 |
| The same thing closing | .30 to .36 | 1 |
| Item moving to a new place | .42 | .82 to .86 |
| List rows rising in | .42 | .84 |
| Bubble or toast appearing | .34 | .74 to .86 |
| Sticker or product popping in | .41 | .47 |
| Price tag or small badge popping | .36 | .55 |
| Squash and stretch | .32 | .42 |
| Head tilt, wobble | .40 | .55 |
| Eyes turning | .28 | .85 |
| "Not enough" shake (kick) | .18 | .30 |
| Camera pan or zoom | .62 | 1 |
| Snap to page after a flick | .40 to .50 | .86 to .95 |
| Keyboard, with content above it | .42 | 1 |

Closing is faster than opening and does not bounce: the user has finished with it.

## Gestures

- **Follow exactly.** While a finger is down, set the value with `snap`. Any
  smoothing here reads as lag.
- **Subtract the slop.** A drag is recognised after about 8 pt; count from there
  or the content leaps.
- **Measure speed over the last 50 ms**, using the touch events' own timestamps.
  A finger that stopped before lifting has no speed, however fast it was before.
- **Decide by landing point, not by position.** `landing(x, v)` says where the
  flick would coast to; snap to whatever is nearest that, and pass the speed on to
  the spring. A short quick flick and a long slow drag then both do what was meant.
- **Limit** to one page per flick where each page matters; allow several for dials.
- **Catchable.** Touching something that glides stops it where it is. Lifting
  without moving must send it on to a resting place; forgetting this leaves
  things stuck between pages.
- **Edges.** Drag past the end with `rubber`, spring back on release. Cap the
  speed carried into the bounce (about 900 pt/s, halved), or a hard flick throws
  the content off screen. Apply the limits to the coasting step as well as to the
  drag.
- **Haptics.** Selection click when a value or page changes, light impact when
  something lands or is pressed, warning for refusal. Fire on the event itself,
  once, never per frame.

## Choreography

- Start parts 2 to 5 frames apart (`clock.after(.03 to .08, ...)`). Lead with what
  was touched, then content, then secondary controls. Keep the whole entrance
  under about half a second and accept input during it.
- Let one thing overshoot. Text around it fades and moves 8 to 12 pt without.
- Grow things from where they come from: a bubble from its tail, a menu from its
  button, a card from its slot, by scaling around that corner and not the centre.
- Keep things continuous between screens. An avatar in a list that becomes the
  header should travel there as the same object.
- A sent message leaves its input field: paint it above the field until it is
  clear of it.
- Things that react: eyes follow the finger or the newest object, the shadow
  shrinks as its owner rises, neighbours lean, a tile squashes when hit.
- Contents of an opening card arrive over parts of its progress:
  `ramp(open.x, .35, .8)` for the first line, `.5, .95` for the next. They then
  reverse correctly when it is interrupted.
- Something thrown follows an arc (`- height * sin(pi * t)`) and turns on the way.
- Cause before effect: the counter goes up when the coin arrives, not on the tap.

## Special moves

**Squash and stretch.** Drive it from vertical speed and keep the volume: scale y
by `1 + k*v`, x by the inverse, limited to about 12%. Anchor it at the feet.

**3D flip.** A plain y-rotation looks like cardboard. Three things fix it: a little
perspective; a tilt out of plane, `tilt = -.4 * sin(2 * yaw)`, so it tumbles about
a slanted axis; and thickness, by drawing the silhouette a few times between the
faces. Swap faces when the normal turns away, and shift the highlight with the yaw.

**Flight of many objects.** For things that swirl into a grid or ring, give each a
start delay, a spring for its place, one for size and one for turn. Decide which
passes in front, and change depth only where they do not overlap.

**Fold and unfold.** Shade each panel by its angle and keep the hinge edge fixed.
The shading is what sells it.

**Backdrop.** Dim behind a sheet by its progress, not on a separate timer, so that
dragging the sheet brings the light back.

**Words coming into focus.** For a few large words: each fades in over .38 s, .075 s
apart, from a blur of about 12% of its height and 30% lower. Lay the whole text out
first so nothing moves, and end as plain text. Never on long text: the blur is costly.

**Circle reveal.** Uncover the next scene from the point that was touched, .5 to .6 s
without overshoot. Its content starts after the circle has passed it. If words are
there before their background, they hang in the air for a few frames.

**Fast pans.** Blur along the direction of travel, about the distance covered in half a
frame, and none at rest. Without it large objects flicker instead of moving.

## Idle life

A blink takes .08 to .12 s to close and as long to open, every 2 to 5 s at uneven
intervals. Glances last about a second. Swaying is 1 to 2 degrees over 3 to 4 s.
Characters on one screen must not blink together.

Schedule blinks with `clock.after`: the clock sleeps in between. Something that
sways without end keeps the whole screen drawing at full rate, so reserve it for
short moments, or for one thing the user is looking at, through `ambient`. Seed
the randomness so that replays match. Drop the swaying under Reduce Motion.

## When it feels wrong

| It feels | Usually because |
|---|---|
| Laggy under the finger | A spring or curve between finger and content; slop not subtracted |
| Jumpy on release | Finger speed not passed on, or units mixed up (pages/s and pt/s) |
| Jumpy when tapped quickly | Animation restarted from its beginning instead of retargeted |
| Floaty | Response too long; most interface motion belongs under .45 |
| Cheap or childish | Everything bounces, or text bounces |
| Stiff | All parts start together; nothing reacts; damping 1 on characters |
| Mechanical | Same delay and size everywhere; synchronous blinking |
| Like a slideshow | Cross-fades where an object should have travelled |
| Right in the demo, wrong in the hand | Only tried with scripted, well-spaced touches |
| Stuttering | See performance in `architecture.md` |
