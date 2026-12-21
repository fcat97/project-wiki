# project-wiki

*A wiki of your project that new teammates can actually read.*

Joining a project usually means weeks of asking "what does this do?" and "where
is that in the code?". **project-wiki** is a skill for AI coding assistants
(Claude Code, Codex and Gemini CLI) that reads your codebase and its existing
docs and writes a **plain-language wiki of every feature**, for new developers
and product managers alike.

It describes what the product does, how users move through it, and where each
feature lives in the code. It does this with diagrams and screen sketches
rather than pasted code. The wiki is tied to a git commit, so when the code
changes, one sentence updates just the pages that are affected.

## Quick start

1. **Install** (Claude Code):

   ```
   /plugin marketplace add fcat97/project-wiki
   /plugin install project-wiki@project-wiki
   ```

   Then run `/reload-plugins` or restart Claude Code.

2. **Open your project** in Claude Code and say:

   > document this project as a wiki

3. **Review the outline** it shows you: the areas, features and services it
   found. Rename, merge or drop anything, then approve.

4. **Read the result** in `docs/wiki/README.md`, then commit it. The skill
   never commits for you.

Later, when the code has moved on, say **update the wiki**.

## What you get

Every feature gets its own page:

- **A brief.** What the feature does and why, in a few sentences anyone can
  follow.
- **The user's journey.** The steps a person takes, usually as a diagram.
- **Screens and deeplinks** (apps and websites). Simple wireframe sketches of
  the main screens, plus the links that open them.
- **Request flow** (backends). What happens from the moment a request arrives
  until the response goes out, including what happens when it fails.
- **Business rules.** Limits, deadlines and edge cases, in plain words.
- **Where it lives.** The main classes and folders, so a developer knows where
  to start reading.
- **Open questions.** Things the code doesn't explain, and guesses marked
  *(unconfirmed)*.

Projects made of several services also get a **service map** and one page per
service, covering what it does, what it calls and what calls it.

```
docs/wiki/
  README.md                     home: summary, feature map, service map, commit stamp
  features/<area>/<feature>.md  one page per feature
  services/<service>.md         one page per service (multi-service projects)
  glossary.md                   every product term, explained once
  CHANGELOG.md                  what changed in each update, in product terms
  assets/wireframes/*.svg       screen sketches
  wiki.yaml                     the feature map that makes updates work
```

👉 **See a complete example:** [examples/tiffin-wiki](examples/tiffin-wiki/README.md),
a wiki for a made-up office lunch-ordering app.

## Things you can say

| Say | What happens |
|---|---|
| **document this project as a wiki** | Surveys the code and docs, shows you an outline, and writes the wiki once you approve it. |
| **update the wiki** | Finds what changed since the wiki's commit, shows you a plan, and rewrites only the affected sections. |
| **update the wiki for checkout** | Re-checks one feature against the current code. |
| **elaborate `checkout.saved-cards`** | Writes a deeper version of that one section, after showing you a preview. |
| **update progress** | Updates `progress.md`: what's done, in flight, waiting on you and next, plus decisions from this conversation. |
| **what's next** | Answers from `progress.md` without changing anything. |

You can also call the skills by name: `/project-wiki:write-wiki` and
`/project-wiki:track-progress` in Claude Code, or `$write-wiki` and
`$track-progress` in Codex.

**Section IDs.** Every heading ends with a short ID, such as
`place-order.rules.cancellation`. IDs never change, so you can copy one from
the page and ask for that section to be expanded.

## Track progress

On a big project it's easy to lose track of what's done, what's next, and why a
feature exists at all. The **track-progress** skill keeps one file,
`docs/wiki/progress.md`, a tree of features, tasks and subtasks. Each line has:

- a status;
- a one-line "what it's for";
- links to the design, plan and wiki page;
- the decisions that shaped it, including ones made in your chat with the
  assistant.

```
## Next up
- 🟡 Delay alerts: push a notice when an order runs late → [wiki](…)
- 👤 Ask the kitchen team to approve the 10:30 menu cut-off → [rules](…)

## Tree
- **Ordering**
  - 🟡 **Track an order** `order-tracking` — lets someone see where their lunch is without phoning the kitchen
    - 🟡 Delay alerts · Plan 2 Task 3
      - 💡 2026-12-10 — alert only after 10 minutes late · why: early alerts were noise · chat 2026-12-10
```

See the full example: [examples/tiffin-wiki/progress.md](examples/tiffin-wiki/progress.md).

- **Say "update progress"** after a merge, after finishing a plan, or before
  a long conversation gets summarised.
- **Say "what's next"** to get an answer from the file without changing it.
- **It writes without asking.** Review the change with `git diff`, then
  commit. It never commits for you.
- **Your edits stay.** It changes statuses and adds new items. It never
  rewrites your wording or deletes anything. End a line with `(pinned)` to
  lock its status.

### Reminders (Claude Code only)

The plugin includes a small hook. When the file looks out of date, it shows
you one line. **It never runs the update itself**, because running it
automatically would re-read the conversation and use up your context. The
messages are:

