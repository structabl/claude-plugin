---
name: receive-order
description: "Book a delivered Structabl purchase order into Structabl stock after reviewing the plan. Use when a supplier delivery for a Structabl purchase order arrived or the user wants to receive or book in a Structabl purchase order. Requires the Structabl connector."
---

# Receive Purchase Order

Uses the Structabl connector (the Structabl Mac app must be running and signed in).

Receive purchase order (the PO number the user names):

1. Find it with search type purchase_order.
2. Call receive_purchase_order with dryRun: true; the page shows the plan (delivered pieces per line, registration numbers).
3. Ask the user what differs from the delivery (fewer pieces, registration numbers) and adjust the lines.
4. Book it with the Receive button in the page, or by calling receive_purchase_order with exactly the reviewed plan after the user confirms.
