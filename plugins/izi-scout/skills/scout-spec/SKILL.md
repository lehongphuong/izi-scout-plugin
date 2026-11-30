---
name: scout-spec
description: Viết bộ bàn giao cho một ý tưởng đã duyệt của izi-scout — REQUIREMENTS.md cho team code (đưa thẳng vào /team-build của izi-team) và MARKETING_BRIEF.md cho team marketing. Dùng khi người dùng gõ /scout-spec IDEA-xxx, hoặc được skill scout gọi ở bước bàn giao, hoặc người dùng đưa một ý tưởng app sẵn có và muốn có đặc tả + brief.
---

# BẠN LÀ ĐIỀU PHỐI — giao `product` và `gtm`, không tự viết
`$ARGUMENTS`: `IDEA-xxx` (thẻ có sẵn trong `scout/ideas/`), hoặc một mô tả ý tưởng tự do.

1. **Mô tả tự do, chưa có thẻ** → giao `idea-maker` tạo MỘT thẻ từ mô tả (ghi rõ `nguồn: người dùng đưa`), rồi `market-analyst` + `critic` chấm như thường. Điểm dưới 55 → vẫn làm tiếp vì người dùng đã quyết, nhưng in cảnh báo kèm lý do mạnh nhất để không làm.
2. Thẻ chưa có `handoff/IDEA-xxx/VALIDATION.md` → giao `validator` trước (bỏ qua nếu có tham số `no-validate`).
3. Giao SONG SONG:
   - `product` → `scout/handoff/IDEA-xxx/REQUIREMENTS.md` theo khuôn bên dưới;
   - `gtm` → `scout/handoff/IDEA-xxx/MARKETING_BRIEF.md`.
4. Giao `critic` soát chéo hai file (xem Bước 6 của skill scout). Sửa tối đa 2 lần.
5. Cập nhật bảng IDEAS (`handed-off`), in hai lệnh kế tiếp cho người dùng.

Ghi STATE như skill scout (`STATUS: RUNNING`, `BƯỚC: 6`; xong → `DONE`).

# KHUÔN REQUIREMENTS.md
`/team-build` có luật **làm đúng và đủ yêu cầu, không thêm**: BA của team code không tự bổ sung thứ "nên có". Thiếu ở đây là thiếu trong app. Vì vậy file phải tự đủ, và mỗi mục phải viết thành yêu cầu kiểm chứng được.

```
# <Tên app> — Yêu cầu sản phẩm (IDEA-xxx)
Nguồn: scout/ideas/IDEA-xxx-<slug>.md · Track: <sub|ads|vn|b2b> · Ngày: <YYYY-MM-DD>

## 1. Một câu và người dùng mục tiêu
## 2. Thành phần cần làm
   App iOS / Android / Web admin / Backend — ghi rõ cái nào có, cái nào KHÔNG.
## 3. Stack và ràng buộc
   Stack (từ CONFIG), chi phí vận hành tối đa, dịch vụ ngoài được phép dùng.
## 4. Vai và quyền
## 5. Tính năng
   | Mã | Tính năng | Vai | Free/Pro | Giải quyết | Mô tả kiểm chứng được |
   | F-01 | ... | người dùng | Free | P-014 | ... |
   Mỗi dòng trỏ một P-xxx, hoặc ghi `bắt buộc để F-yy chạy`, hoặc `bắt buộc theo luật store`.
## 6. Luồng chính
   Đánh số từng bước từ mở app lần đầu tới khi nhận được giá trị đầu tiên. Ghi mục tiêu: số bước, số giây.
## 7. Onboarding và paywall
   Các màn onboarding; paywall hiện ở đâu, lúc nào; gói và giá theo vùng; trial bao nhiêu ngày;
   cái gì khoá sau paywall; nút khôi phục giao dịch; thư viện thanh toán.
   Track `ads`: vị trí từng loại quảng cáo, giới hạn tần suất, gói bỏ quảng cáo.
## 8. Sự kiện analytics
   | Sự kiện | Khi nào bắn | Thuộc tính |
   Tối thiểu: first_open, onboarding_done, <hành động giá trị chính>, paywall_view, trial_start, purchase, d1_return, d7_return.
## 9. Yêu cầu store và pháp lý
   Xoá tài khoản trong app (nếu có tài khoản), chuỗi xin quyền cho từng quyền, chính sách riêng tư,
   điều khoản, Sign in with Apple (nếu có đăng nhập bên thứ ba), khai báo dữ liệu thu thập.
## 10. Ngôn ngữ và thị trường
## 11. Dữ liệu demo
   Loại dữ liệu cần có để chụp ảnh store và cho reviewer xem.
## 12. Ngoài phạm vi
   Những thứ cố ý KHÔNG làm ở bản này (để team code không tự thêm và người dùng không tưởng là thiếu).
## 13. Thứ tự ưu tiên khi phải cắt
   Danh sách F-xx theo thứ tự cắt trước → cắt sau.
## 14. Giả định chưa kiểm chứng
   Chép từ VALIDATION.md những giả định ảnh hưởng tới sản phẩm.
```

Giới hạn: tổng số tính năng ≤ số FEAT làm được trong `MVP TỐI ĐA` của CONFIG (ước 1 tuần ≈ 4–5 tính năng nhỏ cho team ảo). Vượt → `product` phải chuyển bớt sang mục 12 trước khi nộp.

# SAU KHI BÀN GIAO
```
/team-build scout/handoff/IDEA-xxx/REQUIREMENTS.md
```
Team marketing nhận `scout/handoff/IDEA-xxx/MARKETING_BRIEF.md`. Agent `store-review` của izi-team đọc mục "Store listing" trong brief khi soạn `qa/release/store/listing.md`.
