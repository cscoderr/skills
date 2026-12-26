---
name: mascot-onboarding
description: Design, write and build the first-run flow of a mobile app as a short conversation with a character - welcome, a thing to try, questions with playful inputs, permission requests, AI consent, account, paywall and the first result. Covers order, copy, screen layout, motion, store rules and accessibility, in any framework, with an optional Flutter example. Use whenever someone wants onboarding, a welcome or sign-up flow, a goal picker, a quiz that personalises an app, a paywall or trial screen, or a notification or location prompt; or says people drop off in onboarding, that it is boring, too long or looks like a form, even if they never mention a mascot.
---

# Mascot onboarding

Good onboarding is a conversation in which the user gets something before they are
asked for much. A character makes that natural: it asks, it reacts to the answer, and
it is still there on the last screen, so that the answers clearly led somewhere.

The character does not make a long form short. Cut first, then make it charming.

## Start with four answers

Find these in the app or the request. **Ask the owner, in one go, about what cannot be found**; do not guess about
account, payment, or personal questions such as weight, age or gender. Offer choices with your recommendation
first, and say which defaults you took for the rest.

1. **The first result**: what does the user hold at the end, made from their answers? A
   plan, a first card, a filled home screen. If there is none, there is no reason to ask
   questions: write one welcome screen and stop.
2. **What must be known** to make it. Each question has to change something the user
   will see. Anything else goes to settings, or is asked when it first matters.
3. **What the system must allow** (notifications, location, camera), and which of these
   the first result needs. The rest waits for the moment of use.
4. **Account and payment**: are they needed at all, and at which point do they have value?

Then write the flow as a table and show it before building:

| Step | Character | Asks or shows | Answer changes | Button says |
|---|---|---|---|---|

## The order that works

1. **Hook**: one sentence of what this does, with the character doing it. "Log in" is
   there for people who come back.
2. **Try it**: one real interaction of the app, with sample content, before any question.
3. **Questions**, 3 to 5, easiest first. Each uses the answer before it.
4. **Permission**, right after the answer that makes it useful.
5. **Making it**: honest work, short, showing what was made from which answer.
6. **The result**: a concrete card, with the first real action on it.
7. **Account**, if needed to keep it, and **payment**, if there is a paid plan. Both after
   the result is visible, and both can be passed.

Aim for 5 to 8 steps and under 90 seconds. One of the flows studied for this skill has
about 25 steps; it is charming, and still too long for most apps. Go over 8 only for a
product where people expect an intake, such as health or matching, and say why.

Details, with what to do on each screen: `references/flow.md`. Words:
`references/words.md`. Permissions, consent, account, payment: `references/asking.md`.

## Build

- **You choose** the framework and its components: those of the project, or what the user wants. The flow, the words
  and the rules are the same in all of them.
- Keep this shape of state anywhere: a list of steps, one `answers` object, and views that read from it.
- Optional example: `assets/onboarding.dart`, a complete flow in Flutter with a character, a dial, choices, a
  permission step and a result. It runs on the starter of the `illustrated-motion-apps` skill. In another framework
  read it for the behaviour, not for the code.
- Keep **one character on one stage** for the whole flow, and move it between steps. Do
  not put a new picture on every page: that is a slideshow.
- Text the user types belongs in a real text field, never on a drawn keyboard.
- **Save after every step.** Someone who leaves at step 4 returns to step 4.

## Rules

- One question per screen, and one main button, always in the same place.
- The button is the user's reply: "That is all I have", "Sounds good". See `words.md`.
- Until a needed answer is given, the button is quiet and says what is missing. It stays
  readable: at least 4.5:1.
- Back works on every step and keeps the answers. Android's own Back does the same.
- "Skip" exists on every step the result can do without, and skipping still ends in a
  usable result with a sensible default.
- Selected looks different in **two** ways: colour and a tick, or fill and outline.
- Show progress if there are more than 3 steps. Never let it go backwards or stall.
- Characters react to answers, not to time. Nothing essential is said only by a face.
- No fake waiting, no invented numbers of users, no made-up reviews, no countdowns.
- Sentence case. Grey text at 4.5:1. Titles 28 to 34 pt, at most three lines.

## Check

- [ ] Go through it answering nothing but what is required. Is the result still good?
- [ ] Go through it saying no to every permission and offer. Does the app work?
- [ ] Leave in the middle, kill the app, open it. Are you where you were?
- [ ] Change the first answer from the third step. Is everything after it still right?
- [ ] Smallest phone, largest text (200%), Reduce Motion, VoiceOver through one full run.
- [ ] Time it. Read every button label alone: does it say what happens?
- [ ] Every number shown is worked out from the answers, and is correct.
- [ ] Prices and trial terms match the store, in the user's currency.

In the report, list the steps, what was left out of the flow and where it went, and which
store or privacy points the owner still has to confirm.
