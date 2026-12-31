# Install project-wiki in Gemini CLI

> [!NOTE]
> project-wiki has not been tested in Gemini CLI or its successor,
> Antigravity CLI. If your CLI can't install this repository as an extension,
> copy `skills/write-wiki`, `skills/track-progress` and `skills/overlook` into its skills directory instead.
> Reports of what works are welcome as issues.

## Install

```bash
gemini extensions install https://github.com/fcat97/project-wiki
```

Gemini CLI needs `git` for this. On first use it asks for your consent to
activate each skill (`write-wiki`, `track-progress`, `overlook`); approve it.

## First run

In your project's folder, say **document this project as a wiki**. Approve
the outline it shows you, and the wiki is written to `docs/wiki/`. Commit it
before your next update.

## Update

```bash
gemini extensions update project-wiki
```

## Uninstall

```bash
gemini extensions uninstall project-wiki
```

Wikis already written stay in your projects.
