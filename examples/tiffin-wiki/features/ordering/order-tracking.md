# Track an order `order-tracking`

*Content last changed at commit `3f9c2d1` (committed 2026-12-10). Checked against the commit on the [home page](../../README.md).*

Tiffin shows staff where their lunch is, from *Order placed* to *Ready to
collect*, so they leave their desk only when it's ready. The status changes
when the kitchen marks the order, and a push notification announces when it's
ready. If the kitchen falls behind, people whose orders will be late are told
in advance.

## User journey `order-tracking.journey`

1. Right after ordering, Priya lands on the **Order status** screen for
   T-0412, showing *Order placed · Pickup 12:30–12:45*.
2. Around 12:15 the kitchen starts it; the status changes to *Being prepared*.
3. At 12:28 she gets a notification: *Your lunch is ready at Counter 2*.
4. She collects it; the kitchen marks it collected and the order moves to her
   **Past orders** list.

## Screens `order-tracking.screens`

### Order status `order-tracking.screens.order-status`

![Order status screen wireframe: progress steps and pickup details](../../assets/wireframes/order-status.svg)

*Sketch, not pixel-accurate.* Shows the order's progress and where to
collect it.

**Opens from:** a deeplink, so notifications and the payroll email can open a
specific order. The pattern is shown here because support staff and product
managers often need to build these links by hand:

```
tiffin://orders/{orderNumber}
https://tiffin.example/orders/{orderNumber}
```

## How a request flows `order-tracking.flow`

When the kitchen marks an order, the kitchen service announces the new
status. The order service records it and sends the push notification. The
app reloads the status whenever the screen is open or the notification is
tapped.

```mermaid
sequenceDiagram
    participant Kitchen as Kitchen service
    participant Order as Order service
    participant Push as Push provider
    participant App as Mobile app
    Kitchen-->>Order: Order T-0412 ready (event)
    Order->>Order: Record status "Ready to collect"
    Order->>Push: Notify Priya: ready at Counter 2
    Push-->>App: Notification
    App->>Order: Get status of T-0412
    Order-->>App: Ready to collect, Counter 2
```

*The phone doesn't keep a live connection; it asks for the status when the
person looks, so a missed notification never leaves the screen out of date.*

If the push provider is down, the status still updates on screen; only the
notification is lost.

## Delay alerts `order-tracking.delay-alerts`

When the kitchen's preparation queue for a slot runs more than 10 minutes
behind, everyone in that slot gets a notification with a new estimated time.
The full rules, including how the estimate is worked out, are on their own
page: [Delay alerts](order-tracking/delay-alerts.md).

## Related `order-tracking.related`

- [Place an order](place-order.md): how orders are created.
- [Order service](../../services/order.md): records statuses and sends
  notifications.

## Where it lives `order-tracking.where`

Start with `OrderStatusScreen` for the app side, or `StatusUpdatesConsumer`
for the service side.

- `OrderStatusScreen` (mobile app): the Order status screen.
- `DeepLinkRouter` (mobile app): opens an order from a link.
- `StatusUpdatesConsumer` (order service): records status events from the
  kitchen.
- `PickupNotifier` (order service): sends ready and delay notifications.

## Sources `order-tracking.sources`

- `app/src/main/java/com/tiffin/tracking/`: status screen and deeplinks.
- `app/src/main/AndroidManifest.xml`: deeplink and app-link definitions.
- `services/order/src/main/kotlin/tracking/`: status recording and
  notifications.
