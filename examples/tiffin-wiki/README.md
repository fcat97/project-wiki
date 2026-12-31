# Tiffin wiki

> **Describes commit `3f9c2d1` (2026-12-10).** To see how many code commits
> have landed since, run `git rev-list --count 3f9c2d1..HEAD -- . ':(exclude)docs/wiki' ':(exclude)docs/deployments.yaml'`
> in the repository. `0` means the wiki is up to date. Pages show the commit at which
> their content last changed, which may be older.

*This is a fictional example of a wiki written by the write-wiki skill.
Tiffin and its code don't exist, so files of its repository are named here, not
linked. In a real wiki they are links.*

Tiffin is an office lunch-ordering product. Staff at a company order lunch
from their canteen's daily menu on the Tiffin mobile app, pick a pickup time
slot, and collect their meal when the app says it's ready. Canteen kitchens
use it to publish each day's menu and to see exactly how many meals to
prepare for each slot, so less food is wasted and nobody queues.

## Products

| Product | Who uses it | What it's for |
|---|---|---|
| [Ordering app](#ordering-app) | Office staff | Order lunch and know when to collect it |
| [Kitchen](#kitchen) | Canteen chefs | Plan menus and cook the right number of meals |

```mermaid
flowchart LR
    chefs["Kitchen"] -->|"today's menu"| staff["Ordering app"]
    staff -->|"orders per pickup slot"| chefs
    chefs -->|"your lunch is ready"| staff
```

*Each product feeds the other: no menu, no orders; no orders, nothing to cook.*

## Ordering app

- [Place an order](products/ordering-app/place-order/README.md): how does a member of
  staff order lunch for a pickup slot, and what stops a slot being overbooked?
- [Track an order](products/ordering-app/order-tracking/README.md): how does someone
  know when their lunch is being prepared and when it's ready?

## Kitchen

- [Publish the daily menu](products/kitchen/daily-menu/README.md): how does the
  kitchen decide what's on today, and when do staff see it?

## For engineers

Every feature has a technical page, linked at the top of its page. New here? Read the
system overview, then one feature's technical page, then the service behind it.

- [System overview](products/common/system-overview/README.md): how all the parts fit
  together
- [Order service](products/common/order-service/README.md): takes orders, holds slot
  places, and tells staff about their order's progress
- [Kitchen service](products/common/kitchen-service/README.md): owns the daily menu
  and the kitchen's preparation queue

## Glossary, history and progress

- [Glossary](glossary.md): every product term, explained once
- [Changelog](CHANGELOG.md): what changed in each wiki update
- [Progress](progress.md): where each feature stands, what's next, and why

## How to read this wiki

- **Each feature has a folder.** Its first page explains the feature in plain
  words. The technical page beside it shows engineers how it works.
- ***(unconfirmed)*** marks something inferred from the code that no document
  confirms. If you know it's right, delete the tag; the next update will
  keep your confirmation.
- **Every section has an ID**, shown as a small code label after its heading, such as
  `place-order.rules.cancellation`. IDs never change. Use one to point a
  teammate or an AI assistant at an exact section, e.g.
  *"elaborate `place-order.rules.cancellation`"*.
- **Team notes** sections are written by people and never overwritten.
