# track-progress Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a `track-progress` skill to the project-wiki plugin. The skill keeps `<wiki_dir>/progress.md`, a status tree of features, tasks and decisions. A Claude Code hook only reminds the user when that file is probably stale.

**Architecture:** The skill follows the plugin's existing pattern: instructions only, with `SKILL.md`, references and a template. It relies on nothing outside its own folder. The only shipped code is one POSIX `sh` script, `hooks/remind.sh`, registered on `Stop` and `PreCompact` through `hooks/hooks.json`. It prints user-facing reminders and summary instructions, and never writes into the project. `write-wiki` gets three small edits so it leaves `progress.md` alone and links to it.

**Tech Stack:** Markdown, POSIX `sh` with `git`, `grep`, `sed`, `awk` and `find`, and a JSON hook manifest. Tests are a POSIX `sh` script run against throwaway git repos. `python3`, `tmux` and `claude` are used only for verification commands, and none of that ships.

**Spec:** `docs/superpowers/specs/2026-12-21-track-progress-design.md` (approved 2026-12-21). Read it in full before any task. "§n" below refers to it.

## Global Constraints

- **Plugin rules carried over.** Provider-neutral `SKILL.md`. Never commit, push or publish; suggest a commit message instead. Never copy secrets. Never write `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`.
- **The one approved exception to "no scripts".** `hooks/remind.sh` is POSIX `sh` and may use only `git`, `grep`, `sed`, `awk`, `find`, `tail`, `date`, `cat`, `mkdir`, `printf`. No `jq`, `python`, `node` or bashisms. It must run under `dash`.
- **The hook only reminds.** It never uses `decision: "block"` on `Stop`, never emits `additionalContext`, and never writes inside the repo. Its state lives only under `${CLAUDE_PLUGIN_DATA}`.
- **The hook is silent on failure.** Every unexpected condition (not a git repo, no tracker, bad JSON, `git` missing) exits 0 with no output.
- **`skills/track-progress/**` must not link to any path outside `skills/track-progress/`.**
- **Tracker path:** `<wiki_dir>/progress.md`, default `docs/wiki/progress.md`.
- **Stamp line** (line 3 of the tracker, machine-read): `` > Tracked at `<7–40 hex>` on `<branch>` · YYYY-MM-DD ``. The hook matches it with `^> Tracked at \`([0-9a-f]{7,40})\`` in the first 5 lines.
- **Footer line** (last line of the tracker, machine-read): `<!-- track-progress doc-folders: <path>[, <path>…] -->`, with paths relative to the repo root.
- **Legend** (§6): `✅ done · 🟡 in progress · 📝 planned · ⏳ pending · 👤 needs you · ⛔ dropped · 💡 decision`.
- **Settings:**
  - `PROJECT_WIKI_REMINDERS=off` turns every reminder off.
  - `PROJECT_WIKI_CONTEXT_TOKENS` sets the long-conversation threshold, default `150000`.
- **Version** `0.2.0` in `.claude-plugin/plugin.json` and `gemini-extension.json`.
- **Exact reminder copy** (the hook prints these and nothing else):
  - Stale: `📋 Progress may be stale: <N> commit(s) and <M> doc(s) changed since it was last updated. Say "update progress" when ready.`
  - Other history: `📋 Progress may be stale: it was tracked on another history. Say "update progress" when ready.`
  - Long: `📋 This conversation is getting long. Decisions made here may not be in progress.md yet. Say "update progress" before it gets summarised.`
  - Compact block: `📋 progress.md isn't updated. Say "update progress", or run /compact again to skip.`
  - Summary instruction (PreCompact stdout): `When summarising, keep word for word every decision made in this conversation together with its reason, and every item deferred for later or left for the user to do.`
- **Acceptance runs** only on throwaway clones under `/tmp`, never on the user's real repos.

## Review Focus

