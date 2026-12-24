---
tags: [skill-creator]
max_turns: 80
timeout_seconds: 2400
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

the card carousel in my flutter app feels cheap. when i flick it, it ignores how hard i flicked, and if i touch it while its moving it jumps back to the start of the animation. cards.dart uses an AnimationController with Curves.easeInOut that i restart from 0 on every onHorizontalDragEnd. explain whats wrong and write me a fixed version of cards.dart, 300 wide cards, 5 of them
