# Screens with objects

Contents: shelf, detail, unlock, gifts and money, timings.

Each of these was seen in finished apps and measured there; the numbers are starting
points on a 402 pt wide phone.

## Shelf

- 2 or 3 to a row, still pictures of 96 to 120 pt, name under each, 24 pt between rows.
- The first locked one is the most interesting place on the screen: show its outline at
  25% and say what opens it, "3 more nights". Leave later ones plain.
- A count in the heading: "4 of 6". Order by when they were earned, not by rarity.
- The whole cell is the button, label "Lantern, earned 12 March" or "Clock, locked, 3
  more nights".

## Detail

A sheet over the shelf: 8 pt from the screen edges, corner 36.

1. The object travels from its cell and grows. Swap the still for frame
   `335 / 360` of the atlas once that is loaded: the still was made at the same angle,
   so the swap is not seen. Never open on an empty space while it loads.
2. It swings 20 degrees and back, once.
3. Name in 28 pt, one specific fact in 17 pt, then the date. "Ten nights with the light
   out by 11", not "Congratulations!".
4. Neighbours look in from the sides at 15% opacity, about a third visible, when there
   are several. Give arrow buttons as well as the swipe. A drag that starts on the
   object turns it; one that starts beside it changes the object.
5. Pushing deeper inside the sheet: keep the object in place and exchange the text. Back
   is on the left, close on the right, on every level.

## Unlock

Earned things deserve four seconds, once. Afterwards it is on the shelf.

| Time | What |
|---|---|
| 0 | Press. The button shrinks to 96%; the pieces or the closed object lean in |
| .4 s | They meet. Haptic, medium |
| .4 to .55 | A soft light of the object's colour grows behind it |
| .55 | The object is there, a little too large, settling with .41/.5, turning once in 1 s |
| .7 | Ring and paper pieces fly out, gone by 1.6 s |
| .8 | Name, then the fact, then "2 of 6" |
| 1.2 | The button, which never moved, says "Put it on the shelf" |

- Do not flash the whole screen white. Light behind the object does the same work and
  is safe: WCAG allows at most three flashes a second, and Reduce Motion users should get none.
- The layout stays put from "locked" to "open". Only the object and words change.
- With Reduce Motion: cross-fade over .25 s, no ring, no turn.
- Let people skip it with a tap.

## Gifts and money

- The object shows the state: open envelope, sealed, on its way, received. Each state
  also has words, since "sealed" and "sent" look alike.
- Put the amount in the button: "Send $50". After it: "Sending", then "On its way".
  Do not say it arrived before it did.
- Things that hold a value (coins, notes) move into it before the number changes.
- One hue, and shades of it, for the whole flow. The object gives enough interest.

## Timings

| What | Value |
|---|---|
| Finger across the object | half a turn |
| Coasting after a flick | speed falls by e every .42 s, at most 3 turns a second |
| Turn to a set angle | response .5, damping 1 |
| Object arriving on the sheet | .41 / .7 |
| Backdrop dimming | .41 / 1 |
| Neighbour becoming the main one | .45 / .9 |
