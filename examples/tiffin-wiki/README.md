# Tiffin wiki

> **Describes commit `3f9c2d1` (2026-12-10).** To see how many code commits
> have landed since, run `git rev-list --count 3f9c2d1..HEAD -- . ':(exclude)docs/wiki'`
> in the repository. `0` means the wiki is up to date. Pages show the commit at which
> their content last changed, which may be older.

*This is a fictional example of a wiki written by the write-wiki skill.
Tiffin and its code don't exist.*

Tiffin is an office lunch-ordering product. Staff at a company order lunch
from their canteen's daily menu on the Tiffin mobile app, pick a pickup time
slot, and collect their meal when the app says it's ready. Canteen kitchens
use it to publish each day's menu and to see exactly how many meals to
prepare for each slot, so less food is wasted and nobody queues.

## How to read this wiki

- **Start with a feature** in the map below. Each page opens with a short
  brief, then the user's journey, screens or request flow, and ends with
  where the feature lives in the code.
- ***(unconfirmed)*** marks something inferred from the code that no document
  confirms. If you know it's right, delete the tag; the next update will
  keep your confirmation.
- **Every section has an ID**, shown as a small code label after its heading, such as
  `place-order.rules.cancellation`. IDs never change. Use one to point a
  teammate or an AI assistant at an exact section, e.g.
  *"elaborate `place-order.rules.cancellation`"*.
- **Team notes** sections are written by people and never overwritten.

## Features

### Ordering

- [Place an order](features/ordering/place-order.md): how does a member of
  staff order lunch for a pickup slot, and what stops a slot being overbooked?
- [Track an order](features/ordering/order-tracking.md): how does someone know
  when their lunch is being prepared and when it's ready?

### Kitchen

- [Publish the daily menu](features/kitchen/daily-menu.md): how does the
  kitchen decide what's on today, and when do staff see it?

## Services

```mermaid
flowchart LR
    app["Tiffin mobile app"]
    order["Order service"]
    kitchen["Kitchen service"]
    odb[("Orders database")]
    kdb[("Menu database")]
    push["Push notification provider (external)"]
    dash["Kitchen web dashboard (external)"]
    app -- "orders, order status" --> order
    app -- "today's menu" --> kitchen
    order -. "new and cancelled orders" .-> kitchen
    kitchen -. "order ready, delays" .-> order
    order --> odb
    kitchen --> kdb
    order -- "notifications" --> push
    dash -- "menu plans, order marks" --> kitchen
```

*The app talks to both services directly; the two services keep each other
informed through events, so neither waits for the other.*

- [Order service](services/order.md): takes orders, holds slot places, and
  tells staff about their order's progress.
- [Kitchen service](services/kitchen.md): owns the daily menu and the
  kitchen's preparation queue.

## Glossary and history

- [Glossary](glossary.md): every product term, explained once
- [Changelog](CHANGELOG.md): what changed in each wiki update
- [Progress](progress.md): where each feature stands, what's next, and why
