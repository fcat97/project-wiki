# Place an order `place-order`

*Content last changed at commit `3f9c2d1` (committed 2026-12-10). Checked against the commit on the [home page](../../README.md).*

Tiffin lets office staff order lunch from today's canteen menu and choose a
15-minute pickup slot, such as 12:30–12:45. When someone places an order,
Tiffin first holds a place for them in that slot, so a slot can never take
more orders than the kitchen can prepare, then tells the kitchen to start.
Orders close at 11:00 each day; after that the menu is view-only.

## User journey `place-order.journey`

1. Priya opens the Tiffin app at 10:15 and sees **Today's menu** (the Menu
   screen).
2. She taps **Paneer wrap** and **Mango lassi**, which appear in the basket
   bar at the bottom: *2 items · £7.40*.
3. She taps **Choose pickup time** and picks **12:30–12:45**. Slots that are
   full are greyed out with the label *Full*.
4. She taps **Place order**. The app shows *Order placed* with her order
   number, **T-0412**, and takes her to the order's status screen (see
   [Track an order](order-tracking.md)).
5. The cost is added to her monthly payroll deduction; she pays nothing in
   the app.

```mermaid
flowchart TD
    A["Open Today's menu"] --> B["Add items to basket"]
    B --> C["Choose pickup slot"]
    C --> D{"Slot still has space?"}
    D -- "Yes" --> E["Order placed, number shown"]
    D -- "No" --> F["Asked to pick another slot"]
    F --> C
```

*The only thing that can stop an order at the last moment is its slot
filling up while the person is choosing.*

## Screens `place-order.screens`

### Menu `place-order.screens.menu`

![Menu screen wireframe: today's dishes with prices and a basket bar](../../assets/wireframes/menu.svg)

*Sketch, not pixel-accurate.* Staff browse today's dishes, add them to the
basket and move on to choosing a pickup slot.

**Opens from:** `tiffin://menu` (used by the 10:00 "Menu is up" reminder), or
the app's home tab.

## How a request flows `place-order.flow`

The app sends the chosen items and slot to the order service. The order
service checks that orders are still open and the slot has space, holds the
place, saves the order and answers the app straight away. It then announces
the new order, and the kitchen service adds it to the kitchen's preparation
queue for that slot.

```mermaid
sequenceDiagram
    participant App as Mobile app
    participant Order as Order service
    participant DB as Orders database
    participant Kitchen as Kitchen service
    App->>Order: Place order (items, slot)
    Order->>DB: Hold a place in the slot
    alt Slot has space and orders are open
        DB-->>Order: Place held
        Order->>DB: Save order T-0412
        Order-->>App: Order placed (T-0412)
        Order-->>Kitchen: New order (event)
        Kitchen->>Kitchen: Add to 12:30 preparation queue
    else Slot full
        DB-->>Order: No space
        Order-->>App: Slot full, pick another
    end
```

*The person gets an answer before the kitchen even hears about the order, so
ordering stays fast at the 10:00 rush.*

If orders have closed (after 11:00), the app shows *Ordering has closed for
today* and nothing is saved. If a dish sold out while it was in the basket,
the order is refused with the dish named, and the person can remove it and
try again.

## Saved favourites `place-order.saved-favourites`

Staff can star an order they've placed before. When every dish in a starred
order is on today's menu, it appears at the top of the Menu screen as a
one-tap **Order again** card, and only the slot still needs choosing.
Favourites are kept for 90 days after they were last ordered, likely to
keep the list short and relevant *(unconfirmed)*.

## Rules and edge cases `place-order.rules`

### How many orders can one slot take? `place-order.rules.slot-capacity`

Each slot takes as many orders as the kitchen set for it when publishing the
menu, 40 by default. The place is held at the moment of ordering, so two
people can't both get the last place.

### Can someone cancel? `place-order.rules.cancellation`

Yes, until 11:00 on the day. Cancelling frees the slot place and tells the
kitchen to drop the order. After 11:00 the **Cancel order** button
disappears, because the kitchen has started preparing *(unconfirmed)*.

## Related `place-order.related`

- [Track an order](order-tracking.md): what happens after the order is placed.
- [Publish the daily menu](../kitchen/daily-menu.md): where today's dishes
  and slot sizes come from.
- [Order service](../../services/order.md) and
  [Kitchen service](../../services/kitchen.md): the two services involved.

## Where it lives `place-order.where`

Start with `PlaceOrderHandler`: it holds every ordering rule.

- `MenuScreen` (mobile app): the Menu screen and basket bar.
- `SlotPickerSheet` (mobile app): the pickup-slot chooser.
- `PlaceOrderHandler` (order service): checks, holds the slot place and saves
  the order.
- `SlotLedger` (order service): keeps count of places held per slot.
- `OrderEventsConsumer` (kitchen service): adds new orders to the preparation
  queue.
- `FavouritesRepository` (mobile app): stores starred orders on the phone.

## Sources `place-order.sources`

- `app/src/main/java/com/tiffin/ordering/`: screens, basket and favourites.
- `services/order/src/main/kotlin/ordering/`: ordering rules and slot holds.
- `services/kitchen/src/main/kotlin/queue/`: preparation queue.
- `docs/prd-ordering.md` (Ordering PRD): order cut-off time and payroll
  deduction.

## Open questions and contradictions `place-order.open-questions`

- The Ordering PRD still says orders close at **10:30**; the code moved the
  cut-off to **11:00** at commit `3f9c2d1`. This page describes the code; the
  PRD may need updating.
- Why do favourites expire after 90 days? No document says.

## Team notes `place-order.team-notes`

*Written by people; the skill never edits this section.*

- The 11:00 cut-off is being discussed with the canteen at Leeds, who want
  10:45. — Sam, product
