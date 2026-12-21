# Where status comes from

Status is worked out from evidence, never guessed. Each status below names the evidence that gives it.

| Evidence | Status |
|---|---|
| A design, spec, proposal or plan exists in the doc folders | 📝 planned |
| A plan with some checkboxes ticked, or commits for its tasks on a branch not yet merged to the default branch | 🟡 in progress |
| The work is merged to the default branch, or all of a plan's checkboxes are ticked and merged | ✅ done |
| Deferred review findings, open questions, or "later" items in docs or the conversation | ⏳ pending |
| Steps the docs or the conversation say only the owner can do (deploy, test on a device, sign up for a service) | 👤 needs you |
| The work was abandoned or replaced, in docs or the conversation | ⛔ dropped |
| The current conversation, when the user runs this skill | 💡 decisions, plus any of the above |

## Reading incrementally

On an update, read only what changed since the stamp's SHA (`S`):

- `git log --oneline S..HEAD` gives the commits: their messages name plans, tasks and features.
- `git diff --name-status S..HEAD -- <doc folders>` gives docs added, changed or removed since the last update.
- `git status --porcelain -- <doc folders>` gives uncommitted docs.
- **Plan checkboxes:** read only the plans that changed.
- **Branches:** `git branch --no-merged <default branch>` shows work in flight, and `git log <default>..<branch> --oneline` shows each branch's commits.
- **The current conversation,** or its summary if it was summarised.

The default branch is `git symbolic-ref --short refs/remotes/origin/HEAD` when a remote exists. Otherwise it is whichever of `main` or `master` exists.

If `S` is not in the current branch's history (after a rebase, a squash, or a branch switch), read the full history of the doc folders and the last 100 commits instead, and say so in the report.

## First run

Read everything: all doc folders, `git log --oneline` (the whole history), all branches, `wiki.yaml` if present, and the seed overview if the user agreed to use it.

## Plans whose checkboxes are never ticked

Many workflows execute a plan without ticking its checkboxes. When a plan's commits are merged to the default branch, the work is ✅, even if every box is still unticked. Unticked boxes count as "not started" only when the plan has no commits yet.

## When evidence conflicts

Pick the more conservative status (🟡 over ✅, ⏳ over ✅, 📝 over 🟡) and list the conflict in the report, with both sources. Examples:

- **A plan's checkboxes are all ticked, but a review reopened an item.** The task becomes 🟡, and the reopened item gets ⏳.
- **A doc says "done", but the branch isn't merged.** It stays 🟡.

## Decisions in the conversation

A decision is a choice with a reason that someone made: what to build, what not to build, which way to do it. Capture:

- choices the owner made, even in passing ("keep it", "drop that", "go with option 1");
- rulings made during plan execution or review, with their reasons;
- items deferred for later, which become ⏳ nodes, not decisions.

Don't capture:

- questions that were asked but never answered;
- options that were listed but never chosen;
- routine steps.

When the conversation only implies a reason, write the reason you inferred and list the decision under "Unsure" in the report.
