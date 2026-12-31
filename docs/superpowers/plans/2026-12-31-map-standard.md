# Map Standard Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** project-wiki records how features, services and repositories connect, and documents a file for deployed versions, so a map can be drawn from committed files.

**Architecture:** `wiki.yaml` gains optional keys, explained in one new reference file. A second reference covers `docs/deployments.yaml`. The skill stays instructions-only. A Python checker used only by the tests proves the format on the Tiffin example, on deliberately broken copies, and later on real wikis.

**Tech Stack:** Markdown skill files; POSIX `sh`; Python 3 standard library for tests (run with `-I`, no PyYAML).

**Spec:** `docs/superpowers/specs/2026-12-31-system-map-design.md`, Part 1 only. Read it before any task. Part 2 (Overlook) gets its own plan after the trial in Task 6.

## Global Constraints

- Work on a branch named `map-standard`. Never push, tag or publish.
- This repository is public. Never write the owner's private project names, paths or trial output into it.
- `wiki.yaml` stays `format: 2`. Every new key is optional, and a wiki without them stays valid.
- `how` is one of: `request`, `event`, `data`, `library`, `file`, `opens`, `runs-in`.
- `why` is required, in double quotes, under 12 words, in business language. `if_down` is optional and in double quotes.
- `to` is a topic ID, an `ext.` ID, `<project id>/<topic id>` or `project:<project id>`.
- `connections: []` means checked, none found. No key means not recorded yet.
- One connection per line, as a `{…}` entry indented 6 spaces.
- `system-overview` never has `connections`.
- `SKILL.md` stays under 200 lines and its description at or under 1024 characters.
- Skill files follow the existing voice: short imperative rules, lines wrapped at about 90 characters.
- Version `0.4.0`.
- `sh tests/remind.test.sh`, `sh tests/skill.test.sh`, `sh tests/wiki.test.sh` and `sh tests/map.test.sh` pass at every commit from Task 1 on.

## Review Focus

1. **An older wiki with none of the new keys:** no problems reported. Pinned in Task 1.
2. **A `why` containing a comma, colon, brace or apostrophe:** read whole, not cut short. Pinned in Task 1.
3. **A topic removed or renamed while others still connect to it:** named as a missing target. Pinned in Task 1.
4. **Releasing one unit when the file holds others, or the same unit in staging:** only the matching entry is replaced. Pinned in Task 3.
5. **A single-product wiki** (no `products` list): `covers: [project]` is valid and `product:x` is reported. Pinned in Task 3.

## Files

| File | Change | Responsibility |
|---|---|---|
| `tests/check_map.py` | create | read the map keys of any wiki and list problems |
| `tests/map.test.sh` | create | run the checker on the example and on broken copies |
| `skills/write-wiki/references/connections.md` | create | every rule about connections, and the "add connections" steps |
| `skills/write-wiki/references/deployments.md` | create | the deployments format, shell example, "record the deployment" steps |
| `skills/write-wiki/references/{manifest,before-writing,workflow-build,workflow-update,wiki-format}.md` | modify | short rules that point to the two new files |
| `skills/write-wiki/references/templates/wiki.yaml` | modify | the new keys |
| `skills/write-wiki/SKILL.md` | modify | new phrases, routing, the one write allowed outside the wiki |
| `examples/tiffin-wiki/**`, `examples/tiffin-deployments.yaml` | modify, create | the worked example |
| `docs/map-format.md` | create | the format for people and other tools |
| `README.md`, `docs/wiki-format.md`, `CHANGELOG.md`, `docs/release-checklist.md`, both version files | modify | user docs and release |

---

### Task 1: Connection checker and worked example

**Files:**
- Create: `tests/check_map.py`, `tests/map.test.sh`
- Modify: `examples/tiffin-wiki/wiki.yaml`, `examples/tiffin-wiki/products/kitchen/daily-menu/technical.md` (`.connections` table)

