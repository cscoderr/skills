# Study a video, then prove the match

Contents: set up, find the screen, study, measure motion, replay, compare,
measure, traps.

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

In `lib/script.dart` write each touch as (frame, x, y), frames as in the video.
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
- **Averages hide errors.** Report how many elements pass and name those that fail.
- **Colours from video** are shifted by compression. Sample flat areas over
  several frames, then prefer the likely system colour.
- **Replay proves only the replay.** Test by hand afterwards, for everything the
  video does not show.
