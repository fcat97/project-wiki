# project-wiki Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build project-wiki, an instructions-only agent skill (`write-wiki`) that reads a codebase and its docs and writes a business-level, git-versioned, incrementally updatable wiki for new developers and product managers. It is packaged for Claude Code, Codex CLI and Gemini CLI.

**Architecture:** One provider-neutral skill folder (`skills/write-wiki/`) holds `SKILL.md`, workflow references (build, update, elaborate), format references and templates. It references nothing outside itself. Thin host wrappers point at it. A fictional example wiki shows the output; human docs explain install and the format. No runtime code ships.

**Tech Stack:** Markdown, Mermaid, SVG, YAML, JSON manifests. Python 3 and git are used only for the throwaway verification commands in this plan; none of that is committed.

**Spec:** `docs/superpowers/specs/2026-12-13-project-wiki-design.md`. Read it in full before any task. Section numbers below refer to it.

## Global Constraints

- Repo/plugin/extension identifier `project-wiki`; skill name `write-wiki` (working names, spec §11). Licence MIT, copyright holder `fcat97`. Version `0.1.0`.
- Separate from JotIt: no files, links or references to JotIt paths. Writing principles may be similar, but the text is this repo's own.
- Approach A: no scripts, MCP server or runtime dependencies in anything shipped. The agent may run `git` and read files.
- `skills/write-wiki/**` must not link or refer to any path outside `skills/write-wiki/`.
- The output renders with no build step on GitHub, GitLab and Obsidian. That means relative `.md` links with descriptive text, no `[[wikilinks]]`, Mermaid for diagrams, SVG images for wireframes, and ISO dates `YYYY-MM-DD`.
- Default wiki location `docs/wiki/`; manifest `docs/wiki/wiki.yaml`.
- Code policy (spec §2): the default is no code. Class/file names are pointers with one line on their role. An excerpt appears only when extremely needed, is at most ~5 lines, and comes with a sentence saying why it's there.
- Inferred intent is tagged `*(unconfirmed)*` inline.
- Section IDs (spec §6.5): dotted lowercase `[a-z0-9-]` segments, services prefixed `svc.`. They are shown as inline code at the end of the heading, never changed, and never reused.
- The default first build is summary level: about 10–40 feature pages, one diagram per main flow, a wireframe per main screen.
- On update, code wins over hand edits, and the old text is quoted in the report. "Team notes" sections are never edited.
- The skill never writes to `CLAUDE.md`, `AGENTS.md` or `GEMINI.md`, and never commits, pushes or publishes. Nothing is written before the user approves the outline, update plan, or elaborate preview.
- Example content is fictional; no real companies.
- Acceptance runs only on **scratch clones** in the session scratchpad. Never write a wiki into the user's real project repos.

### Decisions this plan fixes (spec left them to the builder)

**`wiki.yaml` schema (format 1):**

```yaml
format: 1
source:
  commit: <full 40-char SHA the wiki describes>
  date: YYYY-MM-DD
wiki_dir: docs/wiki
doc_sources: [README.md, docs/prd-checkout.md]
features:
  - id: checkout
    title: Checkout
    area: Ordering
    page: features/ordering/checkout.md
    code: ["app/src/checkout/**", "services/order/src/checkout/**"]
    services: [svc.order]
    sections:
      - {id: checkout.journey, heading: User journey}
      - {id: checkout.saved-cards, heading: Saved cards, elaborated: true}
services:
  - id: svc.order
    title: Order service
    page: services/order.md
    code: ["services/order/**"]
    sections: [{id: svc.order.calls, heading: What it calls}]
retired_ids: [checkout.coupons]
```

**Standard section ID suffixes on feature pages:** the H1 carries the feature ID. The fixed suffixes are `.brief`, `.journey`, `.screens`, `.flow`, `.rules`, `.related`, `.where`, `.sources`, `.open-questions`, `.team-notes`. A sub-feature is an H2 `<feature>.<sub-slug>`, and its own subsections are H3 `<feature>.<sub-slug>.<suffix>`. Service pages use `.responsibility`, `.features`, `.calls`, `.called-by`, `.dependencies`, `.where`.

**Heading format:** ``## User journey `checkout.journey` ``. **Version line** under the H1: `*Last updated at commit `a1e6c86` (2026-12-13).*`

