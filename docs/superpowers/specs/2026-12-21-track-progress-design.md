# track-progress — Design

*Date: 2026-12-21 · Status: draft, awaiting user approval*

## 1. Intent

On a large project the owner loses track of three things: **where each piece
of work stands**, **what to pick up next**, and **what a feature was for in
the first place**. The reasons behind choices are scattered too: some are in
design docs, some in plan review rulings that get deleted when a plan
finishes, and many exist only in a chat with the agent, which is lost once
that chat is summarised.

`track-progress` is a second skill in the project-wiki plugin. It keeps **one
flat Markdown file**, a tree of feature → task → subtask, where every node
shows its status and what it is for, links to the design, plan and wiki page
behind it, and carries the decisions that shaped it. The file is committed
with the project, so git is its history.

A Claude Code hook in the plugin **reminds the user** when the file has
probably gone stale. It never updates the file itself.

**Reader (stated by the user):** the project owner, to see progress and pick
the next work at a glance, and to remember what a feature was for.

**Success:** opening one file answers "what's done, what's in flight, what's
waiting on me, what's next, and why does X exist", without opening chats or
reading code.

## 2. Goals, non-goals, anti-goals

**Goals**
- One tree in one file: areas → features → tasks → subtasks, with decisions
  as children of the node they shaped (user decision).
- Every feature node has a one-line "what it's for" and links to its design,
  plan and wiki page where they exist.
- A short "Next up" block at the top: in progress, waiting on the user, next
  proposed work.
- Status worked out from evidence (docs, plan checkboxes, git history, the
  current conversation), not typed by hand.
- Decisions from the current conversation are captured when the user runs
  the skill, each with date, why, and source.
- A reminder hook that tells the user when the tracker is probably stale.
- Lives inside the project-wiki plugin and the wiki folder, so all project
  docs are in one place (user decision).

**Non-goals**
- The hook does not run the update, does not inject anything into the
  agent's context, and does not make the agent act (user decision: running
  the update automatically would re-read the conversation and refill the
  context that summarising just freed).
- Not moving, renaming or rewriting the project's existing docs. The tracker
  organises by linking.
- Not copying design or plan content into the tracker. One line per node;
  detail stays one click away.
- Not a task runner or issue tracker: no assignees, estimates or due dates.
- No scanning of code comments (`TODO`, `FIXME`).
- No change to how `write-wiki` writes wiki pages.

**Anti-goals (failure even if it "works")**
- A reminder on every turn, or one that repeats for a state the user has
  already seen. The user will learn to ignore it.