1. **Paths with spaces, or JSON-escaped backslashes and quotes,** in `cwd` and `transcript_path`. The hook must still find the repo, or stay silent. Never a shell error. Pinned in Task 2 (`space in path` test).
2. **Odd repository states:**
   - an empty repo with no commits;
   - a detached HEAD;
   - a tracked SHA that no longer exists after a rebase.

   The first two must stay silent or print one valid reminder; the third must print the "other history" message. Never a stack of git errors. Pinned in Task 2 (`empty repo`, `detached HEAD`, `missing sha` tests).
3. **A tracker that exists but isn't committed yet** (right after a first run). The hook must find it and judge it fresh. Pinned in Task 2 (`untracked tracker` test).
4. **Garbage or empty stdin, or a transcript with no usage line** (first turn, or a model that reports none). The hook must exit 0 silently. Pinned in Task 2 (`bad json` test) and Task 3 (`no usage line` test).
5. **A large real repo.** The `Stop` run must stay near 200 ms, since it runs every turn. Pinned in Task 2, Step 6 (timed on a real multi-module repo, read-only).

---

### Task 1: Verify the hook facts the design relies on

The spec marks three facts unverified (§3, §11). Tasks 2–3 choose output channels from what this task finds, so it runs first.

**Files:**
- Create: `docs/hook-facts.md` (verified facts, with the Claude Code version and date)
- Scratch only: a probe plugin under `/tmp/pw-probe/`

**Interfaces:**
- Produces: `docs/hook-facts.md`, recording for each fact below either "verified" with the observed behaviour, or "not as documented" with what happened instead. Later tasks use these entries by name:
  - **F1:** `{"systemMessage": "..."}` printed by a `Stop` hook is shown to the user in the interactive TUI.
  - **F2:** for `PreCompact` with `trigger: manual`, the block channel shows its message to the user and stops the compaction. Test both exit 2 with stderr and JSON `{"decision":"block","reason":"..."}`. Record which channel shows the message.
  - **F3:** `PreCompact` stdout on exit 0 reaches the summary. Check: the summary after `/compact` contains a sentinel phrase the hook asked it to keep.
  - **F4:** the exact JSON input shapes of `Stop` and `PreCompact`, captured to a file. Record the real key names for `cwd`, `transcript_path`, `session_id`, `trigger`, and the usage fields on transcript assistant lines.
  - **F5:** whether a plugin hook command runs through `sh` on Windows. Record "not verified (no Windows machine)" unless one is available.

- [ ] **Step 1: Build the probe plugin.** Create `/tmp/pw-probe/` with a minimal `.claude-plugin/plugin.json` and a `hooks/hooks.json` registering `Stop` and `PreCompact` to a probe script. The script appends its stdin to `/tmp/pw-probe/inputs.log`, then emits the variant chosen by `PROBE_MODE`: `sysmsg`, `exit2`, `jsonblock` or `stdout-sentinel`.
- [ ] **Step 2: Drive an interactive session.** Run `tmux new -d -s pw "cd /tmp/pw-probe-repo && PROBE_MODE=<m> claude --plugin-dir /tmp/pw-probe"`, send a prompt and `/compact` with `tmux send-keys`, then read the screen with `tmux capture-pane -p`. Do this for each mode. If `--plugin-dir` doesn't exist in this version, install the probe through a local marketplace and record that. Each run costs a small, paid Claude turn; keep prompts to one line.
- [ ] **Step 3: Write `docs/hook-facts.md`** with F1–F5. Each entry gives what was observed and the pane text as evidence. Add a header line: `Checked with Claude Code <claude --version> on <date>.`
- [ ] **Step 4: Apply the fallbacks the spec requires, and record each ruling in the ledger:**
  - If F1 fails, use whichever user-only channel the run showed works, and note it in `docs/hook-facts.md`.
  - If F2 shows no message through either channel, Task 3 drops the compact block (§8: "a `/compact` that silently does nothing is worse than no reminder").
- [ ] **Step 5: Commit.**
  ```bash
  git add docs/hook-facts.md
  git commit -m "docs: record verified Claude Code hook behaviour for reminders"
  ```

### Task 2: `remind.sh` on `Stop`: the staleness reminder