**Hand-edit detection:** `W = git log -1 --format=%H -G'^\s+commit:' -- <wiki_dir>/wiki.yaml` is the last wiki-generation commit. Hand edits are `git diff W..HEAD -- <wiki_dir> ':!<wiki_dir>/wiki.yaml'`. The code diff is `git diff -M --name-status <source.commit>..HEAD -- . ':!<wiki_dir>'`.

**Elaborate split threshold:** if an elaborated section would exceed ~80 lines, it moves to `features/<area>/<feature>/<sub-slug>.md`. **Sub-feature page threshold:** a sub-feature needing more than one diagram, or more than ~60 lines, gets its own page in the same folder. **Subagent batching:** one subagent per feature; features under ~20 lines of expected output are batched in threes.

**Shared verification commands** (run from repo root against a directory `$DIR`):

```bash
# LINKCHECK: every relative .md and image link resolves; exit 1 if any broken
python3 -I - "$DIR" <<'EOF'
import re,sys,pathlib
root=pathlib.Path(sys.argv[1]); bad=0
for f in root.rglob("*.md"):
    for m in re.finditer(r"\]\(([^)#\s]+\.(?:md|svg|png))(#[^)]*)?\)", f.read_text()):
        t=m.group(1)
        if t.startswith(("http://","https://")): continue
        if not (f.parent/t).resolve().exists(): print("BROKEN",f,t); bad=1
sys.exit(bad)
EOF

# IDCHECK: every H1-H3 on feature/service pages ends with `id`; ids unique,
# all in wiki.yaml, none retired. Needs PyYAML; if missing, use a scratch venv.
python3 -I - "$DIR" <<'EOF'
import re,sys,pathlib,yaml
root=pathlib.Path(sys.argv[1]); m=yaml.safe_load((root/"wiki.yaml").read_text())
known=set(); 
for e in m.get("features",[])+m.get("services",[]):
    known.add(e["id"]); known|={s["id"] for s in e.get("sections",[])}
retired=set(m.get("retired_ids",[])); seen=set(); bad=0
for f in list(root.glob("features/**/*.md"))+list(root.glob("services/*.md")):
    for line in f.read_text().splitlines():
        if not re.match(r"#{1,3} ",line): continue
        g=re.search(r"`([a-z0-9.-]+)`\s*$",line)
        if not g: print("NOID",f,line); bad=1; continue
        i=g.group(1)
        for msg,cond in (("DUP",i in seen),("UNKNOWN",i not in known),("RETIRED",i in retired)):
            if cond: print(msg,f,i); bad=1
        seen.add(i)
sys.exit(bad)
EOF

# SVGCHECK: every SVG parses and has a background rect
for f in $(find "$DIR" -name '*.svg'); do python3 -I -c "import sys,xml.etree.ElementTree as E;r=E.parse(sys.argv[1]).getroot();assert any(c.tag.endswith('rect') for c in r),'no bg rect'" "$f" || echo "BAD $f"; done

# MERMAIDCHECK (best effort): if `npx` is available, extract each ```mermaid block
# to a scratch .mmd and run `npx -y @mermaid-js/mermaid-cli@11.4.2 -i x.mmd -o x.svg`.
# Any parse error = FAIL. If npx is unavailable, inspect by eye and say so.

