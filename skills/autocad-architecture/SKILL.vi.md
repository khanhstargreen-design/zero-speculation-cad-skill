---
name: autocad-architecture
description: Quy trình chuẩn hóa bóc tách hồ sơ PDF kiến trúc, đối soát kích thước số học, kiểm soát discrepancy, dựng 2D AutoCAD qua MCP, read-back verification và lưu DWG.
---

# Quy trình Kiến trúc: PDF -> Phân tích Kích thước -> AutoCAD MCP -> Verification

Tài liệu này chuẩn hóa toàn bộ quy trình làm việc từ hồ sơ bản vẽ PDF (Hiện trạng, Phá dỡ, Cải tạo, Mặt cắt, Chi tiết) sang mô hình bản vẽ 2D trong AutoCAD bằng AutoCAD MCP, đảm bảo tính chính xác hình học và loại trừ hoàn toàn các lỗi sai số do nội suy.

---

## 1. Mục tiêu Workflow
1. **Chuyển dịch chính xác 100%:** Dựng lại bản vẽ 2D từ hồ sơ PDF thiết kế kỹ thuật thi công mà không làm sai lệch ý đồ kiến trúc và chuỗi kích thước số học.
2. **Chuẩn hóa dữ liệu đầu vào cho 3D:** Bản vẽ DWG 2D hoàn thiện phải có layer sạch, polyline khép kín (`closed LWPOLYLINE`) chuẩn xác, sẵn sàng làm profile để extrude/dựng hình 3D.
3. **Kiểm soát tính toàn vẹn (Zero Speculation):** Tuyệt đối không tự suy diễn, không tự bịa kích thước khi hồ sơ không cung cấp.

---

## 2. Quy tắc đọc Kích thước & Ưu tiên Nguồn Dữ liệu

1. **Ưu tiên 1 (Cao nhất): Con số kích thước ghi trên bản vẽ (Numerical Dimension Callout)**  
   Phải đọc trực tiếp chuỗi cộng dồn: `A + B + C = Tổng`.
2. **Ưu tiên 2: Bản vẽ chi tiết trích xuất tỉ lệ lớn (1/20, 1/25)**  
   Khi mặt bằng tổng thể (1/100) không ghi rõ cấu tạo cửa, vách, bậu cửa, phải tra cứu bản vẽ chi tiết tương ứng.
3. **CẤM TUYỆT ĐỐI:**  
   Không nội suy tọa độ từ vector PDF hay đo pixel từ ảnh crop để thay thế cho con số kích thước có sẵn. Vector trích xuất từ PDF chỉ dùng để tham khảo vị trí tương đối.

---

## 3. Phân biệt 4 Loại Kích thước Kiến trúc
1. **Khoảng cách tim trục (Axial):** Tim kết cấu đến tim kết cấu.
2. **Kích thước thông thủy (Clear / Inside):** Lọt lòng giữa hai mặt hoàn thiện.
3. **Kích thước phủ bì / Thô (Rough / Out-to-Out):** Bao ngoài kết cấu chưa tính trát/ốp.
4. **Kích thước hoàn thiện (Finish):** Đã bao gồm lớp vữa trát, gạch ốp hoặc tấm ốp.

---

## 4. Nguyên tắc xử lý Mâu thuẫn Kích thước (Discrepancy Protocol)
1. **Không tự ý sửa hay trung bình hóa số liệu.**
2. **Dừng lại và ghi log discrepancy** gồm tên 2 bản vẽ, vị trí và giá trị mâu thuẫn.
3. **Báo cáo rõ ràng cho người dùng** trước khi dựng phần bị ảnh hưởng.

---

## 5. Dimension Table — BẮT BUỘC trước khi dựng CAD

| ID | Đối tượng | Điểm bắt đầu | Điểm kết thúc | Chiều dài | Nguồn | Loại kích thước | Confidence |
| :--- | :--- | :--- | :--- | ---: | :--- | :--- | :--- |
| G01 | Grid 1-2 | Axis 1 | Axis 2 | 3800 | HT-01 | Tim trục | Confirmed |
| W01 | Tường | ... | ... | ... | HT-01 | Phủ bì | Confirmed |
| VN01 | Vách | ... | ... | ... | CT-01 | Thông thủy | Confirmed |

---

## 6. Geometry Gate — Điều kiện Chặn Chuyển Pha
- [ ] Grid đã xác định.
- [ ] Overall dimensions đã xác định.
- [ ] Các khoảng chia chính đã xác định.
- [ ] Wall thickness đã xác định.
- [ ] Column sizes đã xác định.
- [ ] Door/window positions đã xác định hoặc đánh dấu `Unknown`.
- [ ] Mọi discrepancy liên quan đã được ghi nhận.

---

## 7. Quy tắc sử dụng AutoCAD MCP Backend
1. Đặt `(setvar "OSMODE" 0)` trước khi tạo entity bằng lệnh vẽ.
2. Ưu tiên `(entmake ...)` trực tiếp ở cấp cơ sở dữ liệu DXF; thứ hai mới dùng tool native với tọa độ tường minh.
3. Không xóa hoặc sửa đối tượng gốc / mốc kiểm tra kết nối.

---

## 8. Quy trình Kiểm tra 3 Cấp (Read-back Verification)
1. **Entity Count:** Đếm số lượng entity theo từng layer.
2. **Bounding Box & Vertex:** Truy vấn danh sách đỉnh polyline qua AutoLISP.
3. **Dimension Read-back:** Đọc mã DXF `42` của thực thể `DIMENSION`.

---

## 9. Quy tắc Lưu File DWG
Luôn lưu bằng ActiveX/COM để tránh treo hộp thoại `FILEDIA = 1`:
```lisp
(vl-load-com)
(vla-SaveAs (vla-get-ActiveDocument (vlax-get-acad-object)) "C:\\path\\to\\file.dwg")
```
Sau đó xác nhận file tồn tại và dung lượng `> 0 bytes` trên đĩa cứng.
