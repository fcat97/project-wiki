# Publish the daily menu, for engineers `daily-menu.tech`

*Content last changed at commit `3f9c2d1` (committed 2026-12-10). Checked against the commit on the [home page](../../../README.md).*

*What it does for users: [Publish the daily menu](README.md)*

A timer inside the kitchen service publishes the day's menu; no person or request
starts it. The order service learns each slot's size from the event that follows.

## Where to start `daily-menu.where`

Open `MenuPublishJob` first: it is the 06:00 job.

## The parts, and where each runs `daily-menu.parts`

```mermaid
flowchart LR
    dash("Kitchen dashboard (external)") -->|"menu plans, sold out"| plans
    subgraph kitchen["Kitchen service"]
        plans["menu plans"] --> job["publish job, 06:00"]
    end
    subgraph order["Order service"]
        slots["slot ledger"]
    end
    job --> mdb[("Menu database")]
    job -.->|"menu published, sold out (events)"| slots
```

*The dashboard lives in another repository; only its requests are visible here.*

| Part | What it is for | Where |
|---|---|---|
| Menu plans and publish job | weekly plans, daily publishing, sold-out dishes | `services/kitchen/src/main/kotlin/menu/` |
| Slot ledger | keeps how many orders each slot can take | `services/order/src/main/kotlin/ordering/` |

## How it works, step by step `daily-menu.flow`

```mermaid
sequenceDiagram
    participant Timer as Every weekday 06:00
    participant Kitchen as Kitchen service
    participant MDB as Menu database
    participant Order as Order service
    Timer->>Kitchen: Publish today's menus
    Kitchen->>MDB: Load each canteen's plan for today
    alt Plan exists
        Kitchen->>MDB: Mark today's menu live
        Kitchen-->>Order: Menu published with slot sizes (event)
    else No plan for today
        Kitchen->>Kitchen: Canteen shows "No menu today"
    end
```

*Slot sizes travel with the menu, which is why they can't change after 06:00.*

- **10:00 reminder:** a second timer in the kitchen service sends "menu is up"; the
  order service passes it to the push provider. No menu, no reminder.
- **Sold out:** the kitchen service sends an event, and the order service then refuses
  orders with that dish.

## What it connects to `daily-menu.connections`

| Connects to | Direction | How | Why | If it's down |
|---|---|---|---|---|
| [Kitchen service](../../common/kitchen-service/technical.md) | runs in it | – | publishes the menu on time | no menu goes live |
| Kitchen dashboard (external) | called by | request | plan menus, mark dishes sold out | today's plan still publishes |
| [Order service](../../common/order-service/technical.md) | calls | events | slot sizes, sold-out dishes, the reminder | events wait |

## Settings and secrets `daily-menu.settings`

| Name | Effect here | Full details |
|---|---|---|
| `MENU_PUBLISH_TIME` | when the menu goes live | [Kitchen service](../../common/kitchen-service/technical.md), `svc.kitchen.settings` |

## Run and test `daily-menu.tests`

- `services/kitchen/src/test/kotlin/menu/`: publishing, missing plans, sold-out
  dishes. The clock is faked, so no waiting for 06:00.

## Deploy `daily-menu.deploy`

Ships with the [Kitchen service](../../common/kitchen-service/technical.md)
(`svc.kitchen.deploy`).
