# Design system

Contents: how to use this, colour, type, space, corners and depth, components, states,
iPhone and Android, conflicts and decisions, text size, right to left, checking.

A base to start from when the project has no design system of its own. If it has one, that
one wins; use this to find what is missing. The code is `lib/core/kit.dart` (values) and
`lib/shared/widgets/controls.dart` (controls) in the Flutter starter; in another framework, make the same list in its own theme.

Where numbers come from: **m** measured in finished apps on a 402 pt wide screen, **g** from
Apple's, Google's or W3C's guidelines, **d** a decision of this skill between them.

## Colour

Colours are named by job (`Kit`), so that a second theme is one more `Kit`.

| Job | For | Needs |
|---|---|---|
| `paper`, `card` | background, raised surface | tell apart by colour or shadow |
| `ink` | titles, numbers, main text | 4.5:1 on both (aim for 10) |
| `soft` | captions, units | **4.5:1 on both** g |
| `accent`, `onAccent` | the one main action | 4.5:1 between them; 3:1 to paper |
| `off`, `onOff` | not usable yet | 4.5:1, because its words say what is missing d |
| `line` | outlines that carry meaning | 3:1 |

- One accent per screen. A category may own a colour, and then has it **everywhere**: tile,
  chart bar, header, badge. Seen in every strong reference with categories.
- One hue in several depths looks calmer than several hues: background light, card
  lighter, text dark, all from it.
- Colour never carries a meaning alone. Add a word, a tick or a shape.
- `Kit().weak()` lists pairs that cannot be read. Keep the test that calls it. For a pair
  outside the kit use `contrast(a, b)`.

Do not copy greys from pictures of apps. Of the ones measured for this skill, most small
captions had 2.5:1 to 3.9:1 and fail. The same look at 4.6:1 is as quiet and can be read.

**Pages of an app with objects on them** work in three layers: a page of white or nearly white, coloured or white surfaces, and
objects without boxes. See "Layers" in `whole-app.md`. When a colour fills the page, let it spread from the
point that was touched.

**Choosing the main colour.** Look at the character and the objects **on** it, large, before deciding: gold and skin tones die on
pink and cream, and stand out on a clear blue. Then see it as a whole page, not as a swatch. If a colour is changed late, search the
app icon, the splash picture, the favicon and the rendered art for the old one.

**Other people's marks** (coins, banks, cards, shops) are used as they are: their own drawing and colours, inside your shape. Note their source, and leave clear space so that
round ones are not clipped by their frame or their neighbour.

## Type

| Role | Size / weight | On Android (M3) |
|---|---|---|
| Giant number | 64 to 120, bold; unit and decimals 40 to 45% of it, raised m | display large 57+ |
| Question, screen title | 28 to 34, bold | headline large 32 |
| Section, card title | 20 to 22, semibold | title large 22 |
| Row title, button | 17, semibold | title medium 16 |
| Text | 17, regular | body large 16 |
| Caption | 14 to 15 | body medium 14 |
| Tab label | 11, semibold; the smallest anywhere g | label medium 12 |

- Three sizes on a screen, four at most. Difference comes from weight and colour first.
- One giant number per screen, with what it counts next to it in words.
- Line height 1.3 for text, 1.1 for titles. Lines of 30 to 40 characters on a phone.
- Numbers that change use equal-width figures (`tabular: true`, or `Digits`).
- Sentence case, everywhere. Capitals only for labels of one or two words, spaced.

## Space

`Gap`: 4, 8, 12, 20, 32. Screen margin 20 m (20 to 25 seen).

- Inside a group 8 to 12, between groups 20 to 32. If unsure where something belongs, the
  gap is wrong, not the lines missing.
- Card padding 20 to 22 m. Gap between cards 12 m.
- The last content ends 24 above the floating bar. Let it scroll under the bar only with a
  fade of the paper colour below; two layers of text over each other is a fault seen in a
  reference.

## Corners and depth

- `Corner`: chip 14, button 20, card 28, sheet 36. **Inner = outer - gap** (`Corner.inside`),
  so that curves run parallel. A sheet 8 from the screen edge follows the phone's own curve.
