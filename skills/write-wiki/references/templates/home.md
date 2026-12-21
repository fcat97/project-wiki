# <Product name> wiki

> **Describes commit `<short sha>` (<YYYY-MM-DD>).** To see how many code commits
> have landed since, run `git rev-list --count <short sha>..HEAD -- . ':(exclude)<wiki folder>'`
> in the repository. `0` means the wiki is up to date. Pages show the commit at which
> their content last changed, which may be older.

<!-- optional: only if the product doesn't build or a main feature is broken
     at this commit -->
> [!WARNING]
> <In plain words: what doesn't work at this commit, with links to the pages
> that explain it.>

<2–4 sentences: what the product is, who uses it, and the main value it gives
them. A product manager who reads only this paragraph should be able to
describe the product to someone else.>

## How to read this wiki

- **Start with a feature** in the map below. Each page opens with a short
  brief, then the user's journey, screens or request flow, and ends with
  where the feature lives in the code.
- ***(unconfirmed)*** marks something inferred from the code that no document
  confirms. If you know it's right, delete the tag; the next update will
  keep your confirmation.
- **Every section has an ID**, shown as a small code label after its heading, such as
  `<a real section ID from this wiki>`. IDs never change. Use one to point a
  teammate or an AI assistant at an exact section, e.g.
  *"elaborate `<the same ID>`"*.
- **Team notes** sections are written by people and never overwritten.

## Features

### <Area name>

- [<Feature name>](features/<area>/<feature>.md): <the question this page answers>

## Services
<!-- optional: only for projects with several services -->

<Mermaid graph of services: solid arrows for requests, dotted arrows for
events/queues, cylinders for shared data stores. Under ~15 nodes. One
sentence takeaway below it.>

- [<Service name>](services/<service>.md): <what it is responsible for>

## Glossary and history

- [Glossary](glossary.md): every product term, explained once
- [Changelog](CHANGELOG.md): what changed in each wiki update
<!-- optional: only when progress.md exists in the wiki folder -->
- [Progress](progress.md): where each feature stands, what's next, and why
