# Use cases

A whole app is more than one of these: how they are put together is in `whole-app.md`.

Contents: how to choose, data as a body, a collection, hold and physics, learning game,
chat that does things, money and approval, reward, navigation and empty screens, numbers.

Each one: when, how it is built, numbers, what goes wrong. **m** marks values measured in a
finished app. Colours, sizes and parts are in `design-system.md`; springs in `motion.md`.

| The app is about | Take |
|---|---|
| One number that should go up or down: water, sleep, savings, posture | Data as a body |
| Many things to own, look through or finish | A collection |
| One act that deserves weight: making, sealing, ending the day | Hold and physics |
| Right and wrong answers | Learning game |
| Advice that leads to action | Chat that does things |
| Sending, approving, paying | Money and approval |
| Finishing something for the first time | Reward |
| Distance, steps, time spent | Walking a world |
| Several rare features under one roof | Tiles first; a house only in an app that is meant as a world |

One of these is the main idea of an app. A second may support it. Three compete.

In a tool (food, money, health) the idea lives **inside** a normal page: one card, one gauge, one response.
Filling pages with it turned a calorie app into something people took for a game. See "A tool, not a game" in
`whole-app.md`.

## Data as a body

The value changes the character's shape, not only its face: cheeks fill with savings, a
neck grows with hours, a moon waxes with sleep.

- Pick the body part that already means the thing. If you have to explain it, choose another.
- **The number is always there too**, large, close to the part it describes. The best
  versions let it ride on the edge of the level.
- Draw the shape as a function `body(p, value)` that is right at 0, 1 and everything
  between, and let one spring drive both the shape and the number.
- A mood for each range, changed under a blink. Low is sleepy or thirsty, never dying.
- Logging: the thing flies to the body (.36 to .5 s), the mouth opens **during** the flight,
  and the number turns in the frame it arrives m. Then a reaction, .3 s.
- Small versions of the character as chart bars. Today's is full colour, the rest quiet.
- The words of the bubble change by cause: "I am thirsty", then "Ah, better".

Wrong: spending or deleting by a tap on the character, without undo. A shape that is only
drawn for the middle values. Guilt.

## A calendar as a map

Many days at once, as squares that get darker the more was done.

- **Only a full day gets the full colour.** Ready-made charts often round up, and five of six then looks done.
- "Nothing planned" is not "nothing done": show it differently, or a free Sunday looks like a failure.
- On the first page it must not push the number and the list down. Show one row of seven days, and let a tap on
  the date open five weeks. Build it as one sheet of rows behind a window that grows; closed, the window shows
  the row of the chosen day. Seven days that end today keep each weekday in its column.
- **Nothing above it may change height when a day is chosen**, or the map moves away under the finger.
- Squares of about 15 pt are for looking and sliding over; days that are tapped need about 44 pt.
- Keep the shades between empty and full pale. They carry a number, and the full days have to stand out.
- Each day can be a small face: asleep, awake, glad. Never sad for a missed day. They stay still, so the clock sleeps.
- A screen reader gets the date and "4 of 6 done", not a colour.

## A collection

Things are objects in a space, not rows, and there is still a list.

- The chosen one faces the front; the others turn away or show their spine, tilt about 4
  degrees m, and get smaller.
- Let a flick pass several. A caption fades while things move and returns at rest m: names
  that rush by cannot be read.
- Several arrangements of the **same** items (shelf, grid, ring) with one button: each
  item keeps its identity and flies to its new place, 2 frames apart m, and the chosen one
  stays chosen. Two arrangements that answer different questions are worth more than four.
- Always: previous and next buttons or a dial, a "3 of 12", and a plain searchable list for
  more than about 20.
- Opening: the object itself grows into the header (.27 to .4 s m). Fade its small text out
  **before** the large text fades in; two copies of a title on top of each other was a fault
  in one reference.
- Not yet owned: outline or grey, asleep, with what opens it in words.

Turning objects in 3D: the `rendered-3d-objects` skill.

## Hold and physics

- Holding suits things that end something or make something: 1 to 1.4 s for a stamp, up to 2.6 s
  for making m. Longer is annoying the third time.
- The **scene** shows the progress, the button only repeats it: the blender fills, the room
  gets dark. Haptic ticks get closer; at the end one heavier.
- Words: before "Hold to blend", during "Keep holding". Letting go drains in .3 s without
  a message.
- `Hold` in the starter does the timing, the drain and the double tap for screen readers.
  Offer a tap as well if the screen is used every day.
- A limit is said in advance: "1 in. Room for 3 more". A button that cannot work yet says
  why: "Pick a fruit first".
- Loose objects (rain, coins, fruit): circles against circles and walls, 3 passes a step, up to
  about 40, sleeping when slow. Drive it through `clock.run`, which ends when they sleep. Reduce
  Motion: they are simply there.
- **A pile has to come to rest once, and stay.** In a first version coins paused and fell on up to a second later, which people
  saw as a fault. The cure: small steps of equal length (about 5.6 ms) however late the frame; push a thing that stands on the very top of another
  one off to a side; after each step cut its speed to how far it really moved; damp what is held from both sides; and when nothing was fast for 8
  frames, stop working it out until a finger or a tilt wakes it. Test it with many random piles: each lands in one go, within 2 s.
