# Install project-wiki in Gemini CLI

> [!NOTE]
> project-wiki 0.1.0 has not been tested in Gemini CLI or its successor,
> Antigravity CLI. If your CLI can't install this repository as an extension,
> copy the `skills/write-wiki` folder into its skills directory instead.
> Reports of what works are welcome as issues.

## Install

```bash
gemini extensions install https://github.com/fcat97/project-wiki
```

Gemini CLI needs `git` for this. On first use it asks for your consent to
activate the `write-wiki` skill; approve it.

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