- Depth by colour first. Shadow only for what floats: soft, one direction, 6 to 10 down, blur
  20 to 30, 8 to 12% of a dark tone of the background, not black.
- In the dark, higher is lighter; shadows do not show.

## Components

Sizes in points. "Say" is what a screen reader hears.

| Part | Size | Behaviour | Say |
|---|---|---|---|
| **Main button** `Cta` | 56 high (56 to 62 m), full width - margins, corner 20 or fully round | Shrinks to 96.5% while pressed. Words change in place over .3 s. Not usable: quiet colour, tells why, shakes once when tapped | its words; "dimmed" |
| **Round button** | 44 to 48 | Icon 20 to 24. Same place on all screens | the action, not the icon: "Close" |
| **Choice card** | 56 to 104 high, 12 apart | Outline + tick within 4 frames of the tap m | title, consequence, selected |
| **Chip** | 36 to 44 high, target 48, corner 14 | Fills; wraps to new rows, never scrolls out of sight if there are under 8 | name, selected |
| **Dial** `Dial` | 72 high, marks 14 apart, longer every 4th or 5th | Follows the finger, ticks per value, coasts, rests on a value | label, "30 minutes", swipe up or down |
| **Number** `Digits` | any | Each digit turns by itself, .5/.9. `decimals: 1` shows 24 as 2.4 | the full number once at rest |
| **Hold** `Hold` | 64 or more | Fills in 1 to 2.6 s m, drains in .3 when let go; words say "Keep holding" | the action; a double tap does it at once |
| **Slide to confirm** `Slide` | 60 high, knob = height - 10 | Past 85% goes; then *waiting*, then *done*, never done at once | the action; a double tap does it |
| **Sheet** `Sheet` | 8 from the edges, up to 90% of the height, corner 36 | Opens .40/.90, closes .32/1; drag down, tap outside, close button | "Close"; nothing beneath is read |
| **Bubble** `Say` | text 17, padding 18 x 11, up to 260 wide, corner 20 | Grows from its tail, .34/.8 | its text |
| **Steps** `Steps` | 6 high, 6 apart | Fills from the left, .45/1 | "Step 2 of 5" |
| **Tab bar** `Tabs` | 62 high, 3 to 5 places g, up to 88 each | Pill slides .30/.86; label always there | name, "Tab 2 of 4", selected |
| **List row** | 56 to 64, icon 44 to 50 m | Whole row is the target | title, then value |
| **Message** `Island` | 76 high, screen width - 24; about 5 s | Drops from the camera island, or from above the screen without one. One action. Push up to send it away. A new one changes the words of the old | title and text; the action |
| **Peeper** | about 54 wide | Looks over an edge, follows the finger, ducks when touched. One per screen | nothing, it is decoration |
| **Banner** | 48 to 56, from the top, 3 to 4 s | One line, and one action at most. Never the only place for an error | announced |
| **Progress** | 12 high m | Moves when the thing arrives, not when tapped | "4 of 10 nights" |

Use the same part for the same job on all screens. A new part is allowed if the table has
none for the job, and then it is used at least twice, or it is the "one moment".

## States

Every screen that shows data needs all of these drawn. Leaving them out is the most usual
difference between a demo and an app.

| State | Do |
|---|---|
| Empty | The character or object, one line that says what will appear here, one button |
| Loading | Shapes of the real layout at rest; from .3 s on, not before. No endless shimmer |
| Partly loaded | Show what there is; do not move it when the rest comes |
| Error | What happened, what to do, "Try again"; keep what was typed |
| Waiting for someone | Say for whom: "Asking Dad". Not a spinner, not "done" |
| Done | The result, not only a tick: "$61 a month saved" |
| Nothing left | Words in the place of the number: "All done". A giant 0 reads as a bad score, on the best day of all |
| Nothing planned | Its own words: "Free day". It is not a day that went wrong |
| Undo | 5 s, for deleting and spending. Better than "Are you sure?" for small things |

The heading has to be true in every state too. "Left today" over "All done", or "Left on Monday" for a Monday that
is finished, is a sentence nobody would say. Read heading, number and pill aloud together, for each state.

**One message for one event.** If the open page already says it, no banner does. Two of them at once cover the title and read as two events.

