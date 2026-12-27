# The flow, screen by screen

Contents: stage and layout, each kind of step, moving between steps, reactions, sizes.

The patterns come from finished onboarding flows studied frame by frame. Where several
did the same, it says so; where only one did, it is marked *once*.

## Stage and layout

From top to bottom, the same on every step so that the thumb never searches:

| Part | Where | Size |
|---|---|---|
| Back, progress, Skip | under the status bar | 44 pt high targets; bars 6 pt high, 6 pt apart |
| Question | 24 pt below | 28 to 34 pt bold, at most 3 lines; one line of help at 16 to 17 |
| Character with the input | middle, takes the space that is left | character 30 to 40% of the height |
| Main button | 16 pt above the safe area | 56 pt high (56 to 62 in those studied), margins 20 to 25 |

On short screens the character shrinks first, never the text or the button.

Give each question its own flat background colour, and a separate one for screens that
show and do not ask. People then feel progress without reading the bar. Two to four
related colours, each checked for contrast.

## Kinds of steps

**Welcome.** The character is doing what the app does, with the real things of the app (coins, prices, books), so the page also says what kind of
app it is. A very large character should meet the background: the same colour at its lower edge, so that it grows out of the page and is not pasted on it. A title, one line, "Get started",
and "I already have an account". Terms in small but readable text.

**Try it.** One gesture of the real app: approve a card, swipe one, log one. The character
hints with a look. Accept any attempt, and answer with the real feedback of the app. This
is what Apple's guidelines ask for too: learn by doing, and keep onboarding optional.

**Number.** A ruler under a fixed pointer, huge digits, and the character showing the size
of it: small and narrow-eyed when low, large and wide when high (*once*, but the best
idea of all). The line below works out what it means: "30 minutes a day is 14 hours by
June". The button reacts to the range. Sensible start value, not zero. The dial needs a
one-step alternative for screen readers; see `Dial` in the starter.

**One of a few.** 2 to 5 cards, 56 to 104 pt high, 10 to 12 pt apart. Each says its
consequence: "Calm: about 20 minutes, done by October". Selecting does not move on by
itself; the button does, with the choice in it: "Start with Calm".

**How to get there.** After a goal, offer 3 or 4 ways to reach it, each with an amount and how
often: "Walk, 4 km, 5 days". One of them asks for nothing extra. The result above changes with each
choice, the character does what was chosen, and the time is called a guess. Suggest what fits an
earlier answer, and show the plan again inside the app, or do not ask. (From building Nom, a
calorie app; not from the flows studied. More in `whole-app.md` of `illustrated-motion-apps`.)

**Several of many.** Chips that wrap, 44 pt high. Chosen ones also gather in a group at
the top, "Your crew so far". No minimum unless the result needs it.

**Free text.** Real field, real keyboard, an example as hint. Words that were understood
light up and become chips under the field, which can be removed: "Spanish" "by June"
(*once*). Always allow sending text that was not understood.

**Choosing or making the character.** After the questions that shape the result, not before them. An app that
opens with dressing up a figure looks like a game; one that opens with "What is your goal?" says what it is
for. (From building Nom: goal and body, the daily number, then the character, then the account.)

**Passcode.** Usually the plainest page of an app, so give it the character: it looks away or covers its eyes while the digits go in, and the
dots are something of its own (rings on its clasp that turn gold). The keypad is a real one with 44 pt keys or more. Entering it a second time says "Once more". Wrong: the dots shake
once, and after several tries it says in words how long to wait. The same page opens the app later. (From building Satchi, a practice wallet.)

**Something only the user may keep** (secret words, a recovery code). Say first what it is and that nobody can give it back. Show it only after a tap, with "nobody is
looking". Then check it with two or three of the words, as something to do and not as a test: throwing the right ones into the purse. A demo makes up its own
words and never asks for real ones. (Same source.)

**Making it.** Only if there is work to do. Name each part as it is finished: "Your bedtime:
22:45". 2 to 4 s at most; if it takes less, show less. If it can fail, have a retry.

**Result.** Large card, made from the answers and using their words. Two buttons: the first
real action (wide) and "Look around" (narrow). The character is next to it, content.

## Moving between steps

- The character stays and travels to its next place while text and input change. All the
  flows studied do this, and it is the main reason they feel like one piece.
- Sequence: input leaves (.2 s), character moves (.45/.85), title, then input, then
  button text, each .05 to .07 s after the other. All usable within .5 s.
- Back plays the same thing the other way round.
- The button does not move or fade. Only its words change.
- An answer can travel: the chosen card shrinks into the bubble of the reply (.25 s), and
  the character answers .4 s later.
- One scene from the first page to the last beats a well-made page for each step. A sign-up that changed its picture on every step was sent back; the
  one in which the same character held, hid and filled the same card was kept.
- With Reduce Motion: fades of .2 s, and no travelling.

## Reactions

| When | The character |
|---|---|
| A question appears | Looks at the user, then at the input |
| A finger is on the dial | Follows it with its eyes; grows or shrinks |
| An answer is chosen | One small hop or nod, and a reply of up to 6 words |
| "Skip" or "Not now" | Nods. Never sad: that is pressure |
| A permission is given | Shows what it will do with it, once |
| The result | The one big moment: friends arrive, a jump, then calm |

Replies come from the answer, "Early bird, I see", not from a list of praise. More than
one exclamation mark in a flow is too many.

## Known mistakes in good flows

- Title Case In Every Sentence, which is slower to read.
- Grey help text at 2.5:1 to 3.7:1. Common, and unreadable outside.
- A drawn keyboard, which loses languages, dictation, paste and VoiceOver.
- An empty screen for a third of a second between steps.
- Asking the name first and never using it.
