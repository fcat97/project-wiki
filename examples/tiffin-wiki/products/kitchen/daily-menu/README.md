# Publish the daily menu `daily-menu`

*Content last changed at commit `3f9c2d1` (committed 2026-12-10). Checked against the commit on the [home page](../../../README.md).*

Each canteen's kitchen decides what Tiffin offers each day. The head chef
plans the week's menus in the kitchen's web dashboard, and every weekday at
06:00 Tiffin publishes that day's menu, with the number of meals each pickup
slot can take. Orders open as soon as it's published, and at 10:00 staff get
a reminder. A menu can't be changed after orders open, only dishes marked sold
out.

*For engineers: [how it works](technical.md)* · *Status: [progress](../../../progress.md)*

## User journey `daily-menu.journey`

1. On Thursday, Marco, the head chef, opens the kitchen dashboard and plans
   Monday: four dishes, and 40 meals per 15-minute slot.
2. At 06:00 on Monday, Tiffin publishes the menu; it appears in the app.
3. At 10:00 staff get *Today's menu is up*, which opens the Menu screen.
4. At 10:20 Marco runs out of paneer and marks **Paneer wrap** sold out; new
   orders can't include it.

## Rules and edge cases `daily-menu.rules`

### Can the chef change the menu after it's published? `daily-menu.rules.changes`

Only by marking dishes sold out. Adding dishes or changing slot sizes after
06:00 isn't possible, so orders already placed stay valid.

### What about bank holidays? `daily-menu.rules.holidays`

The job runs every weekday; a canteen that's closed simply has no plan, so
staff see *No menu today*.

## Related `daily-menu.related`

- [Place an order](../../ordering-app/place-order/README.md): uses today's menu and slot
  sizes.