**Draw every count, not only the nice one.** Whatever repeats (stickers on a card, chips, avatars) gets a picture with
1, 2, 5, 7, 8, 9 and 11 of them:

- None alone on a last row. One row while they fit, then rows of nearly the same length: 5 and 4, not 8 and 1.
- A few stand together under the text. From about five they use the whole width, or the gap at the end looks like
  something is missing.
- Give the number and the words that replace it the same height, so the page does not move when they change.

## iPhone and Android

One design with its own character may look the same on both. These may not:

| | iPhone | Android |
|---|---|---|
| Smallest target | 44 x 44 g | 48 x 48 g (`Tall.target` is 48 for both d) |
| Back | swipe from the left edge | system gesture or button: `canBack` + `back()` in the scene |
| Font | SF, from the system | Roboto or the phone's own; do not ship SF |
| Text sizes | Dynamic Type, up to 310% | font size up to 200%, not linear |
| Sheet on a wide screen | centred, narrower | has a largest width too, 640 |
| Message at the edge | banner at the top; do not imitate the Dynamic Island outside its real use | snackbar at the bottom, above the bar |
| Switch, date, share, alert | the system's | the system's |
| Edge to edge | safe areas | draw behind both bars, keep taps clear of the gesture bar |
| Press feedback | shrink or dim | shrink is fine in a drawn app; ripple in a Material one |

From 600 wide (M3 "medium") do not stretch the phone: limit the content to about 560, or put
the list beside the detail and the tabs in a rail.

## Conflicts and decisions

| Question | Guidelines | References | Here |
|---|---|---|---|
| Button height | Apple 44+, Material 40 to 56 | 56 to 62 | 56 |
| Bold text of 14 pt at 3:1 | allowed by WCAG as "large"; Apple's table lets any bold text use 3:1 | common | 4.5 below 18 pt, bold or not |
| Smallest text | Apple 11, Material 11 | 10 seen | 11, only in tabs; else 14 |
| Labels in the tab bar | both: yes | mostly yes | always |
| Holding, sliding, dragging, shaking | WCAG 2.5.7: another way without dragging | often missing | always another way, see the parts |
| White flash at an unlock | WCAG: at most 3 a second | one, .1 to .15 s | none; light behind the object |
| Custom keyboard | both: the system's | in two flows | the system's, always |
| Main button that cannot be used yet | visible, says what is missing | both | stays if a *choice on this screen* is missing; is not there if a *gesture* is, which is shown instead |
| Message drawn out of the Dynamic Island | Apple: the island is for Live Activities | an app that does it well | allowed inside the app if the owner wants it; say in the report that a reviewer could object, and use the plain banner on Android |
| Colour of a disabled button | exempt from contrast | very pale | 4.5, since it explains itself |

## Text size

`Scene.type` is the user's text size, 1 when normal, and `Pen.para` follows it.

- Lay out from top to bottom from the heights that `para` returns. Fixed positions are only
  for screens where nothing grows.
- Text people *read* grows to 200%. Giant numbers and tab labels may stay, since they are
  large, or have the long press magnifier of the system in a normal tab bar.
- When it gets tight: first the drawing shrinks, then the space, then the page scrolls.
  Never cut the text.
- `Pen.text` is one line and does not grow: for numbers, names and buttons. Give it `maxWidth`.

## Right to left

The canvas stage draws left to right. For Arabic or Hebrew mirror positions yourself, and
use the framework's own text there. Mirror: order, back arrow, progress, direction of travel, dials. Do
not mirror: numbers, clocks, media controls, faces, logos. One reference is a full Arabic
app and does exactly this; the starter does not do it for you, so say so when it matters.

## Checking

- [ ] `Kit().weak()` is empty, for each theme
- [ ] Every size, gap and corner on the screen is in this file or in the project's own
- [ ] Squint: is one thing clearly first?
- [ ] 320 to 375 wide, 440 wide, a tablet, and Android with 3 buttons
- [ ] Text at 200%, bold text, Reduce Motion, a screen reader from top to bottom
- [ ] Each state from the table was drawn and looked at
- [ ] Everything done by a gesture can also be done by a tap
