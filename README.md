# project-wiki

*A wiki of your project that new teammates can actually read.*

Joining a project usually means weeks of asking "what does this do?" and "where
is that in the code?". **project-wiki** is a skill for AI coding assistants
(Claude Code, Codex and Gemini CLI) that reads your codebase and its existing
docs and writes a wiki with **one folder per feature, grouped by product**:

- a **README** in plain words, for the business and product team;
- a **technical page** beside it, for engineers, that shows how the feature works
  in diagrams and links to your specs, plans and guides.

The wiki is tied to a git commit, so when the code changes, one sentence updates
just the pages that are affected.

## Quick start

1. **Install** (Claude Code):

   ```
   /plugin marketplace add fcat97/project-wiki
   /plugin install project-wiki@project-wiki
   ```

   Then run `/reload-plugins` or restart Claude Code.

2. **Open your project** in Claude Code and say:

   > document this project as a wiki

3. **Review the outline** it shows you: the products, features and services it
   found, and a rough cost. Rename, move or drop anything, then say "go".

4. **Read the result** in `docs/wiki/README.md`, then commit it. The skill
   never commits for you.

Later, when the code has moved on, say **update the wiki**.

## What you get

```
docs/wiki/
  README.md                  which product does what, and every feature
  products/
    ordering-app/
      place-order/
        README.md            what it is, for the business team
        technical.md         how it works, for engineers
    kitchen/ …
    common/                  shared features, services, and the system overview
  progress.md                what's done and what's next (optional)
  glossary.md  CHANGELOG.md  wiki.yaml  assets/
```

| `README.md`, for the business team | `technical.md`, for engineers |
|---|---|
| What the feature does, and for whom | Diagram of the parts and where each runs |
| The user's journey, step by step | Step-by-step diagram, including failures |
| Sketches of the main screens | What it connects to, and what if that's down |
| Rules, limits and edge cases | Environment variables, and secrets required (never their values) |
| Open questions for the business | Links to tests, deployment guides, specs and plans |
| Links to technical details and progress | Key decisions, and where to start in the code |

- **Specs and plans are linked, not copied.** Each link says whether the document
  still matches the code.
- **Main topics only.** Nothing goes function by function.
- **One product?** Then there is no product level: features sit in `features/`.

👉 **See a complete example:** [examples/tiffin-wiki](examples/tiffin-wiki/README.md),
a wiki for a made-up office lunch-ordering app.

## Things you can say

| Say | What happens |
|---|---|
| **document this project as a wiki** | Surveys the code and docs, shows you an outline, and writes the wiki once you approve it. |
| **update the wiki** | Finds what changed since the wiki's commit, shows you a plan, and rewrites only the affected sections. |
| **update the wiki for checkout** | Re-checks one feature against the current code. |
| **add developer docs** | Writes the technical pages that are missing, for one feature or all. |
| **continue the wiki** | Picks up a build that was interrupted. |
| **elaborate `checkout.saved-cards`** | Writes a deeper version of that one section, after showing you a preview. |
| **add connections** | Records what each feature and service relies on, after showing you the list. |
| **show the overlook** | Opens the map of your wiki in the browser. If the wiki or progress is behind the code, it asks whether to update first. |
| **record the deployment** | Notes which version you released, and where, in `docs/deployments.yaml`. |
| **update progress** | Updates `progress.md`: what's done, in flight, waiting on you and next, plus decisions from this conversation. |
| **what's next** | Answers from `progress.md` without changing anything. |

You can also call the skills by name: `/project-wiki:write-wiki`,
`/project-wiki:track-progress` and `/project-wiki:overlook` in Claude Code, or `$write-wiki`,
`$track-progress` and `$overlook` in Codex.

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

In Claude Code, a small hook shows one line when the file looks out of date. It never
runs the update itself. Set `PROJECT_WIKI_REMINDERS=off` to turn it off; see
[docs/reminders.md](docs/reminders.md).

## See how things connect

The wiki also records what each feature relies on: other features, services, outside systems
and your other repositories. Say **show the overlook** to see it as a map in your browser:

- **Map** shows everything at once. Hover over a card to preview its connections; click it for its
  docs, open work, releases and source folders.
- **Focus** (or double-click) shows one feature in the middle: what relies on it, and what it
  relies on, each with the reason.
