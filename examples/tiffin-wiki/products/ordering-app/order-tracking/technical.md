# Track an order, for engineers `order-tracking.tech`

*Content last changed at commit `3f9c2d1` (committed 2026-12-10). Checked against the commit on the [home page](../../../README.md).*

*What it does for users: [Track an order](README.md)*

The kitchen service announces each status change as an event. The order service
records it and asks the push provider to notify the person. The app doesn't keep a
live connection: it asks for the status when someone looks.

## Where to start `order-tracking.where`

Open `StatusUpdatesConsumer` in the order service first: every status change arrives
there. On the app side, start with `OrderStatusScreen`.

## The parts, and where each runs `order-tracking.parts`

```mermaid
flowchart LR
    subgraph app["Mobile app"]
        status["tracking module"]
    end
    subgraph order["Order service"]
        rec["status recorder"] --> notify["notifier"]
    end
    subgraph kitchen["Kitchen service"]
        queue["preparation queue"] --> delay["delay estimator"]
    end
    queue -.->|"ready (event)"| rec
    delay -.->|"running late (event)"| rec
    notify --> push("Push provider (external)")
    push -->|"notification"| status
    status -->|"get status"| order
```

*The kitchen decides the status, and the order service tells people about it.*

| Part | What it is for | Where |
|---|---|---|
| Tracking module | status screen, opening an order from a link | `app/src/main/java/com/tiffin/tracking/` |
| Status recorder and notifier | saves statuses, sends notifications | `services/order/src/main/kotlin/tracking/` |
| Delay estimator | works out when a slot is running late | `services/kitchen/src/main/kotlin/queue/` |

## How it works, step by step `order-tracking.flow`

```mermaid
sequenceDiagram
    participant Kitchen as Kitchen service
    participant Order as Order service
    participant Push as Push provider
    participant App as Mobile app
    Kitchen-->>Order: Order T-0412 ready (event)
    Order->>Order: Record "Ready to collect"
    Order->>Push: Notify Priya: ready at Counter 2
    alt Push provider works
        Push-->>App: Notification
    else Push provider is down
        Push--xOrder: No answer
        Note over Order: The status is already saved
    end
    App->>Order: Get status of T-0412
    Order-->>App: Ready to collect, Counter 2
```

*A missed notification never leaves the screen out of date.*

```mermaid
stateDiagram-v2
    [*] --> Placed
    Placed --> Preparing
    Preparing --> Ready
    Ready --> Collected
    Placed --> Cancelled: before 11.00
    Collected --> [*]
    Cancelled --> [*]
```

*"Running late" is not a status: it is an extra notice while an order is being
prepared.*

## What it connects to `order-tracking.connections`

| Connects to | Direction | How | Why | If it's down |
|---|---|---|---|---|
| [Order service](../../common/order-service/technical.md) | calls | request | read an order's status | the app can't show it |
| [Kitchen service](../../common/kitchen-service/technical.md) | reached through the order service | events | decides statuses and delays | statuses stop changing |
| Push provider (external) | calls | request | notify the person | the screen still updates |

## Settings and secrets `order-tracking.settings`

| Name | Effect here | Full details |
|---|---|---|
| `PUSH_API_KEY` | without it, statuses update but nobody is notified | [Order service](../../common/order-service/technical.md), `svc.order.settings` |

## Run and test `order-tracking.tests`

- `services/order/src/test/kotlin/tracking/`: statuses and the two-alert limit. It
  uses a fake push provider, so no key is needed.
- `services/kitchen/src/test/kotlin/queue/`: the delay estimate.

## Deploy `order-tracking.deploy`

Ships with the [Order service](../../common/order-service/technical.md), the
[Kitchen service](../../common/kitchen-service/technical.md) and the mobile app.

## Decisions `order-tracking.decisions`

- **At most two delay alerts per order:** more felt like nagging in the pilot.
  Source: `docs/prd-tracking.md`.
- **Alert only after 10 minutes late:** earlier alerts were noise. Source:
  [progress](../../../progress.md), 2026-12-10.

## Specs and plans `order-tracking.specs`

| Document | What you'll find | State |
|---|---|---|
| `docs/prd-tracking.md` | statuses, delay alerts and the reasons for them | Current |