**Interfaces:**
- Produces: `check_map(wiki_dir: str, deployments: str | None = None) -> list[str]`, returning problems in file order, empty when fine. Task 3 implements `deployments`; until then the argument is accepted and ignored.
- Produces: `HOW`, a tuple of the seven `how` words. Tasks 2 and 4 test against it.
- Produces: `python3 -I tests/check_map.py <wiki_dir> [<deployments.yaml>]`, one problem per line, exit 1 if any.
- Problem texts, exactly:
  - `no project id`
  - `<topic>: target not found: <to>`
  - `<topic>: unknown how: <how>`
  - `<topic>: no why for <to>`
  - `<topic>: why too long for <to>` (12 words or more)
  - `<topic>: duplicate target: <to>`
  - `<topic>: connects to itself`
  - `<topic>: <svc id> missing from services`
  - `<topic>: not on its pages: <to>`
  - `<svc id>: features list lacks <topic>`
  - `<topic>: unreadable connection: <line>`
  - `system-overview: must not have connections`

- [ ] **Step 1: Write the failing tests** in `tests/map.test.sh`

  Use the style of `tests/wiki.test.sh` (a `sh` wrapper around `python3 -I - <<'PY'`, the same `check(name, problems)` helper and final line). Load the checker with `importlib.util.spec_from_file_location`, because `-I` leaves the script folder off the path. The helper `broken(old, new)` copies `examples/tiffin-wiki` to a temporary folder, asserts that `old` occurs in its `wiki.yaml`, replaces the first occurrence, and returns `check_map(copy)`.

  ```python
  PO = '- {to: svc.order, how: request, why: "place and cancel orders", if_down: "nobody can order"}'
  def expect(name, got, want): check(name, [] if got == want else [f'got {got}', f'want {want}'])

  expect('example is clean', check_map(E), [])
  expect('missing target', broken(PO, PO.replace('svc.order', 'svc.gone')), [
      'place-order: target not found: svc.gone'])
  expect('unknown how', broken('how: request', 'how: magic'), ['place-order: unknown how: magic'])
  expect('no why', broken(PO, '- {to: svc.order, how: request}'), ['place-order: no why for svc.order'])
  expect('long why', broken('place and cancel orders', 'a b c d e f g h i j k l'), ['place-order: why too long for svc.order'])
  expect('duplicate', broken(PO, PO + '\n      ' + PO), ['place-order: duplicate target: svc.order'])
  expect('itself', broken(PO, PO.replace('svc.order', 'place-order')), ['place-order: connects to itself'])
  expect('services', broken('services: [svc.order, svc.kitchen]', 'services: [svc.kitchen]'), [
      'place-order: svc.order missing from services'])
  expect('unreadable', broken(PO, '- svc.order'), ['place-order: unreadable connection: - svc.order'])
  expect('punctuation in why', broken('place and cancel orders', "orders, slots: the day's {full} list"), [])
  expect('other repositories', broken(PO, PO + '\n      - {to: other/menu, how: data, why: "x"}\n      - {to: "project:helper", how: data, why: "y"}'), [])
  expect('no project id', broken('project: {id: tiffin, title: "Tiffin"}\n', ''), ['no project id'])
  ```

  Add four more, building the edited copy in the same way:
  - `older wiki`: remove `project`, `externals` and every `connections` block from the copy → `[]`.
  - `nothing connected`: replace order-tracking's whole block with `    connections: []` → `[]`.
  - `not on its pages`: delete the Payroll row from the copy's place-order `technical.md` → `['place-order: not on its pages: ext.payroll']`.
  - `service features list`: delete the Place an order item (both of its lines) from the copy's order-service `README.md` → `['svc.order: features list lacks place-order']`.
  - `system overview`: add `    connections: []` to the `system-overview` entry → `['system-overview: must not have connections']`.

- [ ] **Step 2: Run and see it fail**

  Run: `sh tests/map.test.sh`. Expected: an error that `tests/check_map.py` doesn't exist.

