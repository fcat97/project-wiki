# How a project wiki is organised

This guide is for the people who read and edit a wiki written by
project-wiki. The skill follows a stricter version of the same rules, in
[skills/write-wiki/references/wiki-format.md](../skills/write-wiki/references/wiki-format.md).
A complete example shows everything below in practice:
[the Tiffin wiki](../examples/tiffin-wiki/README.md).

## Start at the home page

`docs/wiki/README.md` says which product does what and who uses it, which commit
the wiki describes, and lists every feature grouped by product.

To see how far behind the code the wiki is, run the command shown in the
home page's stamp (it counts commits since, ignoring the wiki's own). `0` means it's
up to date; otherwise, ask the assistant to **update the wiki**.

## One folder per feature

Features are grouped by product: `products/<product>/<feature>/`. A project with one
product uses `features/<feature>/`. Anything that people of several products use, and
services that serve several, are in `products/common/`.

**`README.md` is for the business and product team.** It has the brief, the user's
journey, sketches of the screens, rules and edge cases as questions, related features
and open questions. It has no class names or file paths. See
[Place an order](../examples/tiffin-wiki/products/ordering-app/place-order/README.md).

**`technical.md` is for engineers.** It leads with a diagram of the parts and where each
runs, then how it works step by step, what it connects to, settings and secrets, tests,
deployment, decisions, and your specs and plans. See
[the same feature for engineers](../examples/tiffin-wiki/products/ordering-app/place-order/technical.md).

- **Services are folders too**, like the
  [Order service](../examples/tiffin-wiki/products/common/order-service/README.md).
- **The system overview** shows [how everything fits
  together](../examples/tiffin-wiki/products/common/system-overview/technical.md),
  with one line on what each module is for.
- **Each setting is described once**, on the page of the program that reads it. Other
  pages link there. Secrets are listed by name, with who to ask, never with a value.
- **Specs, plans and guides are linked with a state:** Current, Partly outdated,
  Replaced, Not built, or Not checked.

## Section IDs

Every section has an ID, shown as a small code label after its heading:

```markdown
## Can someone cancel? `place-order.rules.cancellation`
```

IDs never change, even if the heading is renamed, and are never reused after
a section is removed. Use them to point at an exact section in a ticket, a
chat, or a prompt:

- *"elaborate `place-order.rules.cancellation`"* asks project-wiki to write a
  deeper version of that section. Long expansions move to their own page,
  like [Delay alerts](../examples/tiffin-wiki/products/ordering-app/order-tracking/delay-alerts.md).
- Any AI assistant can find the section by searching the wiki for the ID.

In the browser, every heading also has an ordinary link (click the heading on
GitHub to copy it), but that link changes if the heading is renamed. The ID
doesn't.

## Guesses and contradictions

The code shows *what* a feature does. *Why* it exists comes from your docs.
When no doc says why, the wiki's reading of it ends with ***(unconfirmed)***.

- **To confirm one**, delete the tag and commit. Updates keep your
  confirmation unless the code behind that sentence changes.
- **To correct one**, edit the sentence and commit.
- When a doc and the code disagree, the page describes the code and lists the
  mismatch under "Open questions" on the technical page, or on the README when it
  needs a business decision, so someone can fix whichever is wrong.

## Your own edits

You can edit any page. Commit your edits before the next update, which
refuses to run on uncommitted wiki changes so it can tell your edits apart
from its own.

- **Team notes**: a `## Team notes` section at the end of a page is yours. The
  skill never rewords it. It only corrects links to moved wiki pages, and adds the
  section's ID to its heading
  (e.g. ``## Team notes `place-order.team-notes` ``). Headings you add inside
  it don't need IDs.
- **Commit the skill's output before you edit it.** Updates find your edits
  by comparing against the commit where the skill last wrote the wiki;
  edits folded into that same commit look like the skill's own text.
- **Other edits** are kept as long as the code behind that section doesn't
  change. If it does change, the code wins: the section is rewritten to match,
  and the update report quotes your old text so you can carry anything over.

- **Connections** are in `wiki.yaml`, and you can correct them there. Reword one, and it stays.
  Delete one, and it isn't proposed again. Delete `unconfirmed: true` to confirm a guess. As
  with pages, if the code behind a connection changes, the code wins and the report quotes
  your version.

## The changelog and `wiki.yaml`

`CHANGELOG.md` lists what changed in the product at each update, in plain
words. `wiki.yaml` is the feature map the skill uses: which code each feature
covers, what each feature relies on (see [the map format](map-format.md)), which sections people edited, every section ID, and the commit the wiki describes. You don't need
to edit it, but it's readable if you're curious.
