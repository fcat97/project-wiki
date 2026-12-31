# Before you write: three safety checks

Every run that changes the wiki does these first: build, continue, add technical
pages, update, elaborate, move and rebuild. A first build needs only check 1.

`WIKI` is the wiki folder.

## 1. List the protected files

Do this **before opening, searching or diffing anything**. In an unlocked clone,
encrypted files are plain text on disk and tracked by git, so "is it committed?"
protects nothing. Protected files are:

1. every path with an encryption filter in any `.gitattributes`
   (`filter=git-crypt`, `filter=sops` or similar);
2. config files that `.gitignore` ignores (`.env`, `.dev.vars`,
   `local.properties`, keystores);
3. whatever git says: `.env*` other than `*.example`, `*.pem`, `*.key`, `*.jks`,
   `*.p12`, service-account JSON files, and files encrypted with `sops` or
   `ansible-vault`.

**Never open, print, search inside, diff or link to them**, not even to read the
names in them. Add `':(exclude)<path>'` for each one to every `git diff`, `git show`
and `git grep` that prints content, and exclude them from other searches. Give
the list to every subagent. A page may say that such a file exists and who can give
access to it.

## 2. The wiki must be committed

Run `git status --porcelain -- WIKI ':(exclude)WIKI/progress.md' ':(exclude)WIKI/overlook.html'`. If anything is
listed, stop and ask the user to commit it (or discard it, if they don't want
it). Git history is how people's edits are told apart from the skill's own text.
The one exception is an unfinished build that was never committed: ask whether they
edited any of it by hand, then continue.

## 3. Find people's edits

1. `W = git log -1 --format=%H -G'^written:' -- WIKI/wiki.yaml` is the last commit
   written by this skill. (For `format: 1`, see `workflow-migrate.md`.)
2. `git diff W..HEAD -- WIKI ':(exclude)WIKI/wiki.yaml' ':(exclude)WIKI/progress.md' ':(exclude)WIKI/overlook.html'`
   shows what people changed since.
3. Note every edited section. **When you write**, in this same run, set
   `by_hand: true` on each one in `wiki.yaml`, whether or not you touch its page. An
   edit to a page's opening text goes on the topic's own entry; an edit to the
   home page, glossary or changelog goes in `by_hand_pages`. Give a new "Team notes"
   heading its ID and entry too.
4. The diff above leaves `wiki.yaml` out. Find people's corrections to connections as
   `connections.md`, "People's corrections", describes.
5. A page a person **deleted** isn't an edit: name it in the plan, and ask whether to
   restore or retire it.

Edited text is now everything found here **plus** everything already flagged. Keep
it exactly as it is, unless the code behind it changed (see the update workflow).
Quote any edited text you replace in your report. On pages in `by_hand_pages`, keep
people's wording, but stamps, feature map entries, new terms and new changelog
entries may still change.

**Then raise `written` by 1** when you write, in every run without exception.