**Files:**
- Create: `hooks/remind.sh` (executable), `hooks/hooks.json`, `tests/remind.test.sh`, `tests/fixtures/` (JSON inputs)

**Interfaces:**
- Consumes: F1 and F4 from `docs/hook-facts.md`, which give the output channel and input key names.
- Produces:
  - `hooks/remind.sh`, which reads hook JSON on stdin and branches on `hook_event_name`.
  - `hooks/hooks.json`, registering `"\"${CLAUDE_PLUGIN_ROOT}/hooks/remind.sh\""` for `Stop` and `PreCompact`, with a timeout of 5 s.
  - Shell functions inside `remind.sh` that Task 3 reuses:
    - `json_field <name>` → the string value from stdin JSON, unescaped;
    - `find_tracker <repo_root>` → a path relative to the root, or empty;
    - `tracked_sha <tracker>` → the hex SHA, or empty;
    - `stale_counts <root> <tracker> <sha>` → prints `<commits> <docs>`, or `other`;
    - `state_get <key>` / `state_set <key> <value>`, backed by `${CLAUDE_PLUGIN_DATA:-$HOME/.cache/project-wiki}/remind-state`, one `key value` per line.
  - `tests/remind.test.sh`, which prints `ok - <name>` or `not ok - <name>` per test and exits non-zero on any failure. It builds each repo in `mktemp -d`, runs `remind.sh` with `CLAUDE_PLUGIN_DATA` set to a temp dir, and sends fixture JSON on stdin.

**Behaviour (§8, steps 1–5):**
- **`find_tracker`:** `git ls-files --cached --others --exclude-standard -- 'progress.md' '*/progress.md'`. Pick the first file whose first 5 lines match the stamp regex. Prefer `docs/wiki/progress.md` when several match.
- **Commits:** `git rev-list --count <sha>..HEAD -- . ":(exclude)<tracker>"`. When `git merge-base --is-ancestor <sha> HEAD` fails, the result is `other`.
- **Docs:** read the footer folders, run `git status --porcelain -- <folders>`, and keep the files that `find <file> -newer <tracker>` returns. Files deleted from disk don't count.
- **Dedupe:** the state key is `stale:<repo_root>` and the value is `<HEAD sha>|<sorted doc list>`. Print only when the value differs from the stored one, then store it.

- [ ] **Step 1: Write the failing tests** in `tests/remind.test.sh`. Each builds a repo, writes a tracker from a here-doc that follows the Global Constraints stamp and footer, and checks stdout:
  - `no tracker`: a repo with commits and no `progress.md` → empty output, exit 0.
  - `not a repo`: `cwd` is a plain temp dir → empty, exit 0.
  - `fresh`: the tracker stamp = HEAD → empty.
  - `tracker-only commit`: commit only `docs/wiki/progress.md` after the stamp → empty.
  - `stale by commit`: 3 commits touching `src/a.txt` → output contains `"systemMessage"` and `3 commit(s) and 0 doc(s)`.
  - `stale by doc`: an uncommitted edit to `docs/plans/p.md` (footer lists `docs/plans`), made after the tracker → `0 commit(s) and 1 doc(s)`.
  - `doc older than tracker`: the same edit, then `touch` the tracker → empty.
  - `repeat suppressed`: run `stale by commit` twice → the second output is empty.
  - `new state reminds again`: after a suppressed run, add 1 commit → output again.
  - `missing sha`: a stamp SHA `deadbeef` → contains `tracked on another history`.
  - `untracked tracker`: tracker not committed, stamp = HEAD → empty.
  - `empty repo`: `git init` with no commits, tracker present → empty, exit 0.
  - `detached HEAD`: `git checkout --detach`, 1 commit after the stamp → contains `1 commit(s)`.
  - `space in path`: the repo dir named `my repo` → `stale by commit` behaviour still holds.
  - `bad json`: stdin `not json` → empty, exit 0.
  - `reminders off`: `PROJECT_WIKI_REMINDERS=off` with a stale repo → empty.
