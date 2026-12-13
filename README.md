# project-wiki

*A wiki of your project that new teammates can actually read.*

When a developer or product manager joins a project, they need to learn what
the product does, how users move through it, and where each feature lives in
the code. project-wiki is a skill for Claude Code, Codex and Gemini CLI that
reads your codebase and its existing docs, and writes a **business-level
wiki** of every major feature, stamped with the git commit it describes. When
the code changes, it updates only the pages that are affected.

## What it does

- **Explains features, not files.** Every feature page opens with a plain
  brief, then the user's journey, screen sketches and deeplinks (apps) or the
  request flow (services), and ends with where the feature lives in the code.
- **Draws what helps.** Mermaid journeys, request sequences and service maps,
  plus low-fidelity SVG wireframes of the main screens.
- **Is honest about guesses.** Anything about *why* a feature exists that no
  document confirms is tagged *(unconfirmed)*; docs that contradict the code
  are flagged.
- **Stays current.** The wiki records its commit; "update the wiki" reads what
  changed since then and rewrites only the affected sections.
- **Lets you point at any section.** Every section has a stable ID such as
  `place-order.rules.cancellation`, so you can ask an assistant to
  *"elaborate `place-order.rules.cancellation`"*.
- **Shows you first.** Nothing is written until you've approved an outline,
  an update plan or a preview.

Here's the start of a page from the example wiki,
[examples/tiffin-wiki/features/ordering/place-order.md](examples/tiffin-wiki/features/ordering/place-order.md):

```markdown
# Place an order `place-order`

*Content last changed at commit `3f9c2d1` (committed 2026-12-10). Checked against the commit on the [home page](../../README.md).*

Tiffin lets office staff order lunch from today's canteen menu and choose a
15-minute pickup slot, such as 12:30–12:45. When someone places an order,
Tiffin first holds a place for them in that slot, so a slot can never take
more orders than the kitchen can prepare, then tells the kitchen to start.
Orders close at 11:00 each day; after that the menu is view-only.

## User journey `place-order.journey`
...
```

## Install

**Claude Code:**

```
/plugin marketplace add fcat97/project-wiki
/plugin install project-wiki@project-wiki
```

On Claude Code 2.1.275 or later, in one step:
`/plugin install project-wiki --marketplace fcat97/project-wiki`.
Details: [docs/install-claude.md](docs/install-claude.md).

**Codex CLI:** clone this repo and link the skill into `~/.agents/skills/`.
See [docs/install-codex.md](docs/install-codex.md).

**Gemini CLI** (untested in 0.1.0): `gemini extensions install https://github.com/fcat97/project-wiki`.
See [docs/install-gemini.md](docs/install-gemini.md).

## Use it

In your project's folder, say:

| Say | What happens |
|---|---|
| **document this project as a wiki** | Surveys the code and docs, shows you an outline of areas, features and services, and writes the wiki once you approve. |
| **update the wiki** | Finds what changed since the wiki's commit, shows you an update plan, and rewrites only the affected sections. |
| **update the wiki for checkout** | Re-checks one feature against the current code. |
| **elaborate `checkout.saved-cards`** | Writes a deeper version of that one section, after showing you a preview. |

Explicit triggers: `/project-wiki:write-wiki` in Claude Code, `$write-wiki` in
Codex.

The first build is **summary level**: about 10–40 feature pages, a diagram
per main flow, a wireframe per main screen. Ask for more detail in the outline,
or elaborate any section later.

## What you get

```
docs/wiki/
  README.md                     home: product summary, feature map, service map, commit stamp
  features/<area>/<feature>.md  one page per feature
  services/<service>.md         one page per service (multi-service projects)
  glossary.md                   every product term, explained once
  CHANGELOG.md                  what changed in each update, in product terms
  assets/wireframes/*.svg       screen sketches
  wiki.yaml                     the feature map that makes incremental updates work
```

How pages are organised, how IDs work, and what happens to your own edits:
[docs/wiki-format.md](docs/wiki-format.md). A complete example:
[examples/tiffin-wiki](examples/tiffin-wiki/README.md).

## Viewing it

The wiki is plain Markdown with Mermaid diagrams and SVG images, so it works
without a build step:

- **GitHub and GitLab** render everything in the browser.
- **Obsidian**: open the wiki folder (or your repo) as a vault.
- **VS Code**: the built-in Markdown preview shows pages and wireframes;
  Mermaid diagrams need a Mermaid preview extension.

## What it won't do

- Paste code into the wiki. Class and file names appear as pointers; a short
  excerpt only when a reader truly can't follow without it. Secrets are never
  copied.
- Present a guess as fact, or quietly pick between a doc and the code.
- Document uncommitted changes. The wiki describes a commit.
- Write outside the wiki folder, or to `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`.
- Commit, push or publish. It suggests a commit message.
- Overwrite **Team notes**. Your other hand edits are kept unless the code
  behind them changes; then the code wins and your old text is quoted in the
  update report.

## Licence

MIT. See [LICENSE](LICENSE).