- A status shown as done with no evidence behind it.
- An update that deletes or rewrites items the user wrote by hand.
- A tracker so long it can't be read at a glance.
- Writing into `CLAUDE.md`, `AGENTS.md`, `GEMINI.md` or other files agents
  load automatically (carried over from the plugin's rules).

## 3. Constraints

- **The plugin's existing rules hold:** a provider-neutral `SKILL.md`, no
  runtime dependencies, Linux, macOS and Windows. Never commit, push or
  publish; suggest a commit message instead. Never copy secrets.
- **Hooks exist only in Claude Code.** On Codex and Gemini the skill works
  when invoked; there is no reminder.
- **What hooks can do** (Claude Code docs, checked 2026-12-21):
  - There is no "on commit" event. Commits are detected by comparing state,
    not by catching the command.
  - `PreCompact` can block compaction or add instructions to the summary
    prompt (plain stdout, ≤ 10,000 chars). It cannot make the agent write
    files first. Its input has `trigger` (`manual` | `auto`).
  - `Stop` input has `transcript_path`, `cwd` and `stop_hook_active`.
    `systemMessage` shows a message to the user. Not yet verified for every
    event: the builder must confirm that it shows on `Stop`.
  - Plugin hooks live in `hooks/hooks.json` and run from
    `${CLAUDE_PLUGIN_ROOT}`. Persistent state goes in `${CLAUDE_PLUGIN_DATA}`.
- **No `jq` or other tools.** The hook script is POSIX `sh` using `git`,
  `grep`, `sed` and `awk`. Claude Code on Windows runs hooks through Git
  Bash; the builder confirms this.

## 4. Approaches considered

| | Approach | Trade-off | Outcome |
|---|---|---|---|
| 1 | **New `track-progress` skill in the plugin, run in the user's session, with a Claude Code hook that only reminds** | The update sees the live chat, so chat decisions can be captured. The user decides when to pay for it. Reminders cost nothing. | **Chosen by user.** Hook narrowed to reminders only. |
| 2 | The same skill run unattended by a `SessionEnd` hook (`claude -p`) | Never interrupts. But it's a paid extra run per session, it reads a large transcript cold, it can't ask anything, and mistakes land in a file nobody is watching. | Rejected. |
| 3 | A new mode of `write-wiki` | One skill name. But `write-wiki`'s rules (approval before writing, committed code only, no conversation notes) contradict this job. | Rejected. |

## 5. User experience

**Running it.** The user says "update progress", "track progress" or "what's
next" (the last one is a read-only summary from the file, with no update). The
agent:
1. reads the tracker and the evidence (§7);
2. writes the file directly, with no approval step (user decision: git diff
   is the review);
3. replies with a short report: the nodes whose status changed, decisions
   added, anything it was unsure of, and a suggested commit message.

**First run** with no tracker: builds the tree from all docs and the full git
history, then reports the same way. If a hand-made overview exists (for
example `docs/PROJECT-OVERVIEW.md`), the agent offers to use it as the seed,
and never deletes it.

**Reminders** (§8) are one line shown to the user, for example:

> 📋 Progress may be stale: 3 commits and 1 plan changed since it was last
> updated. Say "update progress" when ready.

> 📋 This conversation is getting long. Decisions made here aren't in
> progress.md yet. Say "update progress" before it gets summarised.

## 6. The tracker file

**Branch** *(my call)*: the tracker is updated on whichever branch is
checked out, and the hook runs on every branch. For a solo owner who
fast-forward merges plans one at a time, this rarely conflicts, and it lets
decisions made during a plan be captured while the plan is still on its
branch. If two branches both change the file, the merge conflict is resolved
by hand like any other doc.

**Location:** `<wiki_dir>/progress.md`, default `docs/wiki/progress.md`. It
works with or without a wiki. Without `wiki.yaml` it uses `docs/wiki/` and
simply has no wiki links.

**Shape** (template `references/templates/progress.md`):

```markdown
# <Product> progress

> Tracked at `<short SHA>` on `<branch>` · 2026-12-21
> Legend: ✅ done · 🟡 in progress · 📝 planned · ⏳ pending · 👤 needs you · ⛔ dropped · 💡 decision

## Next up
- 🟡 Plan 8 · Task 2 — operator sign-in for local dev → [plan](…#task-2)
- 👤 Deploy to Cloudflare and run the smoke test → [guide](…)
- 📝 Next proposed: Phase 2 — …

## Tree
- ✅ **Webhooks** `webhooks` — tell a tenant's server when a key or app changes · [design](…) [plan](…) [wiki](…)
  - ✅ Outbox and dispatcher · Plan 7 Task 2
    - 💡 2026-12-21 — retry and a URL change reset the backoff · why: a fixed receiver stayed blocked for a day · [review](…)
  - ⏳ Deliveries table doesn't refresh after the URL is removed · deferred minor
- 📝 **Local operator sign-in** `ops-local-auth` — sign in to the operator console without OIDC · [proposal](…)

<details><summary>✅ Done areas (12)</summary>
…collapsed subtrees…
</details>
```

**Rules**
- **Nodes.** Areas, then features, then tasks and subtasks, at most four
  levels. A feature line has a status icon, a bold name, an ID in backticks,
  a "what it's for" line written for the owner, and links. A task or subtask
  line has a status, a name, and where it comes from (plan and task number).
- **IDs.** A feature's ID is the `write-wiki` feature ID when one exists,
  otherwise a new slug in the same style. IDs never change, and dropped ones
  are not reused. Tasks get no IDs.
- **Decisions** are `💡` children of the node they shaped: date, what was
  decided, `why:`, and a source link (a doc path and anchor, or
  `chat <YYYY-MM-DD>` when it came from a conversation). One line each.
  Decisions that shaped the whole project go under a top-level **Project**
  node.
- **Glance-ability.** A fully done area collapses into the `<details>` block
  at the bottom. The "Next up" block has no more than about 7 lines.
- **What an update may change** *(my call)*. The agent changes status
  icons, the "Next up" block and the stamp, and it adds new nodes and
  decisions. It never rewrites an existing node's name or "what it's for"
  line, and never deletes a node, unless the user asks in that run. Work
  that disappears gets `⛔` and a reason. This rule protects hand edits
  without needing to know who wrote a line.
- **Evidence against a hand-set status** *(my call)*. Evidence wins, and the
  report lists every status it overrode. A node whose line ends with
  `(pinned)` keeps its status no matter what the evidence says. That is how
  the owner makes a correction stick. A node with no evidence keeps
  whatever status it has.
- **The tracked-at stamp** on line 3 is machine-readable. The hook reads the
  SHA from it, so the agent must keep its format exactly:
  `> Tracked at \`<7+ hex>\``.

## 7. Where status comes from

| Evidence | Gives |
|---|---|
| A design, spec, proposal or plan in the repo's docs | 📝 planned |
| A plan with some checkboxes ticked, or commits referencing its tasks on an unmerged branch | 🟡 in progress |
| The work merged to the default branch, or all of a plan's checkboxes ticked and merged | ✅ done |
| Deferred review findings, open questions, "later" items in docs or the conversation | ⏳ pending |
| Steps the docs or the conversation say only the user can do | 👤 needs you |
| The conversation, when the user is running the skill | 💡 decisions, plus any of the above |

- The agent finds the project's doc folders itself. It looks at common
  places (`docs/`, `docs/superpowers/specs|plans`, `adr/`, `rfcs/`) plus
  whatever the tracker already links to. It records the folders it used in
  the file's footer, so later runs and the hook read the same folders.
- **Incremental:** later runs read only what changed since the tracked-at
  SHA (`git log`, `git diff --name-status`) and the current conversation.
  Older chats are not re-read.
- When evidence conflicts, for example a plan that says done while its
  review reopened an item, the agent picks the more conservative status and
  lists the conflict in its report.

## 8. The reminder hook (Claude Code only)

**`hooks/hooks.json`** registers one script, `hooks/remind.sh`, on two events.
It only prints reminders. It never writes into the project, never uses
`decision: "block"` on `Stop`, and never adds context for the agent.

**On `Stop`** (end of each agent turn):
1. If `cwd` is not inside a git repo, or no tracker file exists, exit
   silently. A repo with no tracker never gets nagged.
2. **Staleness** *(my call, so an update never triggers a reminder about
   itself)*:
   - **Commits:** count commits after the tracked-at SHA on the current
     branch, ignoring commits that touch only the tracker file. Committing
     the update therefore doesn't make the tracker look stale. This catches
     commits made outside Claude too.
   - **Uncommitted docs:** list doc files (in the folders from the footer)
     with uncommitted changes whose modification time is later than the
     tracker file's. Docs the last update already read don't count.
   - **Missing SHA:** if the tracked-at SHA is not in this branch's history
     (after a rebase, a squash or a branch switch), treat the tracker as
     stale, with the reason "tracked on another history".
3. **Long conversation:** read the latest context-size figure from the
   transcript (the last assistant entry's input-token usage). If it is above
   a threshold (default 150,000 tokens, settable by an environment
   variable), the chat may hold untracked decisions.
4. If either check fires, build the state key (repo, HEAD SHA, changed-doc
   list, and for the size check the session ID). If that key differs from the
   last key shown, print the one-line `systemMessage` and store the key in
   `${CLAUDE_PLUGIN_DATA}`. The same state never reminds twice.
5. If the tracker was updated in this turn, the tracked-at SHA equals HEAD,
   so the staleness check passes on its own and no reminder fires.

**On `PreCompact`:**
- **Always:** print summary instructions to stdout: keep every decision made
  in this conversation with its reason, and every deferred or user-only item,
  word for word in the summary. This lets a later "update progress" capture
  them from the summary without re-reading the full transcript.
- **Manual `/compact` only:** if the long-conversation reminder has not
  been shown for this session and the tracker is stale, block once with a
  user-visible message: "progress isn't updated. Say 'update progress', or
  run /compact again to skip." Auto compaction is never blocked. *(User
  decision, 2026-12-21: keep it.)* The builder first verifies that the
  block's message is shown to the user. If it isn't, the block is dropped,
  because a `/compact` that silently does nothing is worse than no
  reminder.

**Performance:** the `Stop` hook runs every turn, so it must finish within
about 200 ms on a large repo. Use `git rev-list --count`,
`git diff --name-only`, and `tail` on the transcript, never a full read.

## 9. Changes to `write-wiki`

- Its update and rebuild workflows treat `progress.md` as not a wiki page.
  They never edit it, delete it, or list it in `wiki.yaml`.
- The home page template gets one line linking to `progress.md` when it
  exists.
- Its rule "not for conversation notes" stays. The skill description points
  conversation decisions to `track-progress`.

## 10. Packaging

```
skills/track-progress/
  SKILL.md                        triggers, rules, workflow pointers
  references/progress-format.md   §6 in full
  references/evidence.md          §7 in full
  references/templates/progress.md
hooks/hooks.json
hooks/remind.sh
```

- Version 0.2.0, with a CHANGELOG entry and a README section: what it does,
  what the reminder looks like, how to turn the hook off, and the fact that
  Codex and Gemini get no reminder.
- An example `progress.md` added to `examples/tiffin-wiki/`.

## 11. Left to the builder

- Exact skill trigger phrases and the description wording.
- How `remind.sh` parses the hook's input JSON without `jq` (fields needed:
  `hook_event_name`, `cwd`, `transcript_path`, `session_id`, `trigger`).
- The state file format in `${CLAUDE_PLUGIN_DATA}`.
- Tests for `remind.sh`: a shell test driving it with fixture JSON against a
  throwaway git repo, covering no tracker, fresh, stale by commit, stale by
  doc edit, repeat suppression, long transcript, and manual vs auto
  `PreCompact`.
- Verify the unverified hook facts in §3 with `claude --debug` before
  relying on them. If `systemMessage` does not show on `Stop`, fall back to
  whatever user-only channel the docs confirm, and record that.
- Try the skill on this plugin's own repo and on a real multi-module project (seeding from
  `docs/PROJECT-OVERVIEW.md`), as the 0.1.0 release was tried on real
  projects.