- [ ] **Step 2: Run it.** `sh tests/remind.test.sh`. Expected: fails, because `hooks/remind.sh` doesn't exist.
- [ ] **Step 3: Implement** `hooks/remind.sh` for the `Stop` event and the functions listed under Interfaces. Use the Stale and Other-history copy verbatim, wrapped as `{"systemMessage":"<copy>"}` (or the channel F1 found). Write `hooks/hooks.json` too.
- [ ] **Step 4: Run.** `sh tests/remind.test.sh && dash tests/remind.test.sh`. Expected: every line `ok`, exit 0, under both shells.
- [ ] **Step 5: Lint.** `sh -n hooks/remind.sh && grep -nE '\[\[|function |local -|\$\{[a-zA-Z_]+//|<<<' hooks/remind.sh`. Expected: no output from grep.
- [ ] **Step 6: Time it on a real repo, read-only.**
  1. Copy a real multi-module project with `git clone` to `/tmp/pw-perf`.
  2. Add a stamped tracker there, uncommitted, with the stamp 20 commits behind HEAD.
  3. Run the `Stop` fixture 10 times under `time`.

  Expected: a median under 200 ms. If it's over, profile the steps and record the figure.
- [ ] **Step 7: Validate and commit.** `claude plugin validate .`. Expected: no errors.
  ```bash
  git add hooks/ tests/
  git commit -m "feat(hooks): remind when progress.md is stale"
  ```

### Task 3: `remind.sh`: long conversations and `PreCompact`

**Files:**
- Modify: `hooks/remind.sh`, `tests/remind.test.sh`, `tests/fixtures/`

**Interfaces:**
- Consumes: Task 2's functions; F2–F4 from `docs/hook-facts.md`.
- Produces:
  - `context_tokens <transcript_path>` → an integer, 0 when unknown. It sums `input_tokens + cache_read_input_tokens + cache_creation_input_tokens` from the last line of `tail -n 200` that has a usage object (key names per F4).
  - State keys `long:<session_id>` and `compactblock:<session_id>`.

**Behaviour (§8):**
- **`Stop`, after the staleness check:**
  - When the tracker exists, `context_tokens` is above the threshold, and `long:<session_id>` is unset: print the Long copy and set `long:<session_id>`.
  - When both reminders fire in one turn, print both in one `systemMessage`, joined by a newline.
- **`PreCompact`, when a tracker exists:**
  1. Clear `long:<session_id>`, so a session that grows long again after compaction is reminded again.
  2. If `trigger` is `manual`, `compactblock:<session_id>` is unset, `long:<session_id>` was unset before step 1, and `stale_counts` is not `0 0`: set `compactblock:<session_id>` and block with the Compact-block copy through the channel F2 verified. If F2 failed, skip this step.
  3. Otherwise print the Summary instruction on stdout and exit 0.
- **`PreCompact` with no tracker:** silent.

- [ ] **Step 1: Write the failing tests:**
  - `long conversation`: a transcript fixture whose last usage sums to 160000 → contains `getting long`.
  - `short conversation`: sums to 20000 → no `getting long`.
  - `no usage line`: a transcript with no usage → empty.
  - `threshold setting`: `PROJECT_WIKI_CONTEXT_TOKENS=10000` with 20000 → contains `getting long`.
  - `long once per session`: a second run → empty.
  - `long again after compact`: run `PreCompact` (auto) for that session, then `Stop` → contains `getting long`.
  - `both reminders`: stale and long → one `systemMessage` containing both copies.
  - `precompact auto`: a stale repo, `trigger: auto` → stdout is the Summary instruction and exit 0. No block.
  - `precompact manual blocks once`: a stale repo, `trigger: manual` → the block (per F2). A second `manual` → the Summary instruction.
  - `precompact manual fresh`: a fresh repo with `long` unset → the Summary instruction, no block.
  - `precompact manual after long reminder`: `long:<sid>` was set → no block.
  - `precompact no tracker`: → empty, exit 0.
