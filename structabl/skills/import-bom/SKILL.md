---
name: import-bom
description: "Turn a BOM file into a Structabl assembly, creating missing parts after you confirm. Use when the user attaches or pastes a BOM or parts list and wants it as an assembly in Structabl. Requires the Structabl connector."
---

# Import BOM

Uses the Structabl connector (the Structabl Mac app must be running and signed in).

Import the BOM into Structabl as an assembly:

1. Read the file and map its columns (part number, name, quantity, unit, measure); ask the user when a column is unclear.
2. Call match_bom_lines. A component is quantity pieces × measure per piece (e.g. 4 × 0.6 m); ask for a missing measure.
3. Show every question with its suggestions in one go and resolve them with the user. Material bought in pieces of a fixed size but used by an amount (bars, profiles, sheets, rolls): ask whether it is Partial Unit of Measure and which sizes (match_bom_lines and create_parts ask this as partial_unit_candidate); never create it with unit m.
4. After the user agrees, create the new parts with create_parts (Partial UoM: partialUnit + sizes).
5. Create sub-assemblies first (bottom-up), then the assembly with create_assembly_from_bom using the item ids.
