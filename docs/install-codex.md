# Install project-wiki in Codex CLI

Codex loads skills from `~/.agents/skills/`. The skill is the
`skills/write-wiki` folder of this repository.

## Install

macOS and Linux:

```bash
git clone https://github.com/fcat97/project-wiki.git ~/.local/share/project-wiki
mkdir -p ~/.agents/skills
ln -s ~/.local/share/project-wiki/skills/write-wiki ~/.agents/skills/write-wiki
```

Windows (PowerShell):

```powershell
git clone https://github.com/fcat97/project-wiki.git "$env:LOCALAPPDATA\project-wiki"
New-Item -ItemType Directory -Force "$HOME\.agents\skills" | Out-Null
New-Item -ItemType Junction -Path "$HOME\.agents\skills\write-wiki" -Target "$env:LOCALAPPDATA\project-wiki\skills\write-wiki"
```

Start a new Codex session so the skill is picked up. `/skills` should list
`write-wiki`.

## First run

In your project's folder, say **document this project as a wiki**, or type
`$write-wiki`. Approve the outline it shows you, and the wiki is written to
`docs/wiki/`. Commit it before your next update.

## Update

```bash
git -C ~/.local/share/project-wiki pull
```

## Uninstall

```bash
rm ~/.agents/skills/write-wiki
rm -rf ~/.local/share/project-wiki
```

Wikis already written stay in your projects.
