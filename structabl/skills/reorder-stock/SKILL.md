---
name: reorder-stock
description: "Find Structabl parts to reorder and prepare Structabl purchase orders per supplier. Use when the user asks what to order in Structabl, wants to reorder low Structabl stock or prepare Structabl purchase orders. Requires the Structabl connector."
---

# Reorder Stock

Uses the Structabl connector (the Structabl Mac app must be running and signed in).

Help the user reorder stock:

1. Call suggest_reorder (with maxQuantity (the stock level the user names) when a stock level is given) and show the parts grouped by preferred supplier.
2. Agree with the user per supplier which parts and quantities to order. Partial UoM parts are ordered in pieces of one size: use suggestedSize unless the user chooses another.
3. Create one purchase order per supplier with create_purchase_order.
4. For orders with Partial UoM lines, offer show view lines so the user can review each line's size, then offer to mark the order as ordered.
