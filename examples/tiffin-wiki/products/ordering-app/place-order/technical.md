# Place an order, for engineers `place-order.tech`

*Content last changed at commit `3f9c2d1` (committed 2026-12-10). Checked against the commit on the [home page](../../../README.md).*

*What it does for users: [Place an order](README.md)*

The app sends the order to the order service, which answers straight away. The
kitchen service hears about it a moment later through an event, so ordering stays
fast even when the kitchen's side is slow.

## Where to start `place-order.where`

Open `PlaceOrderHandler` in the order service first: every order passes through it.

- `MenuScreen` (mobile app): the first screen of the journey.

## The parts, and where each runs `place-order.parts`

```mermaid
flowchart LR
    subgraph app["Mobile app"]
        menu["ordering module"] --> fav["favourites (on the phone)"]
    end
    subgraph order["Order service"]
        rules["ordering rules"] --> slots["slot ledger"]
    end
    subgraph kitchen["Kitchen service"]
        queue["preparation queue"]
    end
    menu -->|"today's menu"| kitchen
    menu -->|"place order"| rules
    slots --> db[("Orders database")]
    rules -.->|"new order (event)"| queue
```

*Three programs take part. Every ordering rule is in the order service; the app only
shows the result.*

| Part | What it is for | Where |
|---|---|---|
| Ordering module | menu, basket and slot chooser | `app/src/main/java/com/tiffin/ordering/` |
| Ordering rules and slot ledger | checks the cut-off, holds a place, saves the order | `services/order/src/main/kotlin/ordering/` |
| Preparation queue | lists what to cook for each slot | `services/kitchen/src/main/kotlin/queue/` |

## How it works, step by step `place-order.flow`

```mermaid
sequenceDiagram
    participant App as Mobile app
    participant Order as Order service
    participant DB as Orders database
    participant Kitchen as Kitchen service
    App->>Order: Place order (items, slot)
    Order->>Order: Still open? No dish sold out?
    alt Closed, or a dish is sold out
        Order-->>App: Refused, with the reason
    else Open
        Order->>DB: Hold a place in the slot
        alt Slot full
            DB-->>Order: No space
            Order-->>App: Slot full, pick another
        else Place held
            Order->>DB: Save order T-0412
            Order-->>App: Order placed (T-0412)
            Order-->>Kitchen: New order (event)
            Kitchen->>Kitchen: Add to 12:30 preparation queue
        end
    end
```

*The person gets an answer before the kitchen even hears about the order.*

Nothing is saved when an order is refused. The kitchen service tells the order service
about sold-out dishes by event, so it can refuse them without asking.

## What it connects to `place-order.connections`

| Connects to | Direction | How | Why | If it's down |
|---|---|---|---|---|
| [Order service](../../common/order-service/technical.md) | calls | request | place and cancel orders | nobody can order |
| [Kitchen service](../../common/kitchen-service/technical.md) | calls | request | read today's menu | the app can't show the menu, so nobody can start an order |
| Payroll (external) | – | monthly file | deduct the cost from salaries | orders still work |

## Settings and secrets `place-order.settings`

| Name | Effect here | Full details |
|---|---|---|
| `ORDER_CUTOFF` | when ordering and cancelling close | [Order service](../../common/order-service/technical.md), `svc.order.settings` |

## Run and test `place-order.tests`

- `services/order/src/test/kotlin/ordering/`: cut-off, full slots and cancelling.
- `app/src/test/java/com/tiffin/ordering/`: basket and favourites.

## Deploy `place-order.deploy`

Ships with the [Order service](../../common/order-service/technical.md)
(`svc.order.deploy`) and the mobile app (`app/RELEASING.md`, Not checked).

## Decisions `place-order.decisions`

- **Hold the slot place before saving the order**, so two people can't get the last
  one. Source: `docs/prd-ordering.md`.
- **Built differently from the spec:** the PRD closes orders at 10:30; the code
  closes them at 11:00.

## Specs and plans `place-order.specs`

| Document | What you'll find | State |
|---|---|---|
| `docs/prd-ordering.md` | ordering rules, payroll deduction | Partly outdated: the cut-off time |

## Open questions for engineers `place-order.tech-questions`

- The monthly payroll file isn't created in this repository. Who makes it?
