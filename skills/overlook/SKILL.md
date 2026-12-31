---
name: overlook
description: >-
  Open the project's wiki as a map in the browser: every feature, service,
  outside system and other project, what relies on what, and the docs behind each
  one. Use when the user says "show the overlook", "open the overlook", "show the
  map", "how does everything connect" or asks to see the wiki's connections as a
  picture. Do not use for writing wiki pages or recording connections (use
  write-wiki), or for drawing one diagram.
allowed-tools: Bash(sh "${CLAUDE_SKILL_DIR}/build.sh" *)
---

# Overlook

Run this first, from the user's project, without announcing it. The script sits beside this file:

```sh
sh "${CLAUDE_SKILL_DIR}/build.sh" --open
```

Then answer by what it printed. Add nothing else: no summary, path, tips or next steps.

| It printed | You reply |
|---|---|
| Nothing | Nothing. The map is open in the browser. If you must write something, write only "Opened." |
| `wiki behind: N` | "The wiki is N commits behind. Update it first, or open it as it is?" |
| `progress behind: N` | "Progress is N commits behind. Update it first, or open it as it is?" |
| Both | "The wiki is N commits behind and progress M. Update them first, or open it as it is?" |
| `behind: unknown` for either | The same question, with "out of date" instead of the number |
| `No wiki here…` | "There's no wiki yet. Create one?" |
| Anything else | That message, in a few words |

When they answer:

- **Update:** use write-wiki ("update the wiki"), track-progress ("update progress"), or both, for
  what was behind. Follow their rules, including approval. When they're done, run
  `sh "${CLAUDE_SKILL_DIR}/build.sh" --open-anyway`.
- **Open it as it is:** run `sh "${CLAUDE_SKILL_DIR}/build.sh" --open-anyway` and reply as for "Nothing".
- **Create one:** use write-wiki.

## Rules

- The script writes only `overlook.html`, in the wiki folder. Never edit that file, write anything
  else, commit or push.
- If the wiki is in an unusual place, add its folder as the last argument.
- Never open another project to find out more about it.
