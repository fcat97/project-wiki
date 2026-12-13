# Order service `svc.order`

*Content last changed at commit `3f9c2d1` (committed 2026-12-10). Checked against the commit on the [home page](../README.md).*

The order service is the part of Tiffin that takes staff's lunch orders. It
makes sure no pickup slot takes more orders than the kitchen can prepare,
keeps each order's status, and sends staff their notifications. The mobile
app depends on it for everything except reading the menu.

## What it is responsible for `svc.order.responsibility`

- Taking and cancelling orders, and holding slot places.
- Recording each order's status as the kitchen reports it.
- Sending ready and delay notifications.

It does **not** own the menu or the kitchen's preparation queue; those
belong to the [Kitchen service](kitchen.md).

## Features it takes part in `svc.order.features`

- [Place an order](../features/ordering/place-order.md): checks, holds the
  slot place and saves the order.
- [Track an order](../features/ordering/order-tracking.md): records statuses
  and notifies staff.

## What it calls `svc.order.calls`

| Calls | How | Why |
|---|---|---|
| Kitchen service | Event | Tells the kitchen about new and cancelled orders |
| Orders database | Shared data (its own) | Stores orders and slot places |
| Push notification provider (external) | Request | Sends ready and delay notifications |

## What calls it `svc.order.called-by`

| Caller | How | Why |
|---|---|---|
| Tiffin mobile app | Request | Place, cancel and check orders |
| Kitchen service | Event | Reports order statuses, delays, and the published menu's slot sizes |

## External dependencies `svc.order.dependencies`

- A push notification provider, for notifications to phones.
- A PostgreSQL database for orders and slot places.

## Where it lives `svc.order.where`

- `services/order/`: the whole service.
- `OrderServiceApp`: starts the service and wires its parts together.