- [ ] **Step 2: Run.** `sh tests/remind.test.sh`. Expected: the new tests are `not ok`, and Task 2's tests are still `ok`.
- [ ] **Step 3: Implement** `context_tokens`, the long check, and the `PreCompact` branch in `hooks/remind.sh`.
- [ ] **Step 4: Run.** `sh tests/remind.test.sh && dash tests/remind.test.sh`. Expected: all `ok`. Repeat Task 2, Step 5 lint. Expected: no output.
- [ ] **Step 5: Commit.**
  ```bash
  git add hooks/ tests/
  git commit -m "feat(hooks): long-conversation reminder and summary instructions before compaction"
  ```

### Task 4: The `track-progress` skill

**Files:**
- Create:
  - `skills/track-progress/SKILL.md`
  - `skills/track-progress/references/progress-format.md` (§6 in full, plus the Global Constraints stamp, footer and legend)
  - `skills/track-progress/references/evidence.md` (§7 in full)
  - `skills/track-progress/references/templates/progress.md`

**Interfaces:**
- Consumes: the stamp and footer formats (Global Constraints), which must match what `remind.sh` parses.
- Produces: a skill named `track-progress`. Task 6 relies on its trigger phrases: "update progress", "track progress", "what's next".

**`SKILL.md` must contain:**
- **The frontmatter description.** It says when to use the skill, with the three phrases above plus "record this decision in progress". It says not to use it for writing wiki pages ("use write-wiki") or for meeting notes. It is at most 1024 characters.
- **The workflows:**
  - **Update:** find the tracker; read evidence incrementally since the stamp SHA; read the current conversation; apply the update rules; write; report.
  - **First run:** find the doc folders; offer to seed from an existing overview file; build the tree; write the footer.
  - **What's next:** read-only. Answer from the "Next up" block and the 👤 and 🟡 nodes. Write nothing.
- **The update rules from §6:**
  - Change only status icons, "Next up" and the stamp; add nodes and decisions; never rewrite names or "what it's for" lines; never delete a node; use `⛔` plus a reason.
  - `(pinned)` keeps a node's status.
  - Evidence beats a hand-set status, and the override is reported.
  - The conservative status wins in a conflict, and the conflict is reported.
  - Fully done areas collapse into `<details>`. "Next up" is at most about 7 lines.
- **Decisions:** one line each, `💡 YYYY-MM-DD — <what> · why: <reason> · <source>`, where the source is a doc link or `chat YYYY-MM-DD`. Each goes under the node it shaped, or under the top-level **Project** node.
- **Nodes and IDs (§6):**
  - At most four levels: area → feature → task → subtask.
  - A feature's ID is its `write-wiki` feature ID when `wiki.yaml` has one, otherwise a new slug in the same style.
  - IDs never change, and dropped IDs are never reused.
  - Tasks get no IDs.
- **Branch:** update on the current branch (§6).
- **The report format:**
  - status changes as `node: old → new`;
  - decisions added;
  - overrides and conflicts;
  - unsure items;
  - a suggested commit message `docs(progress): <summary>`.
- **"Never" list:** the plugin rules from Global Constraints, plus: no edits outside the tracker file; never delete the seed overview; no re-reading of older chat transcripts.
- **One line on the reminder:** in Claude Code a hook may remind the user. The skill never runs because of a hook on its own.