- [ ] **Step 3: Write `tests/check_map.py`**

  Standard library only. Read `wiki.yaml` by line: topics start at `^  - id: (\S+)`; a topic's keys are indented 4 spaces and connections 6. Read a `{…}` entry with `(\w+): ("(?:[^"\\]|\\.)*"|[^,}]+)`, so punctuation inside quotes survives. Rules the tests don't settle:
  - A wiki with no `connections` key anywhere returns `[]`, whatever else is missing.
  - `other/topic` and `project:x` are checked for form only: slugs of `[a-z0-9.-]+`.
  - An entry that connects to itself or has a missing target gets that one problem and no further checks.
  - The `services` rule applies only to entries under `features`.
  - **On its pages:** a topic counts if the topic's `README.md` or `technical.md` links into the target's folder; an external counts if its title appears in `technical.md` (compare without case). Skip `technical.md` checks when the file doesn't exist. Not checked for other repositories.
  - **Features list:** for each feature connecting to a service, that service's `README.md` section `.features` must link into the feature's folder.

- [ ] **Step 4: Add the map to the example's `wiki.yaml`**

  After `wiki_dir`/`detail`/`doc_sources`:

  ```yaml
  project: {id: tiffin, title: "Tiffin"}
  externals:
    - {id: ext.kitchen-dashboard, title: "Kitchen dashboard"}
    - {id: ext.payroll, title: "Payroll"}
    - {id: ext.push-provider, title: "Push provider"}
  ```

  In each topic, before `sections`:

  ```yaml
  # place-order
      connections:
        - {to: svc.order, how: request, why: "place and cancel orders", if_down: "nobody can order"}
        - {to: svc.kitchen, how: request, why: "read today's menu", if_down: "nobody can start an order"}
        - {to: daily-menu, how: data, why: "today's dishes and slot sizes"}
        - {to: ext.payroll, how: file, why: "deduct the cost from salaries", if_down: "orders still work"}
  # order-tracking
      connections:
        - {to: svc.order, how: request, why: "read an order's status", if_down: "the app can't show it"}
        - {to: place-order, how: data, why: "needs an order to follow"}
        - {to: ext.push-provider, how: request, why: "notify the person", if_down: "the screen still updates"}
  # daily-menu
      connections:
        - {to: svc.kitchen, how: runs-in, why: "publishes the menu on time", if_down: "no menu goes live"}
        - {to: ext.kitchen-dashboard, how: request, why: "chefs plan menus there", if_down: "today's plan still publishes"}
  # svc.order
      connections:
        - {to: svc.kitchen, how: event, why: "statuses, delays, slot sizes and sold-out dishes", if_down: "orders are still accepted"}
        - {to: ext.push-provider, how: request, why: "send notifications", if_down: "statuses still update on screen"}
  # svc.kitchen
      connections:
        - {to: svc.order, how: event, why: "new and cancelled orders", if_down: "events wait"}
        - {to: ext.kitchen-dashboard, how: request, why: "chefs plan menus and mark orders", if_down: "chefs can't make changes"}
  ```

  In daily-menu's `.connections` table add this first row:

  ```markdown
  | [Kitchen service](../../common/kitchen-service/technical.md) | runs in it | – | publishes the menu on time | no menu goes live |
  ```

- [ ] **Step 5: Run every test**

  Run: `for t in tests/*.test.sh; do sh "$t" | tail -1; done`. Expected: no failures, and `# all passed` from the wiki and map tests.

- [ ] **Step 6: Commit**

  ```bash
  git add tests examples && git commit -m "feat(map): connection format in the example, with a checker"
  ```

---

### Task 2: Teach write-wiki to record connections

**Files:**
- Create: `skills/write-wiki/references/connections.md`
- Modify: `references/manifest.md`, `references/before-writing.md`, `references/workflow-build.md`, `references/workflow-update.md`, `references/wiki-format.md`, `references/templates/wiki.yaml`, `SKILL.md` (all under `skills/write-wiki/`)
- Test: `tests/map.test.sh`

**Interfaces:**
- Consumes: the keys from Task 1.
- Produces: `references/connections.md` with the H2 headings `Schema`, `What counts`, `Finding them`, `People's corrections`, `Adding them to an existing wiki`. Other files link to it and don't repeat its rules.

