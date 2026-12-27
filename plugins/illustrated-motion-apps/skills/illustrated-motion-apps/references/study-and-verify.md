# Study a video, then prove the match

Contents: set up, find the screen, study, measure motion, replay, compare,
measure, traps, showing the finished app.

Needs ffmpeg and Python with `opencv-python` and `numpy`. Keep the study folder
outside the project.

## Set up

```
scripts/frames.sh video.mp4 study      # study/ref/0000.jpg ...
```

Refer to everything by frame number from here on. If the video is not 60 fps,
convert when writing the demo script, which counts 60ths of a second.

## Find the screen

`study/geo.json` says where the phone's screen lies in the picture:
`{"x": X, "y": Y, "k": K}` puts design point (px, py) at pixel
(X + px*K, Y + py*K). Find two things of known place, far apart: the edges of the
screen (0 and 402 for an iPhone 17 Pro size), or a line of text in the system font
at a known size. Get K from their distance and then X and Y. Check with a sheet of
a static frame: status bar, tab bar and margins should fall on whole, sensible
numbers. An error in K looks like a layout error that grows across the screen.

If the recording moves or is filmed at an angle, straighten it first.

## Study

1. Whole video, coarse: `scripts/sheet.py study all.png 10 .4 0,0,402,874
   0:2394:30`. Write a list: screen, touch, what changes, frames from and to.
2. Each transition, every 2 to 4 frames, larger.
3. Each moving element, every frame, cropped tight. This is where delays,
   overshoot, order of layers and squash show themselves.

Look closely enough to describe before building: "the tag starts 4 frames after
the hat, passes full size by 10%, and is in front of it". Note what is never
shown; it will have to be invented and reported.

## Measure motion

Do not guess a spring; measure it. Write the position or size of the element in
each frame into a file as `frame value`, then:

```
scripts/fit_spring.py values.txt
```

Track with template matching, or the bounding box of a colour, or the row where
brightness changes; a dozen points read by eye from a large sheet also work. For
thrown things start at the frame the finger lifted. Under 2% error is a real
match. If it does not fit, it is a delay, two springs in a row, or a finger still
holding on.

## Replay the same touches

In a script of touches (`lib/script.dart` in the Flutter starter) write each one as (frame, x, y), frames as in the video.
Work out positions from what the content does, as it follows the finger exactly.
The release speed decides the rest: match the last 3 or 4 points with most care.

## Compare the same frames

```
scripts/capture.sh ~/dev/my_app study 0:2394:30 [udid]
scripts/sheet.py study cmp.png 8 .5 0,0,402,874 0:600:30
```

Video on top, app below. Go through the whole sheet after each change: fixing one
place often breaks another. Then go close where they differ, in steps of 1 to 3
frames. Compare timing by which frame something first appears, peaks and rests.

## Measure what is still

List the elements in `elements.txt`, `name|frame|x,y,w,h|spread`, with `t:` in
front of text, and run `scripts/align.py study elements.txt`. Reasonable goals:
text within .5 pt, layout within 1 pt, motion within 1 to 2 frames.

A line with a low `cc` has not been measured, whatever its dx says: the content
differs, or the box is mostly empty. Read the direction from the signs: positive
dx means the app is too far right.

## Changing code, not looks

When splitting or renaming, the picture must not change, and that can be proved:

1. **Before**, render every page and state to PNG, on a small phone with large text too.
2. Change the code, render again, and compare the pixels. Anything that differs gets looked at.
   In one such change 22 of 26 sheets were the same, and the other 4 showed two real faults.
3. **Compare all texts** before and after (every string literal, with the `${...}` parts cut out). A
   screen reader label is not in any picture: a search and replace had turned one into "scale.grams".
4. Run the tests; they find the missing touch area.

Each of the four found something that the other three did not. Give checks that run at the same
time their own copy of the project, or they delete each other's files.

## Traps

- **Comparing old frames.** `capture.sh` moves earlier frames aside and stops if
  the build fails, because an afternoon can go into tuning against a stale build.
  Do not work around it.
- **Tuning by eye what can be measured.** Two or three wrong turns cost more than
  measuring once.
- **Fixing coordinates one by one** when they are all off alike: check geo.json.
- **Good ends, broken middle.** Two scenes that each look right can still leave an
  empty frame or two between them. Look at every cut 3 frames apart.
- **Boxes or missing signs in test pictures.** Tests load no system fonts, and iOS
  themes ask for one. Load a font under that name, and check signs such as ● and →.
- **A picture from the last run.** If the render fails, the old file is still there and looks fine.
  Compare file times, or delete it first.
- **Averages hide errors.** Report how many elements pass and name those that fail.
- **Colours from video** are shifted by compression. Sample flat areas over
  several frames, then prefer the likely system colour.
- **Replay proves only the replay.** Test by hand afterwards, for everything the
  video does not show.

- **Only tidy example data.** Six habits, half of them done, looked right in every picture. The owner added a seventh
  and finished them all, and the card looked odd at once. Draw the finished, the empty and the overfull day too.
- **Text that fits in one font.** A line that just fits can wrap with another font, a longer month or larger text, and
  push down what is below it. Test that the thing under the finger stays where it is.
- **Two checks on one picture.** Look at every page together on one sheet as well as each alone; only the sheet shows that a page is plain or
  that two are the same.
- **A press that lands on something else.** A row under the tab bar opened the wrong tab, and an invisible bar took the taps of a button.
  Before a scripted press, ask what is on top at that point.
- **Waiting a fixed time on a device.** A slow build makes it fail for no reason. Wait until the thing is there,
  with a limit.
- **Someone else's data on the device.** The owner may be using the app while you work. Test on a simulator of its
  own, copy the saved data before you update theirs, and compare it afterwards. If something is gone, read the
  device log before blaming the code or the user.

## Showing the finished app

To show an app as a piece of work, film it in use: one phone on a plain grey ground, one session without a cut,
no headlines and no music. The strongest recordings studied do it this way (number 16 in the index).

- Let a script touch the real app and draw every frame. Find targets by their touch id, and **stop with an
  error when one is not there**, or the film quietly shows nothing happening.
- Go through it as a new user would: first screen, questions with their dials, typing, then each page once.
- Play it 1.2 to 1.3 times quicker by stepping the clock further each frame. Springs keep their shape.
- Touches are a pale grey dot, shown only while the finger is down.
- **Sound: one recorded button click, very quiet, or none.** Put it on the touches and nowhere else. Chimes, coins and whooshes made a wallet
  sound "like a game app"; taps, buzzes and thumps made from sums were called worse. You cannot hear it: offer two or three real clicks and
  let the owner choose.
- **Take it twice** and compare all frames. With a clock of your own both are the same, so a frame that differs is a fault. One film had a
  piece of another page in a single frame, which looking at pictures of it had missed.
- For posting, cut a second film of about 30 s that **opens on the best moment**, not on the sign-up. Feeds play without sound, so the
  text of the post says what the app is.
- Draw a status bar whose colour follows the page behind it.

The `product-demo-film` skill has a recorder that does all of this for a web build, if it is installed.
