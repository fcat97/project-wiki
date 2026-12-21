# Tiffin progress

> Tracked at `3f9c2d1` on `main` · 2026-12-13
> Legend: ✅ done · 🟡 in progress · 📝 planned · ⏳ pending · 👤 needs you · ⛔ dropped · 💡 decision

## Next up

- 🟡 Delay alerts: push a notice when an order runs late → [wiki](features/ordering/order-tracking/delay-alerts.md)
- 👤 Ask the kitchen team to approve the 10:30 menu cut-off → [rules](features/kitchen/daily-menu.md)
- 📝 Next proposed: Weekly menu planning

## Tree

- **Project**
  - 💡 2026-11-02 — orders are tied to delivery slots, not to a delivery address · why: offices receive lunch at fixed times, so slots are what the kitchen plans around · [wiki](features/ordering/place-order.md)
- **Ordering**
  - 🟡 **Track an order** `order-tracking` — lets someone see where their lunch is without phoning the kitchen · [wiki](features/ordering/order-tracking.md)
    - ✅ Status timeline · Plan 2 Task 1
    - 🟡 Delay alerts · Plan 2 Task 3
      - ✅ Detect a late order from the slot's promised time
      - 📝 Push the notice to the member's phone
      - 💡 2026-12-10 — alert only after 10 minutes late, not at 1 minute · why: drivers are often a few minutes behind, and early alerts were noise in testing · chat 2026-12-10
    - ⏳ Show the driver's name on the timeline · deferred minor, Plan 2 review
  - ✅ **Place an order** `place-order` — lets a member order lunch for a delivery slot in under a minute · [wiki](features/ordering/place-order.md) (pinned)
    - ⛔ Pay by card at checkout · dropped 2026-11-20: payment moved to monthly office invoices
- **Kitchen**
  - ✅ **Publish the daily menu** `daily-menu` — tells members what's for lunch today and how many portions are left · [wiki](features/kitchen/daily-menu.md)
  - 👤 **Menu cut-off time** `menu-cut-off` — gives the kitchen a fixed time after which the day's menu can't change
    - 👤 Kitchen team approves 10:30 as the cut-off
  - 📝 **Weekly menu planning** `weekly-menu` — lets the kitchen plan a whole week's menus on Monday instead of every morning

<details><summary>✅ Done areas (1)</summary>

- **Accounts**
  - ✅ **Office sign-in** `office-sign-in` — lets staff sign in with their work email, so only colleagues can order
    - 💡 2026-10-28 — no passwords, only email links · why: offices didn't want another password to manage · chat 2026-10-28

</details>

<!-- track-progress doc-folders: docs/specs, docs/plans -->