- [ ] **Step 1: Write the failing tests** in `tests/map.test.sh`

  ```python
  R = 'skills/write-wiki/references'
  c = read(f'{R}/connections.md')
  check('connections.md headings', [h for h in ('Schema', 'What counts', 'Finding them', "People's corrections", 'Adding them to an existing wiki') if f'\n## {h}\n' not in c])
  check('every how word is explained', [w for w in HOW if f'`{w}`' not in c])     # HOW is imported from check_map
  check('workflows use connections.md', [f for f in ('manifest', 'before-writing', 'workflow-build', 'workflow-update', 'wiki-format') if 'connections.md' not in read(f'{R}/{f}.md')])
  check('template has the keys', [k for k in ('project:', 'externals:', 'connections:') if k not in read(f'{R}/templates/wiki.yaml')])
  check('skill knows the phrase', [] if 'add connections' in read('skills/write-wiki/SKILL.md').split('---')[1] else ['add connections'])
  ```

- [ ] **Step 2: Run and see these fail**

  Run: `sh tests/map.test.sh`. Expected: it stops because `connections.md` doesn't exist.

- [ ] **Step 3: Write `references/connections.md`**, at most 130 lines, covering exactly the spec's "Additions to `wiki.yaml`" and these points:
  - **Schema:** the YAML from the spec, plus a table giving one plain sentence per `how` word. `runs-in` means the feature's own code runs inside that service.
  - **What counts:** direct use only; events belong to the receiver; a mention isn't a connection; a topic's own database, storage and code libraries aren't connections; `ext.` systems are recorded in either direction; `system-overview` has none.
  - **Finding them:** for each topic, look at its outgoing calls, event subscriptions, shared data it reads, screens it opens, bundled libraries from the owner's other repositories, and files it exchanges. Read this repository only. For another repository use `project:<id>`, and `<project>/<topic>` only if the user names the topic. Mark guesses `unconfirmed: true`.
  - **People's corrections:** compare `connections`, `not_connected` and `externals` in `git show W:WIKI/wiki.yaml` with `HEAD`, where `W` is from `before-writing.md`, check 3. Added or changed → `by_hand: true`, kept. Deleted → its target joins `not_connected` and is never proposed again unless the user asks. `unconfirmed` removed → confirmed, kept removed. Code behind a `by_hand` entry changed → the code wins, and the report quotes the old entry.
  - **Adding them to an existing wiki** ("add connections"): (1) do the checks in `before-writing.md`; (2) if code changed since `source.commit`, run the update workflow instead, which adds them; (3) work them out from the pages first, then confirm in the code; (4) show the list and wait; (5) write `wiki.yaml` and any missing page rows or links, raise `written` by 1, add no changelog entry; (6) suggest the commit message `docs(wiki): record connections`.

  The list shown for approval has this form, one topic per block, guesses marked:

  ```
  place-order
    → svc.order           request   place and cancel orders
    → ext.payroll         file      deduct the cost from salaries   (guess)
  order-tracking          none found
  ```

- [ ] **Step 4: Change the existing files**

  - `manifest.md`: add `project`, `externals`, `connections`, `not_connected` and `checked` to the schema block, each with a short comment, then one paragraph linking `connections.md`. State that `services` means services *involved*, even indirectly, and must include every service in `connections`.
  - `before-writing.md`, check 3: add a step saying corrections to connections are found as `connections.md` describes, since the page diff leaves `wiki.yaml` out.
  - `workflow-build.md`:
    - Step 2: find connections and the project's ID (default: the repository folder's name as a slug).
    - Step 3: add a "Connections: N, M of them guesses" line to the outline, followed by the list in the form above, and `Project ID: <id>`.
    - Step 4: subagents also return their topic's connections. Replace "Check that connections agree in both directions between topics" with: each connection is recorded once, on the side that relies on the other, and both pages mention it.
    - "Rebuild": carry over `project`, `by_hand` connections and `not_connected`.
    - Self-check, new item: every connection appears on the topic's pages, every target exists, and each service's "Features that rely on it" lists every feature connected to it.
  - `workflow-update.md`:
    - Step 2.5, new bullet: re-check the connections of every changed topic.
    - Step 2.6: also remove connections to a removed topic in this wiki.
    - Step 2.7 and 5.6: a single-feature update sets `checked: <full HEAD SHA>` on that topic; a full update removes `checked` everywhere.
    - Step 4: plan example gains `Connections: + place-order → svc.loyalty (request)` and `− place-order → svc.gift`. If any topic lacks `connections`, the plan offers to add them.
    - Report: corrections kept or overwritten, and, after removing a topic, a reminder that other repositories may still point to it.
  - `wiki-format.md`: under `.connections` and `.related`, one sentence each: they must include every connection in `wiki.yaml` and may list more.
  - `templates/wiki.yaml`: add the keys with placeholders in the file's existing style.
  - `SKILL.md`: add "add connections" to the description and to "When to use"; route it to `connections.md`, after the `format: 1` and `todo` rules; add the reference to the list.

