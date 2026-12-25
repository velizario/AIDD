---
name: output
description: Choose how much Claude shows in this repo - "short" for only results, questions, decisions and problems, or "normal". A personal setting, not shared with the team.
argument-hint: "[short | normal]"
disable-model-invocation: true
---

Set how much is shown in this repo: $ARGUMENTS

The setting is personal, so it goes in `.claude/settings.local.json`, never in `.claude/settings.json` or `.aidd.json`. Keep everything else in that file. Create it if it is missing.

| Argument | Change in `.claude/settings.local.json` |
|---|---|
| `short` | Set `"outputStyle": "aidd:short"` (what you write) and `"viewMode": "focus"` (hides tool calls, file changes and thinking) |
| `normal` | Remove both keys, if they have the values above. If I had set other values, leave them and say so |
| none | Change nothing. Say which one is on, and how to switch |

Then check with `git status` that the file isn't staged or tracked. If git lists it as untracked, offer to add it to `.gitignore`.

Tell me in at most five lines:

- The shorter messages start with my next message. The quieter view starts with the next session; `/focus` switches it at once and also back, whenever I want to see the details.
- The quieter view needs the terminal's fullscreen view (`/tui fullscreen`). In VS Code it is the extension's own setting `focusView`. Where it isn't available, only the messages get shorter.