- `📋 Progress may be stale: 3 commit(s) and 1 doc(s) changed since it was last updated. Say "update progress" when ready.`
- `📋 Progress may be stale: it was tracked on another history. Say "update progress" when ready.`
- `📋 This conversation is getting long. Decisions made here may not be in progress.md yet. Say "update progress" before it gets summarised.`
- `📋 progress.md isn't updated. Say "update progress", or run /compact again to skip.`

The last one appears once per session, when you type `/compact` while the
file is stale. Run `/compact` again to go ahead. Automatic summaries are
never stopped. Before any summary, the hook also asks the summary to keep
decisions word for word.

A repository without `progress.md` never gets reminders. The same state is
never reminded twice.

**Settings,** in the `env` block of Claude Code's `settings.json`:

- `PROJECT_WIKI_REMINDERS=off` turns reminders off.
- `PROJECT_WIKI_CONTEXT_TOKENS=150000` changes when a conversation counts as
  long. The value is a number of tokens.

Codex and Gemini have no hooks, so you get no reminders there. Say the phrase
yourself.

## Install

| Assistant | How |
|---|---|
| **Claude Code** | `/plugin marketplace add fcat97/project-wiki`, then `/plugin install project-wiki@project-wiki`. See [docs/install-claude.md](docs/install-claude.md). |
| **Codex CLI** | Clone this repo and link `skills/write-wiki` and `skills/track-progress` into `~/.agents/skills/`. See [docs/install-codex.md](docs/install-codex.md). |
| **Gemini CLI** | `gemini extensions install https://github.com/fcat97/project-wiki`. This hasn't been tested yet; see [docs/install-gemini.md](docs/install-gemini.md). |

**Trying a local copy in Claude Code** (for example, while editing the skill):

```bash
claude --plugin-dir /path/to/project-wiki
```

## Before you run it

- **Your project must be a git repository with at least one commit.** The
  wiki records the commit it describes. If you have uncommitted changes, the
  skill documents the last commit and ignores them.
- **Large projects take a while.** A small app takes a few minutes. A large
  repository with dozens of features can take much longer and use a lot of
  your plan's usage: in testing, a 30-feature project cost about US$56 at API
  prices. Start with the summary level, which is the default, and elaborate
  only the sections you need.
- **Nothing is written until you approve.** You always see an outline, an
  update plan or a preview first.

## Viewing the wiki

The wiki is plain Markdown with Mermaid diagrams and SVG images, so there is
nothing to build:

- **GitHub and GitLab** show everything, diagrams included, right in the
  browser.
- **Obsidian:** open the wiki folder, or your whole repo, as a vault.
- **VS Code:** the built-in Markdown preview shows pages and wireframes. For
  the diagrams, add a Mermaid preview extension.

## Your edits are safe

- **Team notes are yours.** Anything under a `## Team notes` heading at the
  end of a page is never changed.
- **Other hand edits** are kept unless the code behind them changes. When the
  code has changed, the code wins, and your old text is quoted in the update
  report so nothing is silently lost.

More on page layout, IDs and updates: [docs/wiki-format.md](docs/wiki-format.md).

## What it won't do

- **Paste code into the wiki.** Class and file names appear as pointers. A
  short excerpt appears only when a reader truly can't follow without one.
- **Copy secrets.** API keys, tokens, passwords and connection strings are
  never written to the wiki.
- **Pass off a guess as fact.** Guesses are tagged *(unconfirmed)*. When a
  document and the code disagree, both are shown and the mismatch is flagged.
- **Write outside the wiki folder.** It never touches `CLAUDE.md`, `AGENTS.md`
  or `GEMINI.md`.
- **Commit, push or publish.** It suggests a commit message, and you decide.

## Troubleshooting

- **"It asked for permission to read files in `~/.claude/plugins/cache`."**
  Those files are the skill's own rules. Allow the read once, or add
  `Read(~/.claude/plugins/cache/project-wiki/**)` to `permissions.allow` in
  `~/.claude/settings.json`.
- **"Update says the wiki isn't committed."** Commit the wiki folder first.
  Updates compare against the committed version, so they can tell your edits
  apart from the skill's.
- **"Update can't find the wiki's commit."** This happens after a rebase or a
  squash. The skill will offer to rebuild, and it keeps your Team notes.

## Contributing

Issues and pull requests are welcome. The skills are
[skills/write-wiki/SKILL.md](skills/write-wiki/SKILL.md) and
[skills/track-progress/SKILL.md](skills/track-progress/SKILL.md), plus their
references. The reminder hook is [hooks/remind.sh](hooks/remind.sh); its tests
run with `sh tests/remind.test.sh` and `sh tests/skill.test.sh`, and the hook
behaviour they rely on is recorded in [docs/hook-facts.md](docs/hook-facts.md). The design behind it is in
[docs/superpowers/specs](docs/superpowers/specs/2026-12-13-project-wiki-design.md).
Before a release, follow [docs/release-checklist.md](docs/release-checklist.md).

## Licence

[MIT](LICENSE) © 2026 fcat97