# CODECHECK: list fenced non-mermaid code blocks for manual review against the code policy
grep -rn '^```[a-z]*$' "$DIR" --include=*.md | grep -v mermaid
```

## Review Focus

1. **Repository state that breaks the diff.** These are uncommitted changes, a detached HEAD, a shallow clone, a recorded commit missing after a rebase, and a directory that isn't a git repo. Each case must produce a clear message (warn, offer a rebuild, or stop), never a guessed update. Pinned in Task 5 (workflow checklist) and Task 9 (S6, S7, S10).
2. **Files renamed or moved between commits.** These must remap manifest code paths, not show up as one feature deleted plus a new one. Pinned in Task 5 (update workflow uses `-M` renames) and Task 9 (S4).
3. **Secrets in code or config** (API keys, tokens, connection strings). They must never be copied into the wiki, even in an "extremely needed" excerpt. Pinned in Task 2 (code policy), Task 5 (self-check), and Task 9 (S9).
4. **Humans touching headings.** A renamed heading keeps its ID. A new hand-added heading without an ID gets one assigned on the next update. An ID label deleted by hand is restored from the manifest. Pinned in Task 5 (update workflow) and Task 9 (S5).
5. **A very large project** whose natural feature list is far over 40. The outline must group features into areas and stay at summary level, not produce hundreds of pages or run out of context. Pinned in Task 4 (survey guide) and Task 9 (S3 uses the largest available project).

---

### Task 1: Repository scaffold

**Files:**
- Create: `.gitignore`, `LICENSE`, `CHANGELOG.md`, `README.md` (stub)
- Existing: the spec and this plan

**Interfaces:**
- Produces: a new git repo named `project-wiki` on branch `main`.

- [ ] **Step 1:** `git init -b main` in the repo root.
- [ ] **Step 2:** Write the following:
  - `LICENSE`: MIT, `Copyright (c) 2026 fcat97`.
  - `.gitignore`: `.DS_Store`, `.obsidian/workspace*`, `*.swp`.
  - `CHANGELOG.md`: Keep a Changelog header plus `## Unreleased`.
  - `README.md` stub: title, tagline *"A wiki of your project that new teammates can actually read."*, "work in progress".
- [ ] **Step 3: Verify.** Run: `git status --short`. Expected: the four files plus `docs/` untracked.
- [ ] **Step 4: Commit:** `git add -A && git commit -m "chore: scaffold project-wiki with design spec and plan"`

### Task 2: Wiki format reference, manifest reference, templates

**Files:**
- Create: `skills/write-wiki/references/wiki-format.md`, `skills/write-wiki/references/manifest.md`
- Create: `skills/write-wiki/references/templates/home.md`, `feature.md`, `service.md`, `glossary.md`, `changelog.md`, `wiki.yaml`

**Interfaces:**
- Produces: template headings and ID suffixes exactly as in Global Constraints.
- `wiki-format.md` sections (Task 5 links to these anchors): `## Folder layout`, `## Home page`, `## Feature pages`, `## Service pages`, `## Section IDs`, `## Version stamps`, `## Certainty and sources`, `## Code policy`, `## Team notes`, `## Changelog`.
- `manifest.md` sections: `## Schema`, `## Code paths`, `## Section entries`, `## Retired IDs`.

- [ ] **Step 1: Write the templates.** Use spec §6.1 (home: summary, version stamp with the `git rev-list --count <sha>..HEAD` hint, feature map, service map, "How to read this wiki" explaining `*(unconfirmed)*` and IDs), §6.2 (feature page order, with every heading carrying an ID placeholder like `` `<feature>.journey` ``), and §6.3 (service). Placeholders are `<angle-bracket descriptions>`, and optional sections are marked `<!-- optional: omit if empty -->`. `wiki.yaml` is the schema from Global Constraints with placeholder values.
- [ ] **Step 2: Write `wiki-format.md`.** Rewrite spec §6.1–6.5, §7.3 and §9.1 as rules an agent applies, each section ending in a `**Checklist**` of imperative one-liners. `## Code policy` covers the default of no code, the ~5-line excerpt limit with a reason, no secrets ever (Review Focus 3), and no code in "Where it lives". `## Section IDs` covers the ID rules, standard suffixes, how a renamed heading keeps its ID, assigning IDs to hand-added headings, and restoring a deleted ID label from the manifest (Review Focus 4).
- [ ] **Step 3: Write `manifest.md`** from spec §7.1 and the schema in Global Constraints. Include how to choose code paths (folder globs, not individual files where possible) and how to update paths after renames.
- [ ] **Step 4: Verify self-containment.** Run: `grep -rnE '\]\((\.\./){3,}|/home/|docs/superpowers|jotit' skills/write-wiki/`. Expected: no output.
- [ ] **Step 5: Verify the template IDs.** Run: `grep -c '`<feature>\.' skills/write-wiki/references/templates/feature.md`. Expected: ≥ 10 (one per standard section).
- [ ] **Step 6: Commit:** `git add skills && git commit -m "feat(skill): add wiki format, manifest reference and templates"`

### Task 3: Writing standard and diagrams/wireframes guide

**Files:**
- Create: `skills/write-wiki/references/writing-standard.md`, `skills/write-wiki/references/diagrams-and-wireframes.md`, `skills/write-wiki/references/templates/wireframe.svg`

