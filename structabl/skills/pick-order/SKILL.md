---
name: pick-order
description: "Pick Structabl stock for a Structabl production order or project, with shortages and order suggestions. Use when the user wants to pick, issue or collect stock for a Structabl production order (LOT) or project. Requires the Structabl connector."
---

# Pick Production Order or Project

Uses the Structabl connector (the Structabl Mac app must be running and signed in).

Pick stock for (the LOT or project number the user names):

1. Find it with search (type production_order or project).
2. Call pick_items with dryRun: true; the page shows lines, sources per size/location, registration numbers and shortages.
3. Offer the shortage suggestions (create_purchase_order for parts, create_production_order for sub-assemblies); create them only when the user asks. When it asks fillFromOtherSizes, ask the user.
4. Pick with the Pick button in the page, or by calling pick_items with exactly the reviewed plan after the user confirms.
5. For a production order, offer update_production_order status completed when the work is done; that books the assemblies into stock.