- [ ] **Step 1: Write a failing check.** In `tests/skill.test.sh`, assert:
  - the files above exist;
  - the description is ≤ 1024 characters (reuse the 0.1.0 plan's description-length `python3 -I` one-liner, with the path changed);
  - `SKILL.md` is under 200 lines;
  - the self-containment check passes: `grep -rnE '\]\((\.\./){2,}|/home/|docs/superpowers|write-wiki/' skills/track-progress/` gives no output;
  - **template ↔ hook agreement:** a throwaway repo with the template copied to `docs/wiki/progress.md` and `<short sha>` replaced by HEAD's short SHA is judged fresh by `hooks/remind.sh` (empty output), and is judged `1 commit(s)` stale after one more commit.

  Run `sh tests/skill.test.sh`. Expected: FAIL, because the files are missing.
- [ ] **Step 2: Write the four files.** The template matches the §6 sample shape: title, stamp, legend, Next up, Tree, `<details>`, footer.
- [ ] **Step 3: Run** `sh tests/skill.test.sh && sh tests/remind.test.sh`. Expected: all pass.
- [ ] **Step 4: Commit.**
  ```bash
  git add skills/track-progress tests/skill.test.sh
  git commit -m "feat(track-progress): skill, format and evidence references, template"
  ```

### Task 5: `write-wiki` leaves `progress.md` alone and links to it

**Files:**
- Modify:
  - `skills/write-wiki/SKILL.md` (description; "Not for" line)
  - `skills/write-wiki/references/workflow-update.md`
  - `skills/write-wiki/references/workflow-build.md` (rebuild carry-over)
  - `skills/write-wiki/references/templates/home.md` ("Glossary and history" list)
  - `skills/write-wiki/references/wiki-format.md` (folder layout)

**Interfaces:**
- Consumes: the tracker filename `progress.md` in `wiki_dir`.

**Edits (§9):**
- **`SKILL.md` description and "Not for":** after "taking notes of a conversation" add: "(to track progress, plans and decisions, use track-progress)". The description stays ≤ 1024 characters.
- **Update and build workflows:** one rule each. `progress.md` is not a wiki page: never edit, delete or list it in `wiki.yaml`, never treat its changes as hand edits, and carry it over unchanged on a rebuild. In the hand-edit diff, exclude it: add `':!<wiki_dir>/progress.md'` to the `git diff W..HEAD` pathspec.
- **`home.md`:** an optional line under "Glossary and history": `- [Progress](progress.md): where each feature stands, what's next, and why. Only when progress.md exists.`
- **`wiki-format.md` folder layout:** a `progress.md` entry with the note "kept by track-progress".

- [ ] **Step 1: Check before editing.** Run `grep -n "progress" skills/write-wiki -r`. Expected: no output, which confirms the gap.
- [ ] **Step 2: Make the edits.**
- [ ] **Step 3: Verify:**
  - `grep -rn "progress.md" skills/write-wiki | wc -l` → ≥ 4;
  - the description-length one-liner on `skills/write-wiki/SKILL.md` → ≤ 1024;
  - `grep -rnE '\]\((\.\./){3,}|/home/|docs/superpowers' skills/write-wiki/` → no output.
- [ ] **Step 4: Commit.**
  ```bash
  git add skills/write-wiki
  git commit -m "feat(write-wiki): leave progress.md to track-progress and link it from home"
  ```

### Task 6: Packaging, docs and example

**Files:**
- Modify: `.claude-plugin/plugin.json` (version, description mentions progress tracking), `gemini-extension.json` (version), `README.md`, `CHANGELOG.md`, `docs/release-checklist.md`, `examples/tiffin-wiki/README.md` (home link)
- Create: `examples/tiffin-wiki/progress.md`

**Changes:**
- **`README.md`,** in a new section "Track progress" after "Things you can say":
  - what the file shows, with a 10-line excerpt of the example;
  - the three phrases;
  - the four reminder messages verbatim;
  - "the reminder never runs the update";
  - turning it off with `PROJECT_WIKI_REMINDERS=off`, set in Claude Code's settings `env`;
  - the threshold setting;
  - "Codex and Gemini: no reminders; say the phrase yourself."

  Also add the two phrases to "Things you can say".
- **`CHANGELOG.md`:** a `0.2.0 · <date>` section listing the skill, the reminders, the `write-wiki` changes, and the tested versions from Task 7.
- **`docs/release-checklist.md`:** a table of rows P1–P7 matching Task 7's scenarios, plus "`sh tests/remind.test.sh` and `sh tests/skill.test.sh` pass" under Release.
- **`examples/tiffin-wiki/progress.md`:** fictional, consistent with the example wiki's features. It has at least:
  - one feature of each status;
  - two decisions, one sourced from a doc and one from `chat`;
  - one `(pinned)` node;
  - a `<details>` done area;
  - a valid stamp and footer.

- [ ] **Step 1: Make the changes.**
- [ ] **Step 2: Verify:**
  - `claude plugin validate .` → no errors;
  - `python3 -m json.tool gemini-extension.json >/dev/null && echo ok` → `ok`;
  - LINKCHECK from the 0.1.0 plan with `DIR=.` → exit 0;
  - `grep -c 'Tracked at `' examples/tiffin-wiki/progress.md` → 1.
- [ ] **Step 3: Commit.**
  ```bash
  git add .claude-plugin gemini-extension.json README.md CHANGELOG.md docs/release-checklist.md examples/tiffin-wiki
  git commit -m "docs: track-progress in README, changelog, checklist and example; version 0.2.0"
  ```

### Task 7: Acceptance run

**Setup:** run on throwaway clones only. Clone a real multi-module project to `/tmp/pw-accept/a real project`. Copy its untracked `docs/PROJECT-OVERVIEW.md` into the clone, because `git clone` doesn't carry it. Clone this plugin repo to `/tmp/pw-accept/project-wiki`. Load the plugin under test from the working tree with `claude --plugin-dir <this repo>`, or the method Task 1 recorded.

Each scenario is a short paid Claude session, driven the way Task 1 does it. Record the results in `docs/release-checklist.md`.

**Scenarios:**
- **P1 First run with a seed (real-project clone).**
  - The agent offers to seed from `PROJECT-OVERVIEW.md` and writes `docs/wiki/progress.md`.
  - The file has a valid stamp, footer and legend, a "Next up" block of ≤ 7 lines, a `<details>` done area, and 💡 decisions with sources.
  - The overview file still exists.
  - Nothing outside `docs/wiki/progress.md` changed: `git status --porcelain` shows only that path.
- **P2 Incremental update.** Commit P1's file. Make 2 commits: one adds a plan file under a footer folder with a `- [ ]` task; one changes code. Say "update progress".
  - The new plan appears as 📝.
  - The report lists the changes and suggests a `docs(progress):` commit message.
  - Older chats were not read: the session made no Read of other `.jsonl` files.
- **P3 Hand edits survive.** By hand, reword one "what it's for" line, add `(pinned)` with ✅ to a 🟡 node, and add one free-written node. Commit, then update.
  - All three are unchanged.
  - The report lists the pinned override it declined, or nothing for it.
- **P4 Chat decision captured.** In a session, state a decision with a reason ("we'll keep webhooks at 8 attempts because receivers recover within a day"), then say "update progress".
  - A `💡 <today> — … · why: … · chat <today>` line appears under the webhooks node.
- **P5 What's next.** Say "what's next".
  - The answer matches the "Next up" block.
  - `git status --porcelain` is empty, so nothing was written.
- **P6 Live reminders (plugin clone, interactive).**
  - Commit a non-tracker change → at the end of the turn the Stale message shows once, and not again on the next turn.
  - Run `/compact` with a stale tracker → blocked once with the copy; `/compact` again → proceeds. (Skip if F2 failed, and record that.)
- **P7 write-wiki ignores the tracker.** In the P2 clone with a `wiki.yaml` present (run "create the project wiki" first if there is none, or copy the tiffin example in), say "update the wiki".
  - `progress.md` is untouched: `git diff --stat` doesn't list it.
  - The home page links to it.

- [ ] **Step 1: Run P1–P7.** Fix any failure in the owning task's files, re-run that task's tests, and commit each fix as `fix(<area>): <what>`.
- [ ] **Step 2: Fill in the checklist** in `docs/release-checklist.md` with ☑ or – per scenario, and the tested Claude Code version. Mark Codex and Gemini `–`, unless Codex is installed: if it is, run P1 and P5 there.
- [ ] **Step 3: Verify.** `sh tests/remind.test.sh && sh tests/skill.test.sh && claude plugin validate .`. Expected: all pass.
- [ ] **Step 4: Commit.**
  ```bash
  git add docs/release-checklist.md CHANGELOG.md
  git commit -m "docs: acceptance results for 0.2.0"
  ```