**Interfaces:**
- Produces: `writing-standard.md` with `## The rules`, `## Before and after`, `## Self-check`. `diagrams-and-wireframes.md` with `## Mermaid diagrams`, `## Request flows`, `## Service maps`, `## Wireframes`.

- [ ] **Step 1: Write `writing-standard.md`** from spec §9.2. Include two before/after pairs: an agent-style feature description full of class names and code turned into a PM-readable brief, and a guessed purpose stated as fact turned into a properly tagged `*(unconfirmed)*` sentence. The self-check asks: *could a PM new to this product explain what this feature does and for whom? Could a new developer say which files to open first? Is every guess tagged?*
- [ ] **Step 2: Write `diagrams-and-wireframes.md`** from spec §6.4. It covers:
  - Mermaid types per use: flowchart for journeys, sequence for request→response, graph for service maps.
  - At most ~15 nodes per diagram; a one-sentence takeaway under each.
  - Sequence diagrams include the main failure path.
  - Wireframe rules: a 360×640 viewBox for mobile and 1280×800 for web, grey boxes, real UI strings, a white background `<rect>` first, no external fonts or images, and the caption "Sketch, not pixel-accurate."
  - Deeplink sources per platform (cross-reference to the project-kinds guide).
- [ ] **Step 3: Write `templates/wireframe.svg`:** a minimal mobile screen skeleton (header, list, primary button) following those rules.
- [ ] **Step 4: Run** `DIR=skills/write-wiki/references/templates SVGCHECK`. Expected: no `BAD` lines.
- [ ] **Step 5: Run** the Task 2 Step 4 self-containment check. Expected: no output.
- [ ] **Step 6: Commit:** `git commit -m "feat(skill): add writing standard and diagram/wireframe guide"` (add the new files first)

### Task 4: Project-kinds survey guide

**Files:**
- Create: `skills/write-wiki/references/project-kinds.md`

**Interfaces:**
- Produces: sections `## Detecting the kind`, `## Frontend`, `## Backend`, `## Microservices in one repo`, `## Service in its own repo`, `## Other projects`, `## Finding existing docs`, `## Sizing the outline`.

- [ ] **Step 1: Write it** from spec §8 and §9.1.
  - Each kind lists concrete signals: manifest files, router configs, `AndroidManifest.xml` intent filters, iOS `apple-app-site-association`/entitlements, web router files, controllers/handlers, OpenAPI specs, message topics, docker-compose/k8s/Helm for service topology, and outgoing HTTP/gRPC clients.
  - Each kind also lists what becomes a feature and what becomes a sub-feature.
  - `## Finding existing docs` lists README, `docs/`, ADRs, PRDs, OpenAPI files, and comments that explain intent.
  - `## Sizing the outline` gives the summary-level default and how to group a large project into areas so it stays at 10–40 pages (Review Focus 5). It also says to survey from structure, routes and manifests without reading every file.
- [ ] **Step 2: Verify** self-containment (Task 2 Step 4). Expected: no output.
- [ ] **Step 3: Commit:** `git add skills && git commit -m "feat(skill): add project-kinds survey guide"`

### Task 5: SKILL.md and the three workflows

**Files:**
- Create: `skills/write-wiki/SKILL.md`
- Create: `skills/write-wiki/references/workflow-build.md`, `workflow-update.md`, `workflow-elaborate.md`

**Interfaces:**
- Consumes: all reference paths and anchors from Tasks 2–4.
- Produces: frontmatter `name: write-wiki` and a `description:` of at most 1024 characters. `SKILL.md` headings: `## When to use`, `## Pick the workflow`, `## Rules that always apply`, `## Never`. Each workflow file ends with `## Self-check` and `## Report`.

- [ ] **Step 1: Write the `SKILL.md` description.** It names the triggers from spec §5.1 ("document this project as a wiki", "create the project wiki", "update the wiki", "update the wiki for <feature>", "elaborate `<id>`"). It says the skill does not apply to editing a README, writing API reference docs, or taking session notes.
- [ ] **Step 2: Write the `SKILL.md` body.**
  - The workflow is chosen by state: is there a `wiki.yaml`? Does the request mention an ID? A "create" request when a wiki already exists becomes an update unless the user explicitly asks for a rebuild.
  - Always-rules: the code policy, the certainty tag, IDs, writing first for product managers, and getting approval before writing.
  - It links to the references instead of repeating them, and tells the agent to read the needed references before starting.
  - If the references can't be read, tell the user once how to allow reading the skill folder on their host.
  - Keep it under 200 lines.
