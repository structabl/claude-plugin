---
name: reserve-project
description: "Reserve Structabl stock for a Structabl project's deliverables and pick it when the project is ready. Use when the user wants to reserve or set aside Structabl stock for a Structabl project or its deliverables. Requires the Structabl connector."
---

# Reserve Project Stock

Uses the Structabl connector (the Structabl Mac app must be running and signed in).

Reserve stock for project (the project number the user names):

1. Find it with search type project and read its deliverables with get include lines.
2. Call add_reservations with dryRun: true per item and show which stock would be reserved.
3. After the user confirms, call add_reservations without dryRun. show view reservations shows who holds an item's stock.
4. When the project is ready, update_project status picked picks every deliverable's reserved stock; moving back from picked returns it (ask the user about keepReservations).
