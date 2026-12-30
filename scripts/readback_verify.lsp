;;; readback_verify.lsp
;;; Zero-Speculation CAD Kit — AutoLISP helpers for AutoCAD MCP workflows
;;; Features:
;;;   1. Initialize standard architectural layers
;;;   2. Disable Osnap safely before drafting
;;;   3. Count entities by layer
;;;   4. Read back LWPOLYLINE vertex lists
;;;   5. Read back DIMENSION measured values (DXF group code 42)
;;;   6. Save DWG safely via ActiveX vla-SaveAs (avoids FILEDIA dialog hangs)

(vl-load-com)

(defun zs-disable-osnap ()
  (setvar "OSMODE" 0)
  (princ "\n[ZS] OSMODE set to 0.")
  (princ)
)

(defun zs-ensure-layer (layer-name color-index)
  (if (not (tblsearch "LAYER" layer-name))
    (entmake
      (list
        (cons 0 "LAYER")
        (cons 100 "AcDbSymbolTableRecord")
        (cons 100 "AcDbLayerTableRecord")
        (cons 2 layer-name)
        (cons 70 0)
        (cons 62 color-index)
        (cons 6 "Continuous")
      )
    )
  )
)

(defun zs-init-arch-layers ()
  (zs-disable-osnap)
  (zs-ensure-layer "A-GRID" 1)       ; Red
  (zs-ensure-layer "A-WALL" 2)       ; Yellow
  (zs-ensure-layer "A-WINDOW" 3)     ; Green
  (zs-ensure-layer "A-DOOR" 4)       ; Cyan
  (zs-ensure-layer "A-FURNITURE" 8)  ; Gray
  (zs-ensure-layer "A-DIM" 7)        ; White
  (zs-ensure-layer "A-TEXT" 7)       ; White
  (princ "\n[ZS] Standard architectural layers initialized.")
  (princ)
)

(defun zs-count-by-layer (layer-name / ss)
  (setq ss (ssget "_X" (list (cons 8 layer-name))))
  (if ss (sslength ss) 0)
)

(defun zs-report-layer-counts (/ layers)
  (setq layers '("A-GRID" "A-WALL" "A-WINDOW" "A-DOOR" "A-FURNITURE" "A-DIM" "A-TEXT"))
  (princ "\n[ZS] Entity counts by layer:")
  (foreach lyr layers
    (princ (strcat "\n  " lyr ": " (itoa (zs-count-by-layer lyr))))
  )
  (princ)
)

(defun zs-dump-lwpolyline-vertices (layer-name / ss i ent data pts)
  (setq ss (ssget "_X" (list (cons 0 "LWPOLYLINE") (cons 8 layer-name))))
  (if ss
    (progn
      (setq i 0)
      (while (< i (sslength ss))
        (setq ent (ssname ss i)
              data (entget ent)
              pts '())
        (foreach pair data
          (if (= (car pair) 10)
            (setq pts (cons (cdr pair) pts))
          )
        )
        (princ (strcat "\n[ZS] LWPOLYLINE #" (itoa i) " vertices: " (vl-princ-to-string (reverse pts))))
        (setq i (1+ i))
      )
    )
    (princ (strcat "\n[ZS] No LWPOLYLINE entities on layer " layer-name "."))
  )
  (princ)
)

(defun zs-dump-dimensions (/ ss i ent data val)
  (setq ss (ssget "_X" '((0 . "DIMENSION"))))
  (if ss
    (progn
      (setq i 0)
      (princ "\n[ZS] DIMENSION read-back (DXF code 42):")
      (while (< i (sslength ss))
        (setq ent (ssname ss i)
              data (entget ent)
              val (cdr (assoc 42 data)))
        (princ (strcat "\n  DIM #" (itoa i) ": " (rtos val 2 2) " mm"))
        (setq i (1+ i))
      )
    )
    (princ "\n[ZS] No DIMENSION entities found.")
  )
  (princ)
)

(defun zs-safe-save-as (full-path / doc)
  (setq doc (vla-get-ActiveDocument (vlax-get-acad-object)))
  (vla-ZoomExtents (vlax-get-acad-object))
  (vla-SaveAs doc full-path)
  (princ (strcat "\n[ZS] Saved via ActiveX to: " full-path))
  (princ)
)