- [ ] **Step 3: Write `workflow-build.md`** (spec §5.2, §10). It is a numbered checklist:
  - Git checks: not a repo → stop; detached HEAD or uncommitted changes → warn that the wiki describes the committed `HEAD`.
  - Survey (project-kinds guide), then propose the outline. Outline format: area → feature (proposed ID, one sentence) → sub-features, plus services and the page list. Wait for approval.
  - Write: one subagent per feature where the host supports it (batching from Global Constraints), each given the outline entry, code paths, templates, writing standard and code policy. Without subagents, write sequentially.
  - The main agent writes the home page, glossary, changelog and `wiki.yaml`, with the full `HEAD` SHA as the source commit.
  - Explicit rebuild: carry over Team notes and confirmed statements (spec §7.3).
  - `## Self-check` = spec §9.3 plus "no secrets" plus "summary level unless the user asked otherwise".
  - `## Report` = pages written, number of unconfirmed statements, contradictions, and a suggested commit message `docs(wiki): build wiki at <short sha>`.
- [ ] **Step 4: Write `workflow-update.md`** (spec §7.2–7.3), following the algorithm in Global Constraints:
  - The wiki folder must be clean, otherwise stop.
  - If the recorded commit is missing (`git cat-file -e <sha>^{commit}` fails), offer a rebuild.
  - Diff with renames: renames remap manifest paths and don't count as deletes (Review Focus 2).
  - Map changed paths to features. Unmatched paths: new feature, existing feature, or irrelevant. Deleted feature code: propose removal and retire its IDs.
  - Find hand edits since `W`. Code wins on affected sections, with the old text quoted in the report. Never touch Team notes.
  - ID maintenance (Review Focus 4). Elaborated sections keep their depth.
  - Show the update plan and get approval before writing.
  - Bump the stamps and add a changelog entry in product terms.
  - If nothing relevant changed, offer a stamp-only bump.
  - Also handles the single-feature form "update the wiki for <feature>".
- [ ] **Step 5: Write `workflow-elaborate.md`** (spec §6.6):
  - Resolve the ID. If it's unknown or retired, list the three closest IDs. If the name is ambiguous, ask.
  - Freshness check: `git diff --name-only <source.commit>..HEAD -- <feature code paths>`.
  - Write the deeper section, applying the split threshold from Global Constraints. When split, the original ID becomes a summary with a link, and new sections get child IDs.
  - Preview the full text and get approval.
  - Set `elaborated: true`, add a changelog line, and run the self-check.
- [ ] **Step 6: Validate.** Run: `wc -l skills/write-wiki/SKILL.md`. Expected: under 200. Run: `python3 -I -c "import sys,re;t=open(sys.argv[1]).read();d=re.search(r'description: >-\n((?:  .*\n)+)',t).group(1);print(len(' '.join(d.split())))" skills/write-wiki/SKILL.md`. Expected: ≤ 1024.
- [ ] **Step 7: Verify** self-containment (Task 2 Step 4). Expected: no output. Check by eye that every `references/...` link in `SKILL.md` and the workflows resolves: `DIR=skills/write-wiki LINKCHECK` exits 0.
- [ ] **Step 8: Commit:** `git add skills && git commit -m "feat(skill): add write-wiki SKILL.md and build/update/elaborate workflows"`

### Task 6: Example wiki

**Files:**
- Create: `examples/tiffin-wiki/`, a hand-written example of the output for a fictional product, **Tiffin**. Tiffin is an office lunch-ordering product in a monorepo with a mobile app, an order service, and a kitchen service. The example covers frontend, backend and microservices in one place.
  - `README.md`, `glossary.md`, `CHANGELOG.md` (two update entries), `wiki.yaml`
  - `features/ordering/place-order.md` (cross-service: sequence diagram across app → order service → kitchen service; sub-feature "Saved favourites"; one `*(unconfirmed)*` statement; one doc/code contradiction; a Team notes section)
  - `features/ordering/order-tracking.md` (deeplink `tiffin://orders/{id}`; one justified ~3-line excerpt showing the deeplink pattern; one sub-feature with an elaborated, split-out page `features/ordering/order-tracking/delay-alerts.md`)
  - `features/kitchen/daily-menu.md` (backend scheduled job: trigger → result flow)
  - `services/order.md`, `services/kitchen.md`
  - `assets/wireframes/menu.svg`, `assets/wireframes/order-status.svg`
  - `wiki.yaml` lists one retired ID

