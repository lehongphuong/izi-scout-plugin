# Định dạng file trong `scout/`

```
scout/
  STATE.md            trạng thái vòng hiện tại (điều phối ghi)
  CONFIG.md           track, thị trường, ràng buộc — sống qua nhiều vòng
  SIGNALS.md          tín hiệu thị trường (trend-scout)
  PAINS.md            nỗi đau người dùng (pain-miner)
  IDEAS.md            bảng tổng mọi ý tưởng — điều phối chỉ đọc bảng này
  ideas/IDEA-xxx-<slug>.md      thẻ ý tưởng
  evidence/<vòng>/              ghi chú thô theo nguồn
  handoff/IDEA-xxx/             REQUIREMENTS.md · MARKETING_BRIEF.md · VALIDATION.md
  reviews/IDEA-xxx-D14.md       đánh giá sau phát hành
  LESSONS.md          bài học + chỉnh thang điểm
  ARCHIVE.md          tín hiệu và nỗi đau của các vòng cũ
```

## STATE.md
```
STATUS: RUNNING | DONE | NEED_HUMAN
VÒNG: 2026-W49
PHẠM VI: rộng | ngách "<mô tả>"
BƯỚC: 1 quét | 2 tạo ý tưởng | 3 chấm | 4 kiểm chứng | 5 chờ duyệt | 6 bàn giao | 7 tổng kết
Lý do: <chỉ khi NEED_HUMAN>
Cần làm: <chỉ khi NEED_HUMAN>

## Agent đang chạy
- pain-miner#1: ngách "thợ xây" (giao 14:02)

## Việc kế tiếp
- ...

## Nhật ký
- 14:02 giao trend-scout + 2 pain-miner
```
Điều phối chỉ đọc phần trước `## Nhật ký`.

## CONFIG.md
```
TRACK: sub | ads | vn | b2b       (có thể nhiều, cách nhau dấu phẩy)
THỊ TRƯỜNG: sub=us,gb,de · ads=in,id,br · vn=vn     (mã nước store theo từng track)
NỀN TẢNG: ios | android | cả hai
NGÂN SÁCH UA: <USD/tháng>
MVP TỐI ĐA: <số tuần>
STACK: <stack mặc định của team code>
SENSOR TOWER: web | api | không   (web = chỉ có tài khoản web, đọc qua trình duyệt đã đăng nhập)
NGÁCH ƯU TIÊN: <danh sách, có thể trống>
LOẠI THÊM: <ngoài danh sách loại của playbook>
MỞ LẠI: <mục trong danh sách loại muốn cho phép>
NGUỒN BỊ CHẶN: <tên miền + ngày bị chặn, vd reddit.com 2026-12-03 · voz.vn 2026-12-03; agent bỏ qua, quá 30 ngày thì xoá để thử lại>
```

## SIGNALS.md — một dòng một tín hiệu
```
| ID | Ngày | Loại | Tín hiệu | Số liệu | Nguồn | Ngách gợi ý |
| S-031 | 2026-12 | tăng hạng | <app> vào top 50 Productivity US sau 3 tuần | hạng 212→41 | <url> | ghi chú giọng nói cho thợ |
```
Loại: `tăng hạng` · `app mới có doanh thu` · `đối thủ bỏ bê` · `thiếu bản địa hoá` · `quảng cáo chạy lâu` · `nền tảng mới` (API, tính năng OS) · `gọi vốn` · `khác`.

`SIGNALS.md` và `PAINS.md` chỉ giữ vòng hiện tại: đầu mỗi vòng điều phối chạy `scripts/archive-round.sh`, dời phần cũ sang `scout/archive/<ngày-giờ>-SIGNALS.md` / `-PAINS.md` và để lại dòng `ID lớn nhất đã dùng: P-xxx`. Thẻ vòng cũ trỏ tới ID không còn trong file → tra bằng `grep -n -A25 'P-xxx' scout/archive/*-PAINS.md`, không đọc cả file lưu trữ.

