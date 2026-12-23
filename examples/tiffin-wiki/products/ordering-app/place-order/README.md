# Place an order `place-order`

*Content last changed at commit `3f9c2d1` (committed 2026-12-10). Checked against the commit on the [home page](../../../README.md).*

Tiffin lets office staff order lunch from today's canteen menu and choose a
15-minute [pickup slot](../../../glossary.md), such as 12:30–12:45. When someone places an order,
Tiffin first holds a place for them in that slot, so a slot can never take
more orders than the kitchen can prepare, then tells the kitchen to start.
Orders close at 11:00 each day; after that the menu is view-only.

*For engineers: [how it works](technical.md)* · *Status: [progress](../../../progress.md)*

## User journey `place-order.journey`

1. Priya opens the Tiffin app at 10:15 and sees **Today's menu** (the Menu
   screen).
2. She taps **Paneer wrap** and **Mango lassi**, which appear in the basket
   bar at the bottom: *2 items · £7.40*.
3. She taps **Choose pickup time** and picks **12:30–12:45**. Slots that are
   full are greyed out with the label *Full*.
4. She taps **Place order**. The app shows *Order placed* with her order
   number, **T-0412**, and takes her to the order's status screen (see
   [Track an order](../order-tracking/README.md)).
5. The cost is added to her monthly [payroll deduction](../../../glossary.md); she pays nothing in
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

![Menu screen wireframe: today's dishes with prices and a basket bar](../../../assets/wireframes/menu.svg)

*Sketch, not pixel-accurate.* Staff browse today's dishes, add them to the
basket and move on to choosing a pickup slot.

**Opens from:** `tiffin://menu` (used by the 10:00 "Menu is up" reminder), or
the app's home tab.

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
disappears, because the kitchen plans its cooking from the final list *(unconfirmed)*.

## Related `place-order.related`

- [Track an order](../order-tracking/README.md): what happens after the order is placed.
- [Publish the daily menu](../../kitchen/daily-menu/README.md): where today's dishes
  and slot sizes come from.

## Open questions `place-order.open-questions`

- The Ordering PRD still says orders close at **10:30**, but the app closes them
  at **11:00**. Which one is intended?
- Why do favourites expire after 90 days? No document says.

## Team notes `place-order.team-notes`

*Written by people; the skill never edits this section.*

- The 11:00 cut-off is being discussed with the canteen at Leeds, who want
  10:45. — Sam, product
