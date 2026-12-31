# <Project name> wiki
<!-- One product: links are features/<feature>/README.md instead of products/… -->

> **Describes commit `<short sha>` (<YYYY-MM-DD>).** To see how many code commits
> have landed since, run `git rev-list --count <short sha>..HEAD -- . ':(exclude)<wiki folder>' ':(exclude)docs/deployments.yaml'`
> in the repository. `0` means the wiki is up to date. Pages show the commit at which
> their content last changed, which may be older.

<!-- optional: only if a product doesn't build or a main feature is broken
     at this commit -->
> [!WARNING]
> <In plain words: what doesn't work at this commit, with links to the pages
> that explain it.>

<2–4 sentences: what this is, who uses it, and the main value it gives
them. Someone who reads only this paragraph should be able to describe it to
someone else.>

## Products
<!-- only with several products -->

| Product | Who uses it | What it's for |
|---|---|---|
| [<Product name>](<link to its heading below>) | <audience> | <one line> |

<Small Mermaid flowchart: what the products hand to each other, in words people
know. No servers. One-sentence takeaway below it.>

## <Product name>
<!-- one H2 per product; with one product, a single "Features" H2. Use bold area
     names as sub-groups when there are more than about six features. -->

- [<Feature name>](products/<product>/<feature>/README.md): <the question this page answers>

Also uses: [<Common feature>](products/common/<feature>/README.md)

## Shared by several products
<!-- only when there are common features -->

- [<Feature name>](products/common/<feature>/README.md): <question> *(<products that use it>)*

## For engineers

Every feature has a technical page, linked at the top of its page. New here? Read the
system overview, then one feature's technical page, then the service behind it.

- [System overview](products/common/system-overview/README.md): how all the parts fit together
- [<Service name>](products/<product or common>/<service>/README.md): <what it is responsible for>

## Glossary, history and progress

- [Glossary](glossary.md): every product term, explained once
- [Changelog](CHANGELOG.md): what changed in each wiki update
<!-- optional: only when progress.md exists in the wiki folder -->
- [Progress](progress.md): where each feature stands, what's next, and why

## How to read this wiki

- **Each feature has a folder.** Its first page explains the feature in plain
  words. The technical page beside it shows engineers how it works.
- ***(unconfirmed)*** marks something inferred from the code that no document
  confirms. If you know it's right, delete the tag; the next update will
  keep your confirmation.
- **Every section has an ID**, shown as a small code label after its heading, such as
  `<a real section ID from this wiki>`. IDs never change. Use one to point a
  teammate or an AI assistant at an exact section, e.g.
  *"elaborate `<the same ID>`"*.
- **Team notes** sections are written by people and never overwritten.