- Falling things must not cross the title. Fade them in below it.
- The result goes somewhere visible: it flies to its tab and the tab shows it.

Wrong: .4 s of empty screen between the scene and the result, seen in a reference; keep the
old scene until the new one is painted.

## Learning game

- The character looks at the option under the finger, crouches (.1 to .15 s), acts.
- **Wrong is a joke, not a penalty**: it chews, shakes its head, spits it back, and the option
  returns to its place, ready again. No red, no lost heart, no sound of failure. Say it in
  words too: "Not this one".
- Right: glow, one big movement, and the answer goes to its place in the word or sum. The
  completed whole stays 2 to 3 s m with one word of praise, then goes on by a tap or by itself.
- Wrong options stay where they are, dimmed, after the right one.
- Every option is a button with its content as the label; correct and wrong are announced.

## Chat that does things

An answer is a card that can be used, not a paragraph.

1. Suggestions first: 2 or 3 chips. The tapped chip **travels** and becomes the user's bubble
   (.27 s m).
2. Dots appear .3 s later and turn into the answer: the same bubble grows m.
3. The card grows its content once. It can be touched: drag along the chart, and it returns
   to the newest value when let go.
4. A row under it offers the next action: "3 you never open. Review". It opens into a sheet
   (.4 s m) whose rows were already in the row.
5. The action completes row by row, and the button ends as "All cancelled".
6. The result in terms of the user: "$61 a month, $732 a year", and the **first card
   changes** to match.

What moves money or deletes needs its own button with the amount. What a model wrote is
marked as such, and can be corrected. The list keeps its place if the user scrolled up.

## Money and approval

- The amount is in the button: "Send $50". Currency and decimals smaller, 40 to 45% m.
- Say only what is true: "Sending", "On its way", "Mia has it". An approval by someone else is
  `Slid.waiting`, "Asking Dad", until the answer comes, also after a restart.
- Order for sending: **who**, then what and how much, then the check, then the gesture. The person first makes the later choices smaller.
- The check says in words what will happen and what looks wrong. What belongs on it: "Money and trust" in `whole-app.md`.
- The page after it is a place, not a receipt: see "Something on its way" in `motion.md`. The receipt is one tap further.
- What is still on its way stands on top of the history, with the time left, until it is there.
- Sliding suits things that are hard to undo; a tap suits the rest.
- Coins arrive first, then the number turns. The new line appears on top of the list.
- Colours: one hue. Green and red only with a sign or a word: "+ $3", "- $3".
- Failure is a state as well: money back where it was, reason, "Try again".

## Reward

- For something real, done for the first time or at a mark set in advance. Not for opening
  the app.
- The layout and the button stay where they are; only the thing and the words change.
- Lean in, meet at .4 s, light, the object, paper pieces, done by 1.6 s. The button
  goes on: "Put it on the shelf". Full table in `rendered-3d-objects`, `screens.md`.
- "2 of 6" gives the next goal without another screen.
- Never a white flash over the whole screen. With Reduce Motion, a fade.

## Walking a world

Built in the example app; not measured in others.

- A round planet that turns under the character: distance has no end, and a swipe is a step. The drawn
  scenery is at fixed angles, so turning back shows the same tree.
- One unit from start to end: kilometres in the counter, on the flags and in the reward. Steps are a
  small second line, since they are worked out (about 1,300 a km).
- Flags at whole kilometres with the number on them, coins on the way up to each.
- Confirm once ("I walked 2.4 km"), with undo. Swiping **enters** a distance; a real app reads the
  sensor and lets the planet turn by itself. Say which one was built.
- New worlds to buy change sky, ground and scenery together.

Wrong: a grey button with the instruction on it; coins for steps in one place and kilometres in another.

## A house

Built once and taken out again: it needed explaining, and three tiles did the same work. Right for an app that
*is* a place, such as a pet or a children's app.

- A house cut open, 2 by 2. Each room is a door to a page, and shows what is going on in it: the moon in the
  window during a fast, the hats that are owned.
- The character stands in the room used last, and **goes to** the one that is tapped; the page
  opens as it gets there (.42 s).
- Labels name the purpose, with a live second line. The room names alone were not understood.
- At most 4 rooms on a phone, 6 with scrolling. For daily things use a tab.

## Navigation and empty screens

- 3 to 5 places with names; or 2 and a round plus between them if adding is the main act.
- A sheet for one thing about this place; a new screen for another place. Inside a sheet, one
  level deeper keeps the hero and exchanges the rest; back left, close right.
- Something from the top (messages) opens from its bell and shrinks to its empty state when all
  is cleared: rows leave .04 s apart, then the sheet gets shorter.
- An empty screen says what will be here and how it gets here: "Your first night appears here
  tomorrow morning".

## Numbers

- `Digits` for totals: the wheels turn only where the digit changed. .5 s; a change of over
  about 12 per place is shortened.
- Ruler for choosing (`Dial`), stepper for corrections, slider for what is roughly right.
- One change, everything follows at once: number, bars, sentence below, words of the button.
- Charts: grow once from the base, .03 to .05 s apart; the chosen bar full colour with its value
  written; a tap or a drag chooses. A text version for screen readers: "Monday, 7 hours 10".
- A number without a comparison says little: "40 minutes more than last week".
