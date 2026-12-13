# How a project wiki is organised

This guide is for the people who read and edit a wiki written by
project-wiki. The skill follows a stricter version of the same rules, in
[skills/write-wiki/references/wiki-format.md](../skills/write-wiki/references/wiki-format.md).
A complete example shows everything below in practice:
[the Tiffin wiki](../examples/tiffin-wiki/README.md).

## Start at the home page

`docs/wiki/README.md` says what the product is and who uses it, which commit
the wiki describes, and lists every feature grouped by area. Multi-service
projects also get a map of how the services talk to each other.

To see how far behind the code the wiki is, run the command shown in the
home page's stamp (it counts commits since, ignoring the wiki's own). `0` means it's
up to date; otherwise, ask the assistant to **update the wiki**.

## Feature pages

Each page is written for a product manager first and a developer second:

1. **The brief**: what the feature lets which users do, and its main limit.
   If you only read this, you're still right.
2. **User journey**: the steps, with real screen labels.
3. **Screens** (apps): a sketch of each main screen and the deeplink or URL
   that opens it.
4. **How a request flows** (services): from the request coming in to the
   response going out, including what happens when it fails.
5. **Sub-features**, **rules and edge cases** (as questions), and **related**
   pages.
6. **Where it lives**: where to start in the code, then the classes and files
   involved, each with a sentence on its role.
7. **Sources**, and **open questions and contradictions**.

See [Place an order](../examples/tiffin-wiki/features/ordering/place-order.md).

Service pages (multi-service projects) say what each service is responsible
for, which features it takes part in, and what it calls and what calls it.
See [Order service](../examples/tiffin-wiki/services/order.md).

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
  like [Delay alerts](../examples/tiffin-wiki/features/ordering/order-tracking/delay-alerts.md).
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
  mismatch under "Open questions and contradictions", so someone can fix
  whichever is wrong.

## Your own edits

You can edit any page. Commit your edits before the next update, which
refuses to run on uncommitted wiki changes so it can tell your edits apart
from its own.

- **Team notes**: a `## Team notes` section at the end of a page is yours. The
  skill never touches it, except to add the section's ID to its heading
  (e.g. ``## Team notes `place-order.team-notes` ``). Headings you add inside
  it don't need IDs.
- **Commit the skill's output before you edit it.** Updates find your edits
  by comparing against the commit where the skill last wrote the wiki;
  edits folded into that same commit look like the skill's own text.
- **Other edits** are kept as long as the code behind that section doesn't
  change. If it does change, the code wins: the section is rewritten to match,
  and the update report quotes your old text so you can carry anything over.

## The changelog and `wiki.yaml`

`CHANGELOG.md` lists what changed in the product at each update, in plain
words. `wiki.yaml` is the feature map the skill uses: which code each feature
covers, every section ID, and the commit the wiki describes. You don't need
to edit it, but it's readable if you're curious.