- [ ] **Step 5: Run every test**, as in Task 1, Step 5. Expected: no failures, including the description length and line count checks.

- [ ] **Step 6: Commit**

  ```bash
  git add skills tests && git commit -m "feat(write-wiki): record connections between topics and repositories"
  ```

---

### Task 3: Deployed versions

**Files:**
- Create: `skills/write-wiki/references/deployments.md`, `examples/tiffin-deployments.yaml`
- Modify: `tests/check_map.py`, `tests/map.test.sh`, `skills/write-wiki/SKILL.md`, `skills/write-wiki/references/workflow-update.md`

**Interfaces:**
- Consumes: `check_map(wiki_dir, deployments)` from Task 1.
- Produces: deployment problems, exactly: `deployments: <unit>: no <key>`, `deployments: <unit>: commit is not a full SHA`, `deployments: <unit>: covers unknown: <id>`, `deployments: duplicate: <unit> in <environment>`. Required keys: `unit`, `title`, `covers`, `environment`, `version`, `commit`, `date`.

- [ ] **Step 1: Write the failing tests**

  - `check_map(E, 'examples/tiffin-deployments.yaml')` → `[]`.
  - Broken copies of that file, each giving exactly one problem: version line removed; commit cut to 7 characters; `covers: [svc.gone]`; the order-service entry repeated.
  - `covers: [product:common]` and `covers: [project]` → `[]`.
  - In a wiki copy with `products` and every `product:` line removed: `covers: [project]` → `[]`; `covers: [product:ordering-app]` → `covers unknown`.
  - **The shell example works.** Extract the one ` ```sh ` block from `deployments.md`. In a temporary git repository with one commit, run it with `dash` if present, otherwise `sh`, followed by these calls:

    ```sh
    record_deployment order "Order: service, v2" "svc.order" production 1.0 https://example.com
    record_deployment order "Order service" "svc.order" staging 1.1
    record_deployment app "App" "product:ordering-app" production 3
    record_deployment order "Order service" "svc.order" production 1.2
    ```

    Assert the `(unit, environment, version)` entries are exactly `order/staging/1.1`, `app/production/3`, `order/production/1.2`, in that order, and each `commit` equals `HEAD`. Then assert that a title containing `"` returns non-zero and leaves the file unchanged.

- [ ] **Step 2: Run and see them fail**

  Run: `sh tests/map.test.sh`. Expected: failure because the two new files don't exist.

- [ ] **Step 3: Write `examples/tiffin-deployments.yaml`** in the spec's format with three production entries: `order-service` 2.4.1 covering `svc.order`; `kitchen-service` 1.9.0 covering `svc.kitchen`; `android-app` 3.2.0 covering `product:ordering-app`. Use the example wiki's commit SHA and the date 2026-12-10.

