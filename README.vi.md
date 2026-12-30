# Zero-Speculation CAD Skill

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Agent Skill](https://img.shields.io/badge/Format-Agent%20SKILL.md-0f766e.svg)](skills/autocad-architecture/SKILL.vi.md)
[![AutoCAD MCP](https://img.shields.io/badge/Target-AutoCAD%20MCP%20%2B%20AutoLISP-dc2626.svg)](scripts/readback_verify.lsp)

> **Đừng để AI tự đoán kích thước kiến trúc.**  
> Bộ **Agent Skill + AutoLISP Read-Back Kit** giúp chuyển hồ sơ PDF kiến trúc sang bản vẽ 2D AutoCAD qua MCP với nguyên tắc **Zero Speculation** (không suy diễn, không nội suy sai số).

[English (README.md)](README.md)

---

## Vì sao có repo này?

Khi dùng LLM để dựng bản vẽ kiến trúc trong AutoCAD qua MCP, hầu hết đều gặp lại đúng 4 lỗi sau:

| Lỗi thường gặp | Chuyện gì xảy ra | Cách skill này chặn lỗi |
| :--- | :--- | :--- |
| **Nội suy vector/pixel PDF** | AI nối điểm vector PDF hoặc đo pixel ảnh, trộn nét hatch với đường dim làm méo tường. | **Hierarchy of Truth**: chỉ tin con số ghi kích thước; cấm nội suy vector/pixel. |
| **Dính bắt điểm `OSMODE`** | AutoCAD bật `OSMODE = 4133`, lệnh `LINE`/`PLINE` tự nhảy vào entity kế bên. | Ép `(setvar "OSMODE" 0)` và ưu tiên tạo thực thể trực tiếp bằng `(entmake ...)`. |
| **Tự sửa khi lệch bản vẽ** | Mặt bằng ghi `1820 mm` nhưng Mặt cắt ghi `1670 mm`, AI tự lấy trung bình hoặc chọn đại. | **Discrepancy Protocol**: dừng lại, ghi log cả 2 nguồn và chờ xác nhận. |
| **Treo lệnh `SAVEAS`** | Khi `FILEDIA = 1`, lệnh `SAVEAS` treo dialog hoặc không ghi được file ra đĩa. | Dùng ActiveX `(vla-SaveAs ...)` kèm bước kiểm tra tồn tại và dung lượng file `.dwg`. |
| **File `.dwg` giả dạng** | Script đổi tên file ASCII DXF sang `.dwg`, khiến AutoCAD / `accoreconsole` crash. | Kèm script kiểm tra header nhị phân (`AC10xx` vs `0\\r\\nSECTION`) bằng Python stdlib. |

---

## Quy trình cốt lõi

1. Đọc chuỗi kích thước số từ PDF → điền vào [`templates/dimension_table_template.md`](templates/dimension_table_template.md).
2. Vượt qua **Geometry Gate** (không còn kích thước thiếu hoặc `DISCREPANCY` chưa xử lý).
3. Dựng CAD qua MCP với `OSMODE = 0` và ưu tiên `(entmake ...)`.
4. Chạy **3-level Read-Back** bằng [`scripts/readback_verify.lsp`](scripts/readback_verify.lsp): đếm entity theo layer, đọc đỉnh polyline, đọc mã DXF `42` của `DIMENSION`.
5. Lưu `.dwg` bằng `vla-SaveAs` và chạy `python scripts/verify_dwg_dxf_header.py output.dwg` để xác nhận file nhị phân thật trên đĩa cứng.

Xem bản đầy đủ tiếng Anh tại [README.md](README.md) và hướng dẫn sử dụng chi tiết trong [`skills/autocad-architecture/SKILL.vi.md`](skills/autocad-architecture/SKILL.vi.md).
