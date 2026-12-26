# Asking for permission, data, an account and money

Contents: permissions, consent for AI, account, payment, store rules, checking.

Rules of stores change. What is marked **(rule)** was looked up in Apple's and Google's
public pages in December 2026. Read the current text before a release; this is not legal
advice.

## Permissions

The system asks once, for practical purposes. A no is hard to undo, so ask only when a yes
is likely: after an answer that makes it useful.

1. Your own screen first, only if the reason is not obvious: what for, how often, with a
   picture of the real result, such as the notification as it will look.
2. "Remind me at 22:30" opens the system's question. "Not now" goes on.
3. After a no: go on without comment. Keep the feature visible in settings, with a line
   that leads to the system's settings.

- Offer another way to the same end: "Type a city" next to location. The result has to
  work without the permission.
- One permission per screen, and at most two in a flow. Contacts, photos and camera almost
  never belong here.
- Apple's guidelines: ask during onboarding only if the app needs it to work, and otherwise
  at first use. A bedtime app may ask for notifications here; a recipe app should not.
- Android 13 and later need permission for notifications as well. Google suggests letting
  people get to know the app before asking.
- Do not copy the look of the system's dialog, and do not call your button "Allow" if it
  does not give the permission.

## Consent for AI and other companies

If what people enter goes to another company's model, say so before the first time:

> **Your answers write your plan**
> We send: your goal, your days, the city.
> To: *name of the company*, which writes the text.
> Not sent: your name and email.
> [Agree and write my plan] [Do it without AI]

**(rule)** Apple asks for clear disclosure of where personal data goes, other companies' AI
included, and for explicit permission first (App Review 5.1.2). A line in the privacy
policy is not enough. The list has to match what the code sends: read the code.

## Account

- Ask when there is something to keep: "Keep your plan safe". Next to the plan.
- Offer "Later" if the app can work on one device. Apple's guidelines advise against a
  forced sign-in before people have had any use of the app.
- Sign in with Apple, Google, or email; the platform's own first. Real buttons of these
  companies, not restyled ones.
- People must be able to delete the account inside the app. Both stores ask for it.

## Payment

Only after the result can be seen. The paywall then sells something the user already has.

What has to be on the screen **(rule, both stores)**:

- the name of the plan, how long a period is, what is included
- the full amount that is billed, and how often, as the most prominent price. "$8 a month"
  may stand beside "$96 a year", smaller
- for a trial: its length, when it ends, what is charged then
- how to cancel
- Restore purchases, Terms, Privacy

What makes it honest and still sell:

| Do | Do not |
|---|---|
| Close button at once, 44 pt, visible | Close that appears after 5 seconds |
| "Free for 7 days, then $96 a year. Cancel any time" next to the button | Terms only in grey at the bottom |
| "We remind you on day 5", if you really do | A trial with silent renewal |
| Yearly chosen beforehand, monthly equally readable | Hidden monthly plan |
| 3 or 4 benefits, in terms of this user's result | A table of 12 ticks |
| "Continue with the free version" | "No, I do not care about my sleep" |

Prices come from the store at run time, in its currency. If they cannot be loaded, say so
and let the user go on; never show an amount written into the code.

The character may be on the paywall, calm. It is not sad when the user closes it.

## Before release, the owner confirms

- [ ] the list of what is sent, and to whom
- [ ] texts of terms and privacy, with links that open
- [ ] prices and trial in both stores
- [ ] age: if children use the app, the rules for them apply, and most of this page changes
