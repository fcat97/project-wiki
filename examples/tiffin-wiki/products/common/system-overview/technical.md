# System overview, for engineers `system-overview.tech`

*Content last changed at commit `3f9c2d1` (committed 2026-12-10). Checked against the commit on the [home page](../../../README.md).*

*What it does for users: [System overview](README.md)*

Two services, each with its own database, exchange events. The mobile app talks to
both directly.

## Where to start `system-overview.where`

Open `docker-compose.yml` first: it lists everything that runs.

## The parts, and where each runs `system-overview.parts`

```mermaid
flowchart LR
    app["Tiffin mobile app"]
    order["Order service"]
    kitchen["Kitchen service"]
    odb[("Orders database")]
    kdb[("Menu database")]
    push("Push provider (external)")
    dash("Kitchen dashboard (external)")
    app -->|"orders, order status"| order
    app -->|"today's menu"| kitchen
    order -.->|"new and cancelled orders"| kitchen
    kitchen -.->|"statuses, delays, slot sizes"| order
    order --> odb
    kitchen --> kdb
    order -->|"notifications"| push
    dash -->|"menu plans, order marks"| kitchen
```

*Solid arrows wait for an answer; dotted arrows are events, and don't.*

## Modules `system-overview.modules`

```mermaid
flowchart TB
    app["app"] --> api["shared/api"]
    order["services/order"] --> api
    order --> events["shared/events"]
    kitchen["services/kitchen"] --> api
    kitchen --> events
```

*The app never sees events; only the two services do.*

| Module | What it is for | Used by |
|---|---|---|
| `app` | the mobile app | [Place an order](../../ordering-app/place-order/technical.md), [Track an order](../../ordering-app/order-tracking/technical.md) |
| `services/order` | the [order service](../order-service/technical.md) | both ordering features |
| `services/kitchen` | the [kitchen service](../kitchen-service/technical.md) | all three features |
| `shared/api` | the shape of requests, so app and services agree | the app and both services |
| `shared/events` | the shape of events between the services | both services |

## Run and test `system-overview.tests`

- `docker-compose.yml` starts both services and their databases, with a fake push
  provider. Steps: `README.md`, "Running locally".

## Deploy `system-overview.deploy`

| Part | Runs on | Guide | State |
|---|---|---|---|
| Order service | one container | `services/order/README.md` | Current |
| Kitchen service | one container | `services/kitchen/README.md` | Not checked |
| Mobile app | app stores | `app/RELEASING.md` | Not checked |
