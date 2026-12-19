---
name: trace-serial
description: "Find where a serialized piece in Structabl is now, where it came from and what it contains. Use when the user asks where a Structabl serial or registration number went, what it was built into, or which Structabl delivery shipped it. Requires the Structabl connector."
---

# Trace Serial

Uses the Structabl connector (the Structabl Mac app must be running and signed in).

Trace serial (the registration (serial) number the user names):

1. Call search with type inventory and query = the serial number; ask the user to choose when several items share it.
2. Call get with type inventory, the piece's id and include trace and components.
3. Answer with where it is now (holder, location or delivery), what it is built into, its components and its history from purchase order to delivery, newest first.
4. Offer to open the purchase order, production order, project or delivery it passed through; never change anything.
