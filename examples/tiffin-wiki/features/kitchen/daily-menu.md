# Publish the daily menu `daily-menu`

*Content last changed at commit `3f9c2d1` (committed 2026-12-10). Checked against the commit on the [home page](../../README.md).*

Each canteen's kitchen decides what Tiffin offers each day. The head chef
plans the week's menus in the kitchen's web dashboard, and every weekday at
06:00 Tiffin publishes that day's menu, with the number of meals each pickup
slot can take. Orders open as soon as it's published, and at 10:00 staff get
a reminder. A menu can't be changed after orders open, only dishes marked sold
out.

## User journey `daily-menu.journey`

1. On Thursday, Marco, the head chef, opens the kitchen dashboard and plans
   Monday: four dishes, and 40 meals per 15-minute slot.
2. At 06:00 on Monday, Tiffin publishes the menu; it appears in the app.
3. At 10:00 staff get *Today's menu is up*, which opens the Menu screen.
4. At 11:20 Marco runs out of paneer and marks **Paneer wrap** sold out; new
   orders can't include it.

## How a request flows `daily-menu.flow`

This is a scheduled job, not a request: it starts on a timer.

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
        Kitchen-->>Kitchen: Canteen shows "No menu today"
    end
```

*The order service learns the slot sizes from the published menu, which is
why slot limits can't change after 06:00.*

If a canteen has no plan for the day, its staff see *No menu today* and the
10:00 reminder isn't sent for that canteen.

## Rules and edge cases `daily-menu.rules`

### Can the chef change the menu after it's published? `daily-menu.rules.changes`

Only by marking dishes sold out. Adding dishes or changing slot sizes after
06:00 isn't possible, so orders already placed stay valid.

### What about bank holidays? `daily-menu.rules.holidays`

The job runs every weekday; a canteen that's closed simply has no plan, so
staff see *No menu today*.

## Related `daily-menu.related`

- [Place an order](../ordering/place-order.md): uses today's menu and slot
  sizes.
- [Kitchen service](../../services/kitchen.md): runs the job.

## Where it lives `daily-menu.where`

Start with `MenuPublishJob`.

- `MenuPublishJob` (kitchen service): the 06:00 job.
- `MenuPlanRepository` (kitchen service): weekly menu plans.
- `SoldOutHandler` (kitchen service): marks dishes sold out during the day.

## Sources `daily-menu.sources`

- `services/kitchen/src/main/kotlin/menu/`: plans, publishing, sold-out.
- `services/kitchen/src/main/resources/schedule.conf`: the 06:00 schedule.
