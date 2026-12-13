# Install project-wiki in Claude Code

## Install

Add the marketplace, then install:

```
/plugin marketplace add fcat97/project-wiki
/plugin install project-wiki@project-wiki
```

On Claude Code 2.1.275 or later you can do it in one step:

```
/plugin install project-wiki --marketplace fcat97/project-wiki
```

Restart Claude Code (or run `/reload-plugins`) so the skill loads.

## First run

Open Claude Code in your project's folder and say **document this project as
a wiki**. You'll see an outline of the features it found; change anything you
like, approve it, and the wiki is written to `docs/wiki/`. Commit it before
your next update.

To call the skill explicitly, use `/project-wiki:write-wiki`.

## Let it read its own rules (recommended)

Claude Code installs plugins under `~/.claude/plugins/cache/`, outside your
project, so the first time the skill reads its rules you may be asked for
permission. To allow it once and for all, add this to `permissions.allow` in
`~/.claude/settings.json`:

```json
{ "permissions": { "allow": ["Read(~/.claude/plugins/cache/project-wiki/**)"] } }
```

## Update

From your shell:

```bash
claude plugin update project-wiki@project-wiki
```

Or open `/plugin`, go to the **Installed** tab and choose **Update now**.

## Uninstall

```bash
claude plugin uninstall project-wiki@project-wiki
```

Wikis already written stay in your projects.