## PAINS.md — một khối một nỗi đau
```
### P-014 · Ảnh hiện trường không chứng minh được thời gian và địa điểm
- Ai: thợ xây, giám sát công trình, nhân viên giao hàng
- Việc cần làm: gửi ảnh có giờ + toạ độ cho chủ thầu/khách để nghiệm thu
- Đang dùng gì: <app A>, <app B>, chụp màn hình bản đồ
- Vì sao chưa ổn: <tóm tắt>
- Bằng chứng (11 trích dẫn, 3 nguồn):
  - "<nguyên văn ≤25 từ>" — App Store US, <app A>, 2★, 2026-10 — <url>
  - ...
- Tần suất: 11/180 review 1–3★ đã đọc của 4 app
- Mức: đo được
```

## IDEAS.md — bảng tổng
```
| ID | Tên | Track | Ngách | Điểm | Verdict | Trạng thái | Vòng |
| IDEA-007 | SiteStamp | sub | camera hiện trường | 78 | KEEP | validated | 2026-W49 |
```
Trạng thái: `draft` → `scored` → `validated` → `approved` → `handed-off` → `building` → `live` → `scaled | iterating | killed`. Bị loại: `parked`, `killed`.

## ideas/IDEA-xxx-<slug>.md
```
# IDEA-007 · SiteStamp
Track: sub · Nền tảng: ios trước · Thị trường: us, gb · Vòng: 2026-W49 · Trạng thái: scored
Dự án: <đường dẫn thư mục app, ghi khi bàn giao — /scout-review tìm mkt/ và qa/ ở đó>

## Một câu
<Ai> dùng để <làm gì> mà không phải <nỗi đau>.

## Người dùng và việc cần làm
## Nỗi đau giải quyết        (trỏ P-xxx)
## Tín hiệu thị trường        (trỏ S-xxx)
## Đối thủ
| App | Nền tảng | Tải/tháng | Doanh thu/tháng | Điểm | Cập nhật cuối | Giá | Điểm yếu (có trích dẫn) | Nguồn |
## Khác biệt
## Mô hình thu tiền           (gói, giá theo vùng, paywall ở đâu, trial)
## Ước lượng                  (ghi rõ cách tính và mức: đo được / ước lượng / giả định)
## Kênh phân phối             (từ khoá store, cộng đồng, nội dung)
## Phạm vi MVP                (5–8 gạch đầu dòng, số tuần)
## Rủi ro
## Giả định chưa kiểm chứng

## Chấm điểm (critic ghi)
| Tiêu chí | Điểm | Lý do + nguồn |
Tổng: 78 · Verdict: KEEP
Lý do mạnh nhất để KHÔNG làm: ...

## Nhật ký
- 2026-12-02 idea-maker: tạo thẻ
```

## handoff/IDEA-xxx/VALIDATION.md
```
# Kiểm chứng IDEA-007
Kết luận: ĐỦ ĐỂ BUILD | CẦN TEST NỘI DUNG | CẦN TEST TRẢ PHÍ | KHÔNG ĐỦ
## Đã kiểm (miễn phí)
| Giả định | Cách kiểm | Kết quả | Nguồn |
## Chưa kiểm được
## Test nội dung t0           (izi-marketing chạy bằng /mkt t0: 3 góc thông điệp gắn P-xxx, kênh, 3–5 bài, ngưỡng đạt theo cột của mkt/T0_RESULT.md)
## Kết quả test nội dung      (chép dòng của IDEA này từ mkt/T0_RESULT.md khi có)
## Test trả phí đề xuất       (trang giới thiệu thử, quảng cáo, ngân sách trần, ngưỡng đạt — người dùng tự chạy)
```

## handoff/IDEA-xxx/REQUIREMENTS.md
Định dạng trong skill `scout-spec`. File này đưa thẳng vào `/team-build`.

## handoff/IDEA-xxx/MARKETING_BRIEF.md
Định dạng trong agent `gtm`.

## reviews/IDEA-xxx-D<n>.md
```
# IDEA-007 sau 14 ngày
Quyết định: MỞ RỘNG | SỬA <điểm cụ thể> | DỪNG
| Chỉ số | Mốc trong brief | Thực tế | Nguồn |
## Dự đoán nào của scout sai
## Bài học → LESSONS.md
```

## LESSONS.md
```
## Bài học
- 2027-01 IDEA-007: ước lượng CPI thấp hơn thực tế 3 lần vì lấy số của danh mục khác.
## Chỉnh thang điểm
- Tiêu chí 4: không cho quá 8 điểm nếu chưa có CPI đo được của đúng danh mục.
```
