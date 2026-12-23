# Track an order `order-tracking`

*Content last changed at commit `3f9c2d1` (committed 2026-12-10). Checked against the commit on the [home page](../../../README.md).*

Tiffin shows staff where their lunch is, from *Order placed* to *Ready to
collect*, so they leave their desk only when it's ready. The status changes
when the kitchen marks the order, and a push notification announces when it's
ready. If the kitchen falls behind, people whose orders will be late are told
in advance.

*For engineers: [how it works](technical.md)* · *Status: [progress](../../../progress.md)*

## User journey `order-tracking.journey`

1. Right after ordering, Priya lands on the **Order status** screen for
   T-0412, showing *Order placed · Pickup 12:30–12:45*.
2. Around 12:15 the kitchen starts it; the status changes to *Being prepared*.
3. At 12:28 she gets a notification: *Your lunch is ready at Counter 2*.
4. She collects it; the kitchen marks it collected and the order moves to her
   **Past orders** list.

## Screens `order-tracking.screens`

### Order status `order-tracking.screens.order-status`

![Order status screen wireframe: progress steps and pickup details](../../../assets/wireframes/order-status.svg)

*Sketch, not pixel-accurate.* Shows the order's progress and where to
collect it.

**Opens from:** a notification, or a link such as `tiffin://orders/T-0412`.

## Delay alerts `order-tracking.delay-alerts`

When the kitchen's [preparation queue](../../../glossary.md) for a slot runs more than 10 minutes
behind, everyone in that slot gets a notification with a new estimated time.
The full rules, including how the estimate is worked out, are on their own
page: [Delay alerts](delay-alerts.md).

## Related `order-tracking.related`

- [Place an order](../place-order/README.md): how orders are created.
