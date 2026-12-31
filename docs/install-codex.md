# Install project-wiki in Codex CLI

Codex loads skills from `~/.agents/skills/`. The skills are the
`skills/write-wiki`, `skills/track-progress` and `skills/overlook` folders of this repository.
Codex has no hooks, so track-progress gives no reminders there.

## Install

macOS and Linux:

```bash
git clone https://github.com/fcat97/project-wiki.git ~/.local/share/project-wiki
mkdir -p ~/.agents/skills
ln -s ~/.local/share/project-wiki/skills/write-wiki ~/.agents/skills/write-wiki
ln -s ~/.local/share/project-wiki/skills/track-progress ~/.agents/skills/track-progress
ln -s ~/.local/share/project-wiki/skills/overlook ~/.agents/skills/overlook
```

Windows (PowerShell):

```powershell
git clone https://github.com/fcat97/project-wiki.git "$env:LOCALAPPDATA\project-wiki"
New-Item -ItemType Directory -Force "$HOME\.agents\skills" | Out-Null
New-Item -ItemType Junction -Path "$HOME\.agents\skills\write-wiki" -Target "$env:LOCALAPPDATA\project-wiki\skills\write-wiki"
New-Item -ItemType Junction -Path "$HOME\.agents\skills\track-progress" -Target "$env:LOCALAPPDATA\project-wiki\skills\track-progress"
New-Item -ItemType Junction -Path "$HOME\.agents\skills\overlook" -Target "$env:LOCALAPPDATA\project-wiki\skills\overlook"
```

Start a new Codex session so the skills are picked up. `/skills` should list
`write-wiki`, `track-progress` and `overlook`.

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
rm ~/.agents/skills/write-wiki ~/.agents/skills/track-progress ~/.agents/skills/overlook
rm -rf ~/.local/share/project-wiki
```

Wikis already written stay in your projects.
