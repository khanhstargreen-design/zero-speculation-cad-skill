# Synthetic Example: 6000 × 4000 mm Rectangular Room

A clean, fully synthetic walkthrough showing how the **Zero-Speculation CAD Skill** prevents drift without using any proprietary drawings.

## 1. Source Callouts (Synthetic)
- Grid 1–2 (Horizontal): `6000 mm` (Axial)
- Grid A–B (Vertical): `4000 mm` (Axial)
- Perimeter wall thickness: `200 mm` (Rough, centered on grid = ±100 mm)
- Door D1 on South wall (A): `900 mm` clear opening, starting `1000 mm` east of inner West wall face.

## 2. Dimension Table

| ID | Element | Start Ref | End Ref | Length (mm) | Source | Type | Status |
| :--- | :--- | :--- | :--- | ---: | :--- | :--- | :--- |
| G01 | Grid 1–2 | Axis 1 | Axis 2 | 6000 | DEMO-01 | Axial | Confirmed |
| G02 | Grid A–B | Axis A | Axis B | 4000 | DEMO-01 | Axial | Confirmed |
| W01 | Wall Thickness | — | — | 200 | DEMO-01 | Rough | Confirmed |
| D01 | Door D1 Clear | Inner West + 1000 | +900 | 900 | DEMO-01 | Clear | Confirmed |

## 3. Draft via AutoLISP (`entmake`, `OSMODE = 0`)
- Outer perimeter corners: `(-100, -100)` → `(6100, 4100)` (`6200 × 4200 mm`).
- Inner clear room corners: `(100, 100)` → `(5900, 3900)` (`5800 × 3800 mm`).
- Door D1 clear opening on South wall: `X = 1100` to `X = 2000`.

## 4. Expected 3-Level Read-Back Output
```text
[ZS] Entity counts by layer:
  A-GRID: 4
  A-WALL: 2
  A-DOOR: 2
  A-DIM: 3
[ZS] DIMENSION read-back (DXF code 42):
  DIM #0: 6000.00 mm
  DIM #1: 4000.00 mm
  DIM #2: 900.00 mm
```

If any DXF `42` value differs from the Dimension Table by even `0.1 mm`, stop and fix the geometry before calling `zs-safe-save-as`.