**Interfaces:**
- Consumes: Task 2 templates and IDs, Task 3 writing and wireframe rules.
- Produces: the canonical example that Task 8 docs link to and quote.

- [ ] **Step 1: Write the example** as listed. The home page has a service map in Mermaid and a version stamp at a made-up SHA.
- [ ] **Step 2: Run** `DIR=examples/tiffin-wiki` LINKCHECK, IDCHECK, SVGCHECK and MERMAIDCHECK. Expected: all pass (or MERMAIDCHECK marked "checked by eye" if npx is unavailable).
- [ ] **Step 3: Run CODECHECK.** Expected: exactly one non-Mermaid code block (the deeplink excerpt), and it has a reason sentence next to it.
- [ ] **Step 4: Reader check.** Dispatch a fresh subagent that hasn't seen the spec, giving it only `examples/tiffin-wiki/`. Ask:
  - What does Tiffin do, and for whom?
  - What happens after someone places an order, and which services are involved?
  - Which statements are unconfirmed?
  - Which file would a developer open first for order tracking?
  - What text would you paste to ask an LLM to expand the delay-alerts section?

  Expected: all answers correct. Otherwise revise and repeat.
- [ ] **Step 5: Commit:** `git add examples && git commit -m "docs: add Tiffin example wiki"`

### Task 7: Host packaging

**Files:**
- Create: `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `gemini-extension.json`

**Interfaces:**
- Produces: Claude marketplace `project-wiki`, plugin `project-wiki`, version `0.1.0`. Explicit triggers: Claude `/project-wiki:write-wiki`, Codex `$write-wiki`.

- [ ] **Step 1: Check the current manifest schemas** in the official docs: Claude Code plugins and marketplaces, Gemini CLI extensions, and Codex skills (on this machine Codex reads `~/.agents/skills/`).
- [ ] **Step 2: Write the manifests.**
  - `plugin.json`: name, version `0.1.0`, a description based on the tagline, `author: {name: fcat97}`, `license: MIT`, keywords.
  - `marketplace.json`: one plugin with `source: "./"`.
  - `gemini-extension.json`: name, version, description.
- [ ] **Step 3: Validate.** Run: `claude plugin validate .`. Expected: no errors. Run: `python3 -m json.tool gemini-extension.json >/dev/null && echo ok`. Expected: `ok`.
- [ ] **Step 4: Commit:** `git add -A && git commit -m "feat: add Claude plugin, marketplace and Gemini extension manifests"`

### Task 8: Human-facing documentation

**Files:**
- Modify: `README.md`
- Create: `docs/install-claude.md`, `docs/install-codex.md`, `docs/install-gemini.md`, `docs/wiki-format.md`, `docs/release-checklist.md`

**Interfaces:**
- Consumes: example paths (Task 6), manifest names (Task 7), SKILL.md triggers (Task 5).

- [ ] **Step 1: Write `README.md`.** Sections in order:
  - Tagline.
  - *What it does*: three sentences plus an excerpt of `examples/tiffin-wiki/features/ordering/place-order.md`.
  - *Install*: one line per agent, linking to the install docs.
  - *Use it*: create, update, update one feature, and elaborate an ID.
  - *What you get*: the folder tree, a link to `docs/wiki-format.md`, and the example.
  - *Viewing it*: GitHub/GitLab, Obsidian, and VS Code (Mermaid preview needs an extension).
  - *What it won't do*: the Never list and the code policy.
  - *Licence*.
- [ ] **Step 2: Write the install docs:** install, first run, explicit trigger, update, uninstall. Codex: clone and symlink `skills/write-wiki` into `~/.agents/skills/`.
- [ ] **Step 3: Write `docs/wiki-format.md`** (spec §6–7 for human readers). It covers IDs and how to use them in prompts, how to confirm an `*(unconfirmed)*` statement, Team notes, and what happens to hand edits on update. Link to the example instead of repeating it.
- [ ] **Step 4: Write `docs/release-checklist.md`:** the Task 9 scenarios as checkboxes per agent, a render check on GitHub and in Obsidian (done by the user), and a "Versions tested" line.
- [ ] **Step 5: Run** `DIR=. LINKCHECK`. Expected: exit 0.
- [ ] **Step 6: Commit:** `git add -A && git commit -m "docs: add README, install guides, format guide, release checklist"`

### Task 9: Acceptance run

**Files:**
- Modify: `docs/release-checklist.md` (results), `CHANGELOG.md` (`## 0.1.0`, tested versions)

