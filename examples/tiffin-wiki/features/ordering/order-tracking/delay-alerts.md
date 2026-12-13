# Delay alerts `order-tracking.delay-alerts`

*Content last changed at commit `3f9c2d1` (committed 2026-12-10). Checked against the commit on the [home page](../../../README.md).*

Part of [Track an order](../order-tracking.md). Tiffin warns staff before
their lunch is late, rather than letting them walk to the canteen and wait.
When the kitchen falls more than 10 minutes behind for a pickup slot,
everyone with an order in that slot gets a notification with a new estimated
ready time. Each person gets at most two delay alerts per order.

## User journey `order-tracking.delay-alerts.journey`

1. Priya's order is due at 12:30–12:45.
2. At 12:20 the kitchen is 15 minutes behind on the 12:30 slot.
3. She gets *Running late: your lunch should be ready around 12:50*.
4. The Order status screen shows the same estimate under the progress steps.
5. If the kitchen falls further behind, she gets one more alert; after that
   only the screen updates.

## How the estimate is worked out `order-tracking.delay-alerts.estimate`

The kitchen service knows how many orders in the slot are still waiting and
how long the last ten orders took to prepare. It multiplies the two, adds the
result to the current time, and rounds up to the next 5 minutes. "Behind"
means this estimate is more than 10 minutes after the end of the slot. For example, 6
waiting orders at about 2½ minutes each, checked at 12:35, gives 12:50.

The estimate is checked every 2 minutes during service, between 11:30 and
14:00.

## Rules and edge cases `order-tracking.delay-alerts.rules`

### Why at most two alerts? `order-tracking.delay-alerts.rules.limit`

More than two felt like nagging in the pilot, according to the Tracking PRD.
After the second alert, the estimate keeps updating on screen.

### What if the kitchen catches up? `order-tracking.delay-alerts.rules.catch-up`

No "back on time" message is sent; the screen simply shows the earlier time.
This avoids a third notification for the same order *(unconfirmed)*.

## Sources `order-tracking.delay-alerts.sources`

- `services/kitchen/src/main/kotlin/queue/DelayEstimator.kt`: the estimate.
- `services/order/src/main/kotlin/tracking/PickupNotifier.kt`: the alert limit.
- `docs/prd-tracking.md` (Tracking PRD): the reason for the two-alert limit.