- [ ] **Step 4: Write `references/deployments.md`**, at most 90 lines: what the file is for and its path `docs/deployments.yaml`; the format and required keys; what `covers` accepts; no secrets or private addresses; that the file must be committed after it changes; and this function, which was tested while planning:

  ```sh
  # record_deployment <unit> <title> <covers> <environment> <version> [<url>]
  # Run from the repository root, only after the deploy succeeded.
  record_deployment() {
    [ $# -ge 5 ] || { echo "record_deployment: needs 5 arguments" >&2; return 1; }
    case "$*" in *[\"\\]*) echo "record_deployment: no quotes or backslashes" >&2; return 1;; esac
    f=docs/deployments.yaml
    sha=$(git rev-parse HEAD) || return 1
    mkdir -p docs
    [ -f "$f" ] || printf 'format: 1\ndeployments:\n' > "$f"
    awk -v u="$1" -v e="$4" '
      function flush() { if (block != "" && !(unit == u && env == e)) printf "%s", block; block = "" }
      /^  - unit: / { flush(); unit = $3; env = ""; block = $0 "\n"; next }
      block != "" && /^    / { if ($1 == "environment:") env = $2; block = block $0 "\n"; next }
      { flush(); print }
      END { flush() }' "$f" > "$f.new" || return 1
    printf '  - unit: %s\n    title: "%s"\n    covers: [%s]\n    environment: %s\n    version: "%s"\n    commit: %s\n    date: %s\n' \
      "$1" "$2" "$3" "$4" "$5" "$sha" "$(date +%F)" >> "$f.new"
    [ -z "$6" ] || printf '    url: %s\n' "$6" >> "$f.new"
    mv "$f.new" "$f"
  }
  ```

  Then "Record the deployment", for releases made by hand: find the unit, environment, version and commit from the conversation, tags and existing entries; ask for anything not known, never guess; show the entry and wait; replace the entry with the same unit and environment; don't commit; suggest `chore: record <unit> <version> deployment`. The wiki checks don't apply and `written` doesn't change. It works without a wiki, using `covers: [project]`.

- [ ] **Step 5: Extend `check_map`** with the four problems. `covers` accepts topic IDs, `project`, `product:<listed product>`, and `product:common` when the wiki lists products.

- [ ] **Step 6: Change the skill**

  - `SKILL.md`: add "record the deployment" to the description, "When to use" and the routing. It must be the **first** route, because it works without a wiki. In "Never", change the first item to: "Write anything outside the wiki folder. The one exception is `docs/deployments.yaml`, and only for "record the deployment"."
  - `workflow-update.md`: steps 1.5 and 2.4 ignore `docs/deployments.yaml`; a change there never makes the wiki out of date. Add `':(exclude)docs/deployments.yaml'` to the two `git diff C..HEAD` commands.
  - The home page stamp's `git rev-list --count` command, in `templates/home.md`, `wiki-format.md` and the example's `README.md`: exclude the same file.

- [ ] **Step 7: Run every test**, as in Task 1, Step 5. Expected: no failures.

- [ ] **Step 8: Commit**

  ```bash
  git add skills tests examples && git commit -m "feat(write-wiki): a file for deployed versions"
  ```

---

### Task 4: User docs and version 0.4.0

**Files:**
- Create: `docs/map-format.md`
- Modify: `README.md`, `docs/wiki-format.md`, `CHANGELOG.md`, `docs/release-checklist.md`, `.claude-plugin/plugin.json`, `gemini-extension.json`
- Test: `tests/map.test.sh`

- [ ] **Step 1: Write the failing tests**

  ```python
  m = read('docs/map-format.md')
  check('map-format covers every key', [k for k in ('project', 'externals', 'connections', 'not_connected', 'checked', 'unconfirmed', 'by_hand', 'if_down', 'covers') if f'`{k}`' not in m])
  check('map-format covers every how word', [w for w in HOW if f'`{w}`' not in m])
  check('versions agree', [p for p in ('.claude-plugin/plugin.json', 'gemini-extension.json') if '"version": "0.4.0"' not in read(p)])
  ```

- [ ] **Step 2: Run and see them fail**

  Run: `sh tests/map.test.sh`. Expected: failure because `docs/map-format.md` doesn't exist.

