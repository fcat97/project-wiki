# Order service `svc.order`

*Content last changed at commit `3f9c2d1` (committed 2026-12-10). Checked against the commit on the [home page](../../../README.md).*

The order service is the part of Tiffin that takes staff's lunch orders. It
makes sure no pickup slot takes more orders than the kitchen can prepare,
keeps each order's status, and sends staff their notifications. The mobile
app depends on it for everything except reading the menu.

*For engineers: [how it works](technical.md)*

## What it is responsible for `svc.order.responsibility`

- Taking and cancelling orders, and holding slot places.
- Recording each order's status as the kitchen reports it.
- Sending ready and delay notifications.

It does **not** own the menu or the kitchen's preparation queue; those
belong to the [Kitchen service](../kitchen-service/README.md).

## What people notice when it's down `svc.order.when-down`

Nobody can place, cancel or check an order, and no notifications go out. Today's
menu can still be read, because the app gets it from the
[Kitchen service](../kitchen-service/README.md).

## Features that rely on it `svc.order.features`

- [Place an order](../../ordering-app/place-order/README.md): checks, holds the
  slot place and saves the order.
- [Track an order](../../ordering-app/order-tracking/README.md): records statuses
  and notifies staff.
