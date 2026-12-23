# Order service, for engineers `svc.order.tech`

*Content last changed at commit `3f9c2d1` (committed 2026-12-10). Checked against the commit on the [home page](../../../README.md).*

*What it does for users: [Order service](README.md)*

One program that answers the mobile app and exchanges events with the kitchen
service. It is the only one that writes to the orders database.

## Where to start `svc.order.where`

Open `OrderServiceApp` first: it starts the service and connects its parts.

## The parts, and where each runs `svc.order.parts`

```mermaid
flowchart LR
    app("Mobile app") -->|"place, cancel, check"| ordering
    subgraph order["Order service"]
        ordering["ordering"]
        tracking["tracking"]
    end
    ordering --> db[("Orders database")]
    tracking --> db
    ordering -.->|"new and cancelled orders"| kitchen("Kitchen service")
    kitchen -.->|"statuses, delays"| tracking
    kitchen -.->|"slot sizes, sold-out dishes"| ordering
    tracking -->|"notifications"| push("Push provider (external)")
```

*Two modules share one database: ordering takes orders, tracking follows them.*

| Part | What it is for | Where |
|---|---|---|
| Ordering | rules, slot places, saving orders | `services/order/src/main/kotlin/ordering/` |
| Tracking | statuses and notifications | `services/order/src/main/kotlin/tracking/` |

## How it works, step by step `svc.order.flow`

[Place an order](../../ordering-app/place-order/technical.md) and
[Track an order](../../ordering-app/order-tracking/technical.md) each show their flow.

## What it connects to `svc.order.connections`

| Connects to | Direction | How | Why | If it's down |
|---|---|---|---|---|
| Mobile app | called by | request | place, cancel and check orders | – |
| [Kitchen service](../kitchen-service/technical.md) | both | events | orders out; statuses, delays, slot sizes and sold-out dishes in | orders are still accepted, but the app can't load the menu |
| Orders database (PostgreSQL) | calls | own data | orders and slot places | nothing works |
| Push provider (external) | calls | request | notifications | statuses still update on screen |

## Settings and secrets `svc.order.settings`

| Name | What it does | Default (set in) | Without it | Where to set it | Secret |
|---|---|---|---|---|---|
| `ORDER_CUTOFF` | time ordering closes | `11:00` (`services/order/src/main/resources/app.conf`) | – | `docker-compose.yml`; hosting console in production | no |
| `ORDERS_DB_URL` | finds the orders database | none | the service doesn't start | hosting console, "Variables" | yes: ask the platform team |
| `PUSH_API_KEY` | allows sending notifications | none | orders work, nobody is notified | hosting console, "Variables" | yes: ask the platform team |

## Run and test `svc.order.tests`

- `services/order/src/test/`: all rules, with a fake push provider.

## Deploy `svc.order.deploy`

Runs as one container. Guide: `services/order/README.md`, "Deploying" (Current).
