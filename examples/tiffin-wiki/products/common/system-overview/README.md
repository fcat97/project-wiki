# System overview `system-overview`

*Content last changed at commit `3f9c2d1` (committed 2026-12-10). Checked against the commit on the [home page](../../../README.md).*

Tiffin is made of one mobile app for staff, one dashboard for chefs, and two
services behind them. One service looks after orders, and the other looks after menus
and cooking. They keep each other informed without waiting for each other, so a slow
kitchen never stops people ordering.

*For engineers: [how it works](technical.md)*

## Who relies on what `system-overview.reliance`

| If this stops | Staff | Chefs |
|---|---|---|
| [Order service](../order-service/README.md) | can't order or see statuses | get no new orders |
| [Kitchen service](../kitchen-service/README.md) | can't see today's menu | can't plan or mark orders |
| Push notifications (another company) | get no notices; the app still shows statuses | notice nothing |
