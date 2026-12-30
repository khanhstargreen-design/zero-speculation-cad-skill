# Dimension Table & Geometry Gate Template

Copy this table before running any AutoCAD MCP drawing commands.

## Project Info
- **Project:** `<PROJECT_NAME>`
- **Units:** `mm` (`$INSUNITS = 4`)
- **Origin `(0, 0)` Reference:** `<e.g., Intersection of Grid 1 and Grid A>`
- **Source Sheets:** `<e.g., A-101 Existing Plan, A-102 Renovation Plan>`

## Dimension Table

| ID | Element | Start Ref | End Ref | Length (mm) | Source (Sheet / Zone) | Type (`Axial`/`Clear`/`Rough`/`Finish`) | Status (`Confirmed`/`DISCREPANCY`/`Unknown`) |
| :--- | :--- | :--- | :--- | ---: | :--- | :--- | :--- |
| G01 | Grid 1–2 | Axis 1 | Axis 2 | | | Axial | |
| G02 | Grid A–B | Axis A | Axis B | | | Axial | |
| C01 | Column 1A | — | — | | | Rough | |
| W01 | Outer Wall North | | | | | Rough | |
| P01 | Interior Partition | | | | | Finish | |
| D01 | Door Opening | | | | | Clear | |

## Geometry Gate Checklist
- [ ] Grid lines are confirmed.
- [ ] Overall bounding dimensions match cumulative chains (`A + B + C = Total`).
- [ ] Major bay divisions are confirmed.
- [ ] Wall thicknesses are confirmed.
- [ ] Column sizes are confirmed.
- [ ] Door/window positions are confirmed (or explicitly marked `Unknown`).
- [ ] Zero unresolved `DISCREPANCY` rows affecting current drawing scope.
