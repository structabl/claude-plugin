---
name: partial-unit-of-measure
description: "Explain Structabl's Partial Unit of Measure and set up Structabl parts ordered in pieces but used by length, weight or volume. Use when the user asks what Partial Unit of Measure (Partial UoM) in Structabl is, or creates or changes Structabl parts for material such as cable reels, hose rolls, steel bars or tubes, wooden planks or buckets, or a tool returns partial_unit_candidate. Requires the Structabl connector."
---

# Partial Unit of Measure

Uses the Structabl connector (the Structabl Mac app must be running and signed in).

Explain and set up Partial Unit of Measure for (the part name or number the user names):

1. Explain the concept: a Partial UoM part is ordered and stocked as whole pieces of a fixed size but used by an amount in m, kg or l, e.g. a 100 m cable reel, a 50 m hose roll, a 6 m steel bar or tube, a 4.2 m wooden plank, a 20 l bucket. Purchase lines, quantities and prices count pieces of one size; a BOM uses pieces × measure per piece (e.g. 4 × 0.6 m); stock is kept per size in whole pieces plus remainders (cut-offs).
2. Contrast it with plain units: a part bought and used per piece (bolt, ready-cut part) stays pcs; material bought by the m, kg or l without fixed piece sizes (cut to order by the supplier) may stay in that unit.
3. Find the part with search, or collect name and number for a new one. Ask the user which piece sizes it is bought in and the unit it is used in; never guess sizes.
4. New part: create_parts with unit pcs, partialUnit and sizes. Existing part: update_items partialUnit, then set_inventory_sizes with the sizes.
5. Prices are per piece of a size: set them with set_item_suppliers (one entry per supplier and size) or update_items pricing.
6. Offer show view inventory to see the stock per size and the remainders.
