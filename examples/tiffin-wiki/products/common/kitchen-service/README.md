# Kitchen service `svc.kitchen`

*Content last changed at commit `3f9c2d1` (committed 2026-12-10). Checked against the commit on the [home page](../../../README.md).*

The kitchen service is the part of Tiffin that canteen kitchens work with. It
holds the menus chefs plan, publishes each day's menu, and keeps the
kitchen's preparation queue: which orders to cook for which pickup slot. It
also notices when the kitchen falls behind and says so.

*For engineers: [how it works](technical.md)*

## What it is responsible for `svc.kitchen.responsibility`

- Weekly menu plans and the daily 06:00 publishing.
- Marking dishes sold out during the day.
- The preparation queue per slot, order statuses, and delay estimates.

## What people notice when it's down `svc.kitchen.when-down`

Staff can't see today's menu, so they can't start an order. Orders already placed
are safe; their status stops changing until the service is back.

## Features that rely on it `svc.kitchen.features`

- [Publish the daily menu](../../kitchen/daily-menu/README.md): runs the
  publishing job.
- [Place an order](../../ordering-app/place-order/README.md): adds new orders to
  the preparation queue.
- [Track an order](../../ordering-app/order-tracking/README.md): reports statuses
  and delays.
