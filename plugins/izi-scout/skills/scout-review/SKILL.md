---
name: scout-review
description: Đánh giá một app sau phát hành so với dự đoán của izi-scout, quyết định mở rộng / sửa / dừng, và ghi bài học để chỉnh thang điểm cho các vòng sau. Dùng khi người dùng gõ /scout-review IDEA-xxx, thường ở ngày 14 và ngày 30 sau khi lên store.
---

# BẠN LÀ ĐIỀU PHỐI — giao `market-analyst` và `critic`
`$ARGUMENTS`: `IDEA-xxx` + tuỳ chọn `d14` / `d30` (mặc định tính từ ngày phát hành trong thẻ) + tuỳ chọn đường dẫn file số liệu (CSV/ảnh chụp bảng điều khiển người dùng xuất ra).

1. **Lấy số thật.** Nguồn theo thứ tự: file người dùng đưa → **số của izi-marketing** trong dự án app (thẻ ý tưởng có dòng `Dự án: <đường dẫn>`; không có thì thử `apps/<slug>/`, `../<slug>/`): `mkt/METRICS.md` mục `## Phễu sản phẩm` (đúng các cột cần bên dưới, kèm `NGÀY PHÁT HÀNH`), `mkt/WEEKLY_REPORT.md`, `mkt/aso/RANK_LOG.md` (vị trí từ khoá), `mkt/PRODUCT_FEEDBACK.md` (nỗi đau mới) → công cụ nối sẵn trong phiên (Sensor Tower, bảng điều khiển store, công cụ subscription) → hỏi người dùng MỘT lần các số còn thiếu bằng AskUserQuestion hoặc bảng điền. Ô nào `mkt/METRICS.md` ghi `n/a` thì coi là thiếu; có ≥ một nửa số tối thiểu thì làm tiếp với phần có, ghi rõ phần thiếu trong file review thay vì dừng. Cần tối thiểu: lượt cài, chi tiêu quảng cáo, tỉ lệ hoàn tất onboarding, tỉ lệ xem paywall, trial bắt đầu, trả tiền, giữ chân ngày 1 và ngày 7, doanh thu, điểm và số đánh giá.
   Không có số nào → `STATUS: NEED_HUMAN`, không đoán.
2. Giao `market-analyst`: lập bảng `Chỉ số | Mốc trong brief | Thực tế | Nguồn` vào `scout/reviews/IDEA-xxx-D<n>.md`; đọc review mới của chính app này (nỗi đau mới, lời khen lặp lại); so vị trí từ khoá với mục tiêu trong brief.
3. Giao `critic`: đọc file review + thẻ gốc + VALIDATION → quyết định một trong ba, kèm lý do bằng số:
   - **MỞ RỘNG**: đạt mốc dừng trong brief và doanh thu mỗi lượt cài vượt chi phí mỗi lượt cài (hoặc tải tự nhiên tăng đều với track `ads`). Ghi bước mở rộng cụ thể: thêm thị trường, thêm ngân sách, thêm nền tảng.
   - **SỬA**: có MỘT điểm nghẽn rõ trong phễu (vd xem paywall cao, trial thấp). Ghi đúng điểm đó, giả thuyết sửa, và mốc đo lại. Không liệt kê quá 2 việc.
   - **DỪNG**: dưới mốc dừng ở cả D14 và D30, hoặc không có điểm nghẽn nào sửa được trong 1 tuần.
   Critic cũng ghi mục "Dự đoán nào của scout sai" — so từng ước lượng trong thẻ với thực tế.
4. Bạn ghi bài học vào `scout/LESSONS.md` (≤3 dòng mỗi lần review). Bài học lặp lại ở 2 ý tưởng trở lên → thêm một dòng vào `## Chỉnh thang điểm`.
5. Cập nhật bảng IDEAS (`scaled` / `iterating` / `killed`). Quyết định SỬA → in yêu cầu thay đổi ngắn gọn để người dùng đưa cho team code (`/team` với mô tả thay đổi; nghẽn do lỗi người dùng báo thì `/team feedback`). Quyết định DỪNG → nhắc `/mkt stop` ở dự án app để team marketing ngừng đăng. Quyết định MỞ RỘNG có thêm thị trường → gợi ý chạy `gtm` lại cho thị trường mới.

In cho người dùng: quyết định, bảng chỉ số, một câu lý do. Không tô hồng: app dưới mốc thì nói dưới mốc.
