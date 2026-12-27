# Skills

Agent skills for building polished apps with Claude.

| Skill | Description |
|---|---|
| [illustrated-motion-apps](plugins/illustrated-motion-apps/skills/illustrated-motion-apps/SKILL.md) | Illustrated, gesture-driven app screens with spring animation, checked frame by frame. Any framework |
| [wobbo-stickers](plugins/wobbo-stickers/skills/wobbo-stickers/SKILL.md) | Animated stickers and mascots for Flutter, drawn as text with [wobbo](https://pub.dev/packages/wobbo) |
| [mascot-onboarding](plugins/mascot-onboarding/skills/mascot-onboarding/SKILL.md) | First-run flows led by a character: what to ask, the words, permissions, account and paywall |
| [rendered-3d-objects](plugins/rendered-3d-objects/skills/rendered-3d-objects/SKILL.md) | 3D badges, rewards and products that turn under the finger, without a 3D engine |

## illustrated-motion-apps

<img src="docs/demo.gif" width="280" alt="The starter app: characters that are petted, flicked and fed, and a sheet that is dragged away">

The starter app that comes with the skill.

Use it to:

- design a new screen with original vector characters and springy interaction
- recreate an app or interaction from a video or screen recording, and compare it frame by frame
- find out why an existing animation feels stiff, slow or cheap, and fix it

It includes:

- a method, from the still picture to touch, choreography and checking
- an optional Flutter starter app with a spring engine, a drawing format, scripted touches and tests
- scripts that split a video into frames, measure its motion and compare it with your app
- reference notes on whole apps, use cases, a design system, motion, art, architecture and verification
- optional notes for Flutter and React Native

### Install

**Claude Code**

```
/plugin marketplace add cscoderr/skills
/plugin install illustrated-motion-apps@cscoderr
```

**Other agents that support `SKILL.md`**

Copy the folder [`plugins/illustrated-motion-apps/skills/illustrated-motion-apps`](plugins/illustrated-motion-apps/skills/illustrated-motion-apps) into the agent's skills folder.

### Use

Describe what you want. The skill loads by itself when it fits:

> Build a habit tracker screen with a little cactus that drinks when I flick a glass of water at it.

> This carousel feels stiff when I let go. Find out why and fix it.

> Recreate the interaction in recording.mp4 in SwiftUI.

### Requirements

- Flutter, only if you want the starter app
- macOS for the scripts, with ffmpeg and Python 3 (numpy, OpenCV) for studying videos, and Xcode for capturing from the iOS Simulator

The skill does not choose your framework or your components. It leaves that to the agent and your project: SwiftUI, Jetpack Compose, React Native, Flutter or web.

## wobbo-stickers

Teaches an agent to draw a character for the [wobbo](https://github.com/cscoderr/wobbo) package, look at it in every mood, fix it and put it in a Flutter app.

### Install

**Claude Code**

```
/plugin marketplace add cscoderr/skills
/plugin install wobbo-stickers@cscoderr
```

**Other agents that support `SKILL.md`**

Copy the folder [`plugins/wobbo-stickers/skills/wobbo-stickers`](plugins/wobbo-stickers/skills/wobbo-stickers) into the agent's skills folder.

### Use

> Make a cactus sticker that droops as its water runs out.

> Our empty inbox looks sad. Put someone friendly there.

### Requirements

- Flutter. Stickers that follow a number need wobbo 0.2.0 or later
- The [`wobbo` command](https://pub.dev/packages/wobbo_cli), which the agent uses to check and look at its drawing: `dart pub global activate wobbo_cli`

## mascot-onboarding

Plans, writes and builds the first minutes of an app as a talk with a character. It works for any framework. The optional Flutter example runs on the starter from `illustrated-motion-apps`.

```
/plugin install mascot-onboarding@cscoderr
```

> People drop off in our sign-up. Make it shorter and give it some character.

## rendered-3d-objects

Renders an object from 36 angles into one picture, and shows the angle that matches the finger, in any framework. A Flutter widget is included. Needs a C compiler and Python 3.

```
/plugin install rendered-3d-objects@cscoderr
```

> Make a gold medal for a ten-day streak that I can spin.

## Status

Early version. Please [open an issue](https://github.com/cscoderr/skills/issues) with your prompt and what went wrong.

## Contributing

- Commit messages follow [Conventional Commits](https://www.conventionalcommits.org).
- Raise `version` in the plugin's `plugin.json` with every change, and add it to [CHANGELOG.md](CHANGELOG.md). Installed copies only update when the version changes.
- Run `claude plugin validate .` before a pull request.

## License

[MIT](LICENSE)
