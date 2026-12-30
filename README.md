# Zero-Speculation CAD Skill

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Agent Skill](https://img.shields.io/badge/Format-Agent%20SKILL.md-0f766e.svg)](skills/autocad-architecture/SKILL.md)
[![AutoCAD MCP](https://img.shields.io/badge/Target-AutoCAD%20MCP%20%2B%20AutoLISP-dc2626.svg)](scripts/readback_verify.lsp)

> **Stop letting AI agents guess architectural dimensions.**  
> A battle-tested **Agent Skill + AutoLISP Read-Back Kit** that turns architectural PDFs into geometrically accurate 2D AutoCAD drawings via MCP—with zero dimension hallucination.

[Tiếng Việt (README.vi.md)](README.vi.md)

![Zero-Speculation PDF to AutoCAD Drafting](assets/screenshot_1_cad_verified.png)

---

## Why This Exists

When LLMs draw architectural plans in AutoCAD via MCP, they almost always fail in the same 4 ways:

| Failure Mode | What Usually Goes Wrong | How This Skill Prevents It |
| :--- | :--- | :--- |
| **Vector/Pixel Guessing** | Agents trace PDF vector paths or measure image pixels, mixing hatch lines with dimension lines and warping outer walls. | **Hierarchy of Truth**: numerical dimension callouts only. Vector/pixel interpolation is strictly forbidden. |
| **Osnap Hijacking** | AutoCAD leaves `OSMODE = 4133` enabled, so `LINE`/`PLINE` commands silently snap to nearby entities. | Forces `(setvar "OSMODE" 0)` and prefers direct DXF database creation via `(entmake ...)`. |
| **Silent Discrepancies** | When Plan (`HT-01`) says `1820 mm` and Section (`KT-02`) says `1670 mm`, agents silently average or pick one. | **Discrepancy Protocol**: freeze, log both values with sheet references, and ask before drawing. |
| **Hanging `SAVEAS`** | Automated `SAVEAS` stalls waiting for a GUI dialog when `FILEDIA = 1`, or writes nothing to disk. | Uses ActiveX `(vla-SaveAs ...)` followed by a mandatory disk existence and byte-size check. |
| **Fake `.dwg` Exports** | Scripts rename an ASCII DXF file to `.dwg`, which silently crashes AutoCAD / `accoreconsole`. | Includes a zero-dependency binary header verifier (`AC10xx` vs. `0\\r\\nSECTION`). |

---

## Workflow at a Glance

```mermaid
flowchart LR
    A["Architectural PDF"] --> B["Dimension Table<br/>(Numerical Callouts Only)"]
    B --> C{"Geometry Gate<br/>All Confirmed?"}
    C -- "No / Discrepancy" --> D["STOP & Report<br/>Discrepancy Log"]
    C -- "Yes" --> E["AutoCAD MCP / AutoLISP<br/>OSMODE=0 + entmake"]
    E --> F["3-Level Read-Back<br/>Count · Vertices · DXF 42"]
    F --> G["vla-SaveAs .dwg<br/>+ Disk Verify"]
```

---

## What's Inside

```text
zero-speculation-cad-skill/
├── README.md                          # English overview (this file)
├── README.vi.md                       # Vietnamese overview
├── LICENSE                            # MIT License
├── skills/
│   └── autocad-architecture/
│       ├── SKILL.md                   # English Agent Skill (drop into .agents/skills/ or .claude/skills/)
│       └── SKILL.vi.md                # Original Vietnamese Agent Skill
├── templates/
│   ├── dimension_table_template.md    # Mandatory Dimension Table + Geometry Gate checklist
│   └── discrepancy_log_template.md    # Sheet-to-sheet conflict tracker
├── scripts/
│   ├── readback_verify.lsp            # AutoLISP helpers: layers, OSMODE=0, read-back, vla-SaveAs
│   └── verify_dwg_dxf_header.py       # Stdlib Python check: binary DWG magic vs. disguised DXF
└── examples/
    └── synthetic_room_example.md      # Clean 6000 × 4000 mm end-to-end walkthrough
```

---

## Quick Start

### 1. Install the Skill
Copy `skills/autocad-architecture/` into your agent's skills directory:

- **Antigravity / Open Agent Format:** `.agents/skills/autocad-architecture/SKILL.md`
- **Claude Code:** `.claude/skills/autocad-architecture/SKILL.md`
- **Cursor / Other Agents:** Reference `skills/autocad-architecture/SKILL.md` in your rules/instructions.

### 2. Run the Workflow
1. Ask your agent to extract dimensions from your PDF into a table using [`templates/dimension_table_template.md`](templates/dimension_table_template.md).
2. Confirm every **Geometry Gate** item is checked (`Confirmed`, zero unresolved `DISCREPANCY`).
3. Let the agent draw via AutoCAD MCP using `(setvar "OSMODE" 0)` and `(entmake ...)` — never interpolating from PDF vector paths.
4. Load [`scripts/readback_verify.lsp`](scripts/readback_verify.lsp) in AutoCAD to verify entity counts, polyline vertices, and real DXF code `42` dimension values before saving with `vla-SaveAs`.
5. Run the binary header check on your saved output (zero dependencies, Python 3.9+):
   ```bash
   python scripts/verify_dwg_dxf_header.py output.dwg
   ```

---

## Core Rules (TL;DR)

1. **Numerical dimension callouts > detail drawings > never interpolate PDF vectors/pixels.**
2. **Always classify dimensions:** Axial (grid), Clear (inside), Rough (out-to-out), or Finish.
3. **No Dimension Table = No Geometry.**
4. **No Guessing on Discrepancies:** log both sheets and stop for human sign-off.
5. **Trust Read-Back, Not Intent:** verify entity count, vertex coordinates, DXF `42` dimension values, and non-zero `.dwg` file size on disk.

---

## Contributing

Issues and PRs are welcome—especially real-world AI-CAD failure modes, additional AutoLISP/Python read-back checks, or adaptations for Revit / Blender / FreeCAD MCP servers.

## License

Released under the [MIT License](LICENSE).
