# Kitchen service `svc.kitchen`

*Content last changed at commit `3f9c2d1` (committed 2026-12-10). Checked against the commit on the [home page](../README.md).*

The kitchen service is the part of Tiffin that canteen kitchens work with. It
holds the menus chefs plan, publishes each day's menu, and keeps the
kitchen's preparation queue: which orders to cook for which pickup slot. It
also notices when the kitchen falls behind and says so.

## What it is responsible for `svc.kitchen.responsibility`

- Weekly menu plans and the daily 06:00 publishing.
- Marking dishes sold out during the day.
- The preparation queue per slot, order statuses, and delay estimates.

## Features it takes part in `svc.kitchen.features`

- [Publish the daily menu](../features/kitchen/daily-menu.md): runs the
  publishing job.
- [Place an order](../features/ordering/place-order.md): adds new orders to
  the preparation queue.
- [Track an order](../features/ordering/order-tracking.md): reports statuses
  and delays.

## What it calls `svc.kitchen.calls`

| Calls | How | Why |
|---|---|---|
| Order service | Event | Reports statuses, delays and the published menu's slot sizes |
| Menu database | Shared data (its own) | Stores menu plans and the preparation queue |

## What calls it `svc.kitchen.called-by`

| Caller | How | Why |
|---|---|---|
| Tiffin mobile app | Request | Reads today's menu |
| Order service | Event | New and cancelled orders |
| Kitchen web dashboard (external) | Request | Chefs plan menus and mark orders and sold-out dishes |

## Where it lives `svc.kitchen.where`

- `services/kitchen/`: the whole service.
- `KitchenServiceApp`: starts the service and its scheduled jobs.