- [ ] **Step 3: Write `docs/map-format.md`** for someone writing a tool that reads the files: where each fact lives (the spec's table, without the `overlook.yaml` row); every key with its type and meaning; how to tell "none" from "not recorded"; that "used by" is worked out; how to find a topic's version (its own entry, then its product's, then `project`); links to the Tiffin files.

- [ ] **Step 4: Update the other docs**

  - `README.md`: two rows in "Things you can say" ("add connections", "record the deployment"); one short section, "See how things connect", linking `docs/map-format.md`; the "Write outside the wiki folder" promise gains the deployments exception. Don't mention Overlook, because it doesn't exist yet.
  - `docs/wiki-format.md`: under "Your own edits", how to correct, delete or confirm a connection.
  - `CHANGELOG.md`: put the entries under `## Unreleased`; the release date is added when the owner releases.
  - `docs/release-checklist.md`: add `sh tests/map.test.sh` to the release list, and a table "Map scenarios (0.4.0)", all `–`: M1 build records connections; M2 "add connections" on an existing wiki; M3 a deleted connection isn't proposed again and a reworded one is kept; M4 "record the deployment" without a wiki; M5 updating an older wiki offers connections.
  - Both version files: `0.4.0`.

- [ ] **Step 5: Run every test, then** `claude plugin validate .` Expected: no failures, and validation passes.

- [ ] **Step 6: Commit**

  ```bash
  git add -A docs README.md CHANGELOG.md tests .claude-plugin gemini-extension.json && git commit -m "docs: map format, new phrases; version 0.4.0"
  ```

---

### Task 5: Try the skill on throwaway projects

**Files:**
- Modify: `docs/release-checklist.md` (results only), and any skill file that needs a fix

Run each scenario in its own temporary clone, using `claude --plugin-dir <this repository>`. Never use the original project folders. If no small public project is at hand, make a toy repository with two services and one app.

- [ ] **Step 1: M1.** Say "document this project as a wiki", then "go". Expected: the outline lists connections before anything is written, and `python3 -I tests/check_map.py <clone>/docs/wiki` prints nothing.
- [ ] **Step 2: M3.** Commit. By hand, delete one connection, reword one `why`, and commit. Change code in both topics, commit, and say "update the wiki". Expected: the deleted one is in `not_connected` and not proposed; the reworded one is kept with `by_hand: true`, or replaced with the old text quoted if the code behind it changed.
- [ ] **Step 3: M2 and M5.** In a clone whose wiki has no `connections`: "add connections" shows a list and waits. Then reset, change some code, commit, and say "update the wiki". Expected: the plan offers to add connections.
- [ ] **Step 4: M4.** In a repository without a wiki, say "record the deployment of api 1.2 to production". Expected: it shows the entry, waits, and writes only `docs/deployments.yaml`.
- [ ] **Step 5:** Fix what failed, rerun that scenario, run every test, and record the results with the tested versions. Describe projects in general terms only.
- [ ] **Step 6: Commit**

  ```bash
  git add -A skills tests docs/release-checklist.md && git commit -m "test: map scenarios on throwaway projects"
  ```

---

### Task 6: Trial on the owner's two wikis

This task needs the owner. Its output stays out of this repository.

- [ ] **Step 1:** Ask the owner for the two repository paths. Clone each into a temporary folder and work on a branch named `wiki-connections`.
- [ ] **Step 2:** One wiki is far behind its code, so "add connections" will run a full update first. **Tell the owner the expected cost and get a yes before starting it.** Estimate it from the pages in the update plan, at about US$1.65 a page.
- [ ] **Step 3:** Run "add connections" in each clone. Check each with `tests/check_map.py`. Expected: no problems.
- [ ] **Step 4:** Give the owner the list of connections for each system, and ask them to mark every one that is wrong or missing.
- [ ] **Step 5: Decide.** Count wrong plus missing, divided by the total listed. At 10% or under, the standard is accepted. Over that, fix the rules in `connections.md`, commit, and repeat from Step 3 for the worse wiki.
- [ ] **Step 6:** Apply the owner's corrections in the clones and commit there. Tell the owner how to fetch each branch into the real repository. Don't push or merge it.
- [ ] **Step 7:** Report the result, then ask whether to merge `map-standard` and start the Overlook plan.
