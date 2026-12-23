# Tiffin progress

> Tracked at `3f9c2d1` on `main` · 2026-12-13
> Legend: ✅ done · 🟡 in progress · 📝 planned · ⏳ pending · 👤 needs you · ⛔ dropped · 💡 decision

## Next up

- 👤 Ask the kitchen team to approve the 10:30 menu cut-off → [rules](products/kitchen/daily-menu/README.md)
- 📝 Next proposed: Weekly menu planning

## Tree

- **Project**
  - 💡 2026-11-02 — orders are tied to pickup slots, not to a person's desk · why: the kitchen cooks for fixed times, so slots are what it plans around · [wiki](products/ordering-app/place-order/README.md)
- **Ordering**
  - ✅ **Track an order** `order-tracking` — lets someone see where their lunch is without phoning the kitchen · [wiki](products/ordering-app/order-tracking/README.md)
    - ✅ Status timeline · Plan 2 Task 1
    - ✅ Delay alerts · Plan 2 Task 3
      - ✅ Detect a late order from the slot's end time
      - ✅ Push the notice to the member's phone
      - 💡 2026-12-10 — alert only after 10 minutes late, not at 1 minute · why: the kitchen is often a few minutes behind, and early alerts were noise in testing · chat 2026-12-10
    - ⏳ Show the counter number on the timeline · deferred minor, Plan 2 review
  - ✅ **Place an order** `place-order` — lets a member order lunch for a pickup slot in under a minute · [wiki](products/ordering-app/place-order/README.md) (pinned)
    - ⛔ Pay by card at checkout · dropped 2026-11-20: payment moved to payroll deduction
- **Kitchen**
  - ✅ **Publish the daily menu** `daily-menu` — tells members what's for lunch today and how many portions are left · [wiki](products/kitchen/daily-menu/README.md)
  - 👤 **Menu cut-off time** `menu-cut-off` — gives the kitchen a fixed time after which the day's menu can't change
    - 👤 Kitchen team approves 10:30 as the cut-off
  - 📝 **Weekly menu planning** `weekly-menu` — lets the kitchen plan a whole week's menus on Monday instead of every morning

<details><summary>✅ Done areas (1)</summary>

- **Accounts**
  - ✅ **Office sign-in** `office-sign-in` — lets staff sign in with their work email, so only colleagues can order
    - 💡 2026-10-28 — no passwords, only email links · why: offices didn't want another password to manage · chat 2026-10-28

</details>

<!-- track-progress doc-folders: docs/specs, docs/plans -->