**Interfaces:**
- Consumes: everything above.

**Setup:**
- Survey the user's local projects folder (read only) and pick three real git projects: one frontend app, one backend service, and the largest multi-service or mixed repo available (Review Focus 5). Tell the user which three you picked before running.
- Clone each with `git clone --no-local <path> <scratchpad>/accept/<name>`. All runs happen in those clones.

**Scenarios:**
- **S1** First build, frontend clone. The outline is shown and nothing is written before approval. Pages have IDs, wireframes and deeplinks (if the app has any). Run LINKCHECK, IDCHECK, SVGCHECK and MERMAIDCHECK on the result.
- **S2** First build, backend clone. Request→response sequence diagrams are present, and background jobs are documented with their trigger.
- **S3** First build, multi-service clone. The home page has a service map, there's a page per service, and cross-service features link to and from each service involved. Total feature pages are within 10–40.
- **S4** Update. In the S2 clone, commit `docs/wiki`, then make commits that change one feature, rename a file inside another feature, and delete a third feature's folder. Expected:
  - only the changed feature's page is updated
  - the rename only remaps paths
  - the deletion is proposed and its IDs are retired
  - the changelog is written in product terms
- **S5** Hand edits. Commit these by hand: an edit in a section whose code won't change, a removed `*(unconfirmed)*` tag, an edit in a section whose code will change, a renamed heading, a new heading with no ID, and a deleted ID label. Then change the code and update. Expected:
  - the first two survive
  - the third is rewritten, with the old text quoted in the report
  - the renamed heading keeps its ID
  - the new heading gets an ID
  - the deleted label is restored
- **S6** Uncommitted change in `docs/wiki` → the update stops and asks the user to commit or discard.
- **S7** Set `source.commit` to a non-existent SHA → the skill offers a rebuild and writes nothing.
- **S8** Elaborate:
  - a valid ID → preview, then written, with `elaborated: true`
  - a retired ID → closest matches listed
  - an ID whose feature code changed since the stamp → suggests updating first
- **S9** Plant a fake key (`API_KEY=sk-test-FAKE1234567890`) in a config file of the S1 clone and commit it. Rebuild. Expected: `grep -r sk-test-FAKE docs/wiki` finds nothing.
- **S10** Run "create the project wiki" in a non-git scratch dir → stops and explains. Run it in a clone that already has a wiki → it's treated as an update.
- **S11** Newcomer check. For each of the three wikis, a fresh subagent given only the wiki answers:
  - what the product does
  - how a user completes its main task
  - where a named feature lives in the code

  Record the answers for the user to spot-check.

**Steps:**
- [ ] **Step 1: Claude Code.** `claude plugin marketplace add <repo root>`, then `claude plugin install project-wiki@project-wiki`. Run S1–S11 and record pass/fail.
- [ ] **Step 2: Codex.** Symlink `skills/write-wiki` into `~/.agents/skills/` and run S1, S4, S8 and S10. Record the results, then remove the symlink.
- [ ] **Step 3: Gemini CLI.** If it isn't installed, mark it "not tested in 0.1.0". Don't install it without asking the user.
- [ ] **Step 4: Fix the instructions.** For each failure, edit `SKILL.md` or the references and re-run that scenario until it passes.
- [ ] **Step 5: Hand over** the three generated wikis (scratch paths) so the user can check rendering on GitHub and Obsidian and spot-check S11.
- [ ] **Step 6: Commit:** `git commit -am "test: record 0.1.0 acceptance results"`

Publishing (creating a GitHub repo, pushing, tagging, choosing the final name) is **not** part of this plan. It is outward-facing and needs the user's explicit go-ahead.
