# Kitchen service, for engineers `svc.kitchen.tech`

*Content last changed at commit `3f9c2d1` (committed 2026-12-10). Checked against the commit on the [home page](../../../README.md).*

*What it does for users: [Kitchen service](README.md)*

One program with three timers inside: the 06:00 menu job, the 10:00 reminder, and a
check every two minutes during lunch for slots that are running late.

## Where to start `svc.kitchen.where`

Open `KitchenServiceApp` first: it starts the service and its timers.

## The parts, and where each runs `svc.kitchen.parts`

```mermaid
flowchart LR
    app("Mobile app") -->|"today's menu"| menu
    dash("Kitchen dashboard (external)") -->|"plans, sold out"| menu
    subgraph kitchen["Kitchen service"]
        menu["menu"]
        queue["preparation queue"]
    end
    dash -->|"order marks"| queue
    menu --> db[("Menu database")]
    queue --> db
    order("Order service") -.->|"new and cancelled orders"| queue
    queue -.->|"statuses, delays"| order
    menu -.->|"slot sizes, sold-out dishes"| order
```

*Everything between the two services is an event, so neither waits for the other.*

| Part | What it is for | Where |
|---|---|---|
| Menu | plans, publishing, sold-out dishes | `services/kitchen/src/main/kotlin/menu/` |
| Preparation queue | what to cook per slot, delay estimates | `services/kitchen/src/main/kotlin/queue/` |

## What it connects to `svc.kitchen.connections`

| Connects to | Direction | How | Why | If it's down |
|---|---|---|---|---|
| Mobile app | called by | request | read today's menu | – |
| Kitchen dashboard (external) | called by | request | plan menus, mark orders and dishes | chefs can't make changes |
| [Order service](../order-service/technical.md) | both | events | orders in; statuses, delays, slot sizes and sold-out dishes out | events wait |
| Menu database | calls | own data | plans and the queue | nothing works |

## Settings and secrets `svc.kitchen.settings`

| Name | What it does | Default (set in) | Without it | Where to set it | Secret |
|---|---|---|---|---|---|
| `MENU_PUBLISH_TIME` | when the day's menu goes live | `06:00` (`services/kitchen/src/main/resources/schedule.conf`) | – | `docker-compose.yml`; hosting console in production | no |
| `MENU_DB_URL` | finds the menu database | none | the service doesn't start | hosting console, "Variables" | yes: ask the platform team |

## Run and test `svc.kitchen.tests`

- `services/kitchen/src/test/`: menu, queue and delay rules, with a fake clock.

## Deploy `svc.kitchen.deploy`

Runs as one container. Guide: `services/kitchen/README.md`, "Deploying" (Not checked).