- Press `/` to find anything. Escape steps back.

The map is one file, `overlook.html`, in your wiki folder. There's nothing to install and it works
offline: open it by double-clicking, commit it, or send it to a teammate (a sent copy has the pages
and diagrams, but not the wireframe images). It shows the wiki as it was when it was built;
**show the overlook**, or `/project-wiki:overlook`, refreshes and opens it. If the wiki or progress is
behind the code, it asks whether to update first. Other projects appear by name, with only what this
wiki says about them.

The connections behind it are kept in `wiki.yaml` in a fixed form:

```yaml
connections:
  - {to: svc.order, how: request, why: "place and cancel orders", if_down: "nobody can order"}
```

New wikis get this from the start. For a wiki you already have, say **add connections**. To
record which version is deployed, copy a small function into your release script, or say
**record the deployment**. Both formats are described in [docs/map-format.md](docs/map-format.md).

## Install

| Assistant | How |
|---|---|
| **Claude Code** | `/plugin marketplace add fcat97/project-wiki`, then `/plugin install project-wiki@project-wiki`. See [docs/install-claude.md](docs/install-claude.md). |
| **Codex CLI** | Clone this repo and link `skills/write-wiki`, `skills/track-progress` and `skills/overlook` into `~/.agents/skills/`. See [docs/install-codex.md](docs/install-codex.md). |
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
  your plan's usage. Very roughly, a page costs US$1.65 at API prices and each
  feature has two, so 30 features come to about US$100. The outline shows an estimate
  before anything is written. To spend less, answer the outline
  with "READMEs only" and add developer docs for the features that need them.
- **It never opens protected files.** Ignored and encrypted config files (`.env`,
  git-crypt, sops) stay closed, even to read names.
- **The wiki is never written until you approve.** You always see an outline, an
  update plan or a preview first. (`progress.md` is updated straight away.)

## Viewing the wiki

The wiki is plain Markdown with Mermaid diagrams and SVG images, so there is
nothing to build:

- **GitHub and GitLab** show everything, diagrams included, right in the
  browser.
- **Obsidian:** open the wiki folder, or your whole repo, as a vault.
- **VS Code:** the built-in Markdown preview shows pages and wireframes. For
  the diagrams, add a Mermaid preview extension.

## Moving a wiki from an older version

Say **update the wiki**. The skill sees the older layout, shows you which page goes
where, and moves everything once you approve. Your wording, section IDs and team
notes stay the same. Links are fixed inside the wiki and in `progress.md`; links from
other places are listed for you. Commit the move on its own, say **update the wiki**
again, then **add developer docs** to fill in the technical pages.

## Your edits are safe

- **Commit the wiki before you edit it.** That's how updates tell your text from
  the skill's.

- **Team notes are yours.** Anything under a `## Team notes` heading at the
  end of a page is never reworded. Only a link to a wiki page that moved is
  corrected.
- **Other hand edits** are kept unless the code behind them changes. When the
  code has changed, the code wins, and your old text is quoted in the update
  report so nothing is silently lost.

More on page layout, IDs and updates: [docs/wiki-format.md](docs/wiki-format.md).

## What it won't do

- **Paste code into the wiki.** Technical pages name the main parts and files. A
  short excerpt appears only when a reader truly can't follow without one.
- **Copy secrets.** API keys, tokens, passwords and connection strings are
  never written to the wiki.
- **Pass off a guess as fact.** Guesses are tagged *(unconfirmed)*. When a
  document and the code disagree, both are shown and the mismatch is flagged.
- **Write outside the wiki folder.** The one exception is `docs/deployments.yaml`, when you
  ask it to record a deployment. It never touches `CLAUDE.md`, `AGENTS.md`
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
run with `sh tests/remind.test.sh` and `sh tests/skill.test.sh`, and
`sh tests/wiki.test.sh` checks the wiki skill and its example, `sh tests/map.test.sh` the
connections and deployments. The hook
behaviour they rely on is recorded in [docs/hook-facts.md](docs/hook-facts.md). The design behind it is in
[docs/superpowers/specs](docs/superpowers/specs/).
Before a release, follow [docs/release-checklist.md](docs/release-checklist.md).

## Licence

[MIT](LICENSE) © 2026 fcat97
