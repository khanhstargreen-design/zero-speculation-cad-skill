---
name: autocad-architecture
description: Zero-speculation workflow for extracting numerical dimensions from architectural PDFs, resolving sheet discrepancies, drafting 2D AutoCAD drawings via MCP/AutoLISP, running 3-level read-back verification, and safely saving DWG files.
---

# Architecture Workflow: PDF -> Dimension Analysis -> AutoCAD MCP -> Read-Back Verification

This skill standardizes how an AI agent translates architectural PDF drawings (Existing, Demolition, Renovation, Sections, Details) into clean 2D AutoCAD `.dwg` drawings via AutoCAD MCP—eliminating dimension hallucination and geometry drift.

---

## 1. Goals
1. **100% Numerical Fidelity:** Reproduce 2D architectural geometry strictly from labeled dimension chains on the source drawings.
2. **3D-Ready CAD Output:** Produce clean layers and closed `LWPOLYLINE` profiles ready for extrusion in Revit, SketchUp, 3ds Max, or Blender.
3. **Zero Speculation:** Never invent, average, or interpolate missing dimensions.

---

## 2. Hierarchy of Truth (Reading Dimensions)

1. **Priority 1 — Explicit Numerical Dimension Callouts:**  
   The number printed on a dimension line is the highest source of truth. Always verify cumulative chains: `A + B + C = Total`.
2. **Priority 2 — Large-Scale Detail Drawings (1:20, 1:25):**  
   Use detail sheets when an overall plan (1:100) omits wall buildup, door frame, or sill details.
3. **Strictly Forbidden:**  
   Never interpolate geometry from PDF vector paths (e.g., PyMuPDF path extraction) or measure pixels from cropped images to replace or fabricate dimension values. Vectors/images may only confirm relative ordering and topology.

---

## 3. Architectural Dimension Types

Always classify each dimension before modeling:
1. **Axial:** Centerline-to-centerline of structural grids/columns. Immutable global reference.
2. **Clear / Inside:** Finished face to finished face (e.g., room clear width, door clear opening).
3. **Rough / Out-to-Out:** Unfinished structural outer dimensions (columns, bare masonry walls).
4. **Finish:** Includes plaster, tile, gypsum board, or cladding buildup.

---

## 4. Discrepancy Protocol

When two sheets disagree (e.g., Plan says `1820 mm`, Section says `1670 mm`):
1. **Never average or silently override.**
2. **Freeze affected geometry** and log both values, sheet IDs, and locations in a Discrepancy Log.
3. **Report to the user** and wait for explicit confirmation before drafting the affected element.

---

## 5. Mandatory Dimension Table

Create and confirm a Dimension Table **before** issuing any drawing commands:

| ID | Element | Start Ref | End Ref | Length (mm) | Source (Sheet/Zone) | Type | Status |
| :--- | :--- | :--- | :--- | ---: | :--- | :--- | :--- |
| G01 | Grid 1-2 | Axis 1 | Axis 2 | 3800 | A-101 | Axial | Confirmed |
| W01 | North Wall | Axis 1 | Axis 2 | 3800 | A-101 | Rough | Confirmed |
| VN01 | Partition | Inner W | Door D1 | 1200 | A-201 | Clear | Confirmed |

Rules:
- No Dimension Table = No geometry creation.
- Every row must cite a sheet/page and zone.
- Conflicting values must be marked `DISCREPANCY`.
- Only `Confirmed` rows may drive coordinates.

---

## 6. Geometry Gate (Blocking Checklist)

Do **not** move from PDF analysis to AutoCAD drafting until all apply:
- [ ] Grid lines are confirmed.
- [ ] Overall bounding dimensions are confirmed.
- [ ] Major bay divisions are confirmed.
- [ ] Wall thicknesses are confirmed.
- [ ] Column sizes are confirmed.
- [ ] Door/window positions are confirmed or explicitly marked `Unknown`.
- [ ] Every related discrepancy is logged and resolved (or explicitly deferred by the user).

> If data is missing, **STOP and report what is missing**. Do not guess to keep going.

---

## 7. AutoCAD MCP Backend Rules

1. **Disable Osnap (`OSMODE = 0`):**  
   AutoCAD often defaults to `OSMODE = 4133`, causing command-based drafting to snap unpredictably onto nearby entities. Always run `(setvar "OSMODE" 0)` before drawing.
2. **Creation Priority:**
   - **Best:** AutoLISP `(entmake ...)` — writes directly to the DXF database, immune to Osnap and viewport state.
   - **Second:** Native MCP tools (`create_line`, `create_rectangle`, `create_polyline`) with explicit numeric coordinates.
3. **Protect Baseline/Test Entities:**  
   Never delete or mutate existing reference/anchor entities without explicit user approval.

---

## 8. Step-by-Step Drafting Order

1. **Initialize Layers** (AIA / TCVN standard):
   - `A-GRID` (Color 1 — Red): Grid axes and bubbles.
   - `A-WALL` (Color 2 — Yellow): Walls, columns, structural partitions.
   - `A-DOOR` (Color 4 — Cyan): Frames, leaves (90° open), swing arcs.
   - `A-WINDOW` (Color 3 — Green): Windows and fixed glazing.
   - `A-FURNITURE` (Color 8 — Gray): Furniture and fixtures.
   - `A-DIM` (Color 7 — White): Verification dimensions.
   - `A-TEXT` (Color 7 — White): Room names, levels, door tags.
2. **Lock Dimension Table.**
3. **Pass Geometry Gate.**
4. **Draw Global Grid** from an explicit origin `(X0, Y0)`.
5. **Draw Existing Columns & Perimeter Walls** as closed `LWPOLYLINE` entities.
6. **Draw Renovation Elements** (new partitions, demolition markers) with exact wall thickness.
7. **Draw Doors & Windows** inside wall openings with swing arcs.
8. **Add Verification Dimensions & Labels** (`DIMLINEAR`, `TEXT`).

---

## 9. Three-Level Read-Back Verification

After every drafting phase, verify directly from the AutoCAD database:
1. **Entity Count by Layer:** Confirm expected count and zero stray/orphan entities.
2. **Vertex & Bounding-Box Check:** Query polyline vertices via AutoLISP and verify lengths and corner coordinates match the Dimension Table.
3. **Measured Dimension Check (DXF Group Code `42`):** Read actual measured values from `DIMENSION` entities and confirm 100% match with design callouts.

---

## 10. Safe DWG Saving

1. **Avoid Hanging `SAVEAS` Dialogs:**  
   Use COM/ActiveX instead of interactive command-line `SAVEAS`:
   ```lisp
   (vl-load-com)
   (vla-SaveAs (vla-get-ActiveDocument (vlax-get-acad-object)) "C:\\path\\to\\output.dwg")
   ```
2. **Verify on Disk:** Confirm the `.dwg` file exists and is `> 0 bytes` using Python or shell tools.
3. **Zoom Extents** before saving so the drawing opens cleanly framed.
