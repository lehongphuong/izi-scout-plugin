---
name: scout-playbook
description: Sổ tay nghiên cứu dùng chung cho mọi agent của izi-scout — luật bằng chứng, cách lấy dữ liệu từ từng nguồn (bảng xếp hạng store, review, Reddit, Sensor Tower), thang chấm điểm ý tưởng theo track, danh sách loại ngay. Agent đọc file này trước khi làm; định dạng file nằm ở FORMATS.md cùng thư mục.
---

# LUẬT BẰNG CHỨNG — áp dụng cho mọi agent
1. **Mỗi con số, mỗi nhận định về thị trường phải kèm nguồn**: URL đã mở thật, hoặc tên công cụ + truy vấn (vd `Sensor Tower: revenue US iOS 2026-10, app id 123`). Không nguồn → ghi `chưa có nguồn`, không được đoán thành số.
2. **Không dùng trí nhớ làm nguồn.** Kiến thức sẵn có chỉ để biết tìm ở đâu. Số liệu phải lấy trong phiên này.
3. **Trích nguyên văn** lời người dùng (review, Reddit) tối đa 25 từ mỗi trích dẫn, giữ ngôn ngữ gốc, kèm link và ngày. Không gộp nhiều người thành một câu trích.
4. **Phân biệt ba mức**: `đo được` (số từ công cụ), `ước lượng` (suy ra từ số đo được, ghi cách tính), `giả định` (chưa có gì chống lưng). Critic chỉ cho điểm đầy đủ với `đo được`.
5. **Ngày của dữ liệu**: ghi tháng/năm cho mọi số. Dữ liệu cũ hơn 12 tháng → đánh dấu `cũ`.
6. Không tìm được thì báo không tìm được. Một ô trống trung thực tốt hơn một con số bịa.

# NGUỒN VÀ CÁCH LẤY
Ưu tiên theo thứ tự; nguồn trên lỗi thì xuống nguồn dưới và ghi lại trong báo cáo.

**Sensor Tower** (nếu phiên có tool `mcp__*sensor*`, hoặc có biến `SENSOR_TOWER_API_TOKEN`): doanh thu, lượt tải, xếp hạng theo nước/danh mục, quảng cáo đối thủ. Không có → dùng nguồn công khai bên dưới và ghi mọi số doanh thu là `ước lượng`.

**Bảng xếp hạng App Store** (công khai, không cần khoá):
- Top chung: `https://rss.applemarketingtools.com/api/v2/<cc>/apps/top-free/100/apps.json` (`top-paid` tương tự).
- Top theo danh mục: `https://itunes.apple.com/<cc>/rss/topgrossingapplications/limit=100/genre=<genreId>/json` (`topfreeapplications`, `newfreeapplications`).
- Tìm app: `https://itunes.apple.com/search?term=<từ khoá>&entity=software&country=<cc>&limit=25`.
- Chi tiết app: `https://itunes.apple.com/lookup?id=<appId>&country=<cc>` (ngày cập nhật cuối, điểm, số đánh giá, ngôn ngữ hỗ trợ, giá).

**Review App Store**: `https://itunes.apple.com/<cc>/rss/customerreviews/page=<1..10>/id=<appId>/sortby=mostrecent/json`. Lọc `im:rating` 1–3. Mỗi app đọc tối đa 5 trang.

**Google Play**: thư viện npm `google-play-scraper` chạy bằng `node -e` (hàm `list`, `search`, `app`, `reviews`). Không cài được → WebFetch trang `https://play.google.com/store/apps/details?id=<package>&hl=en&gl=<cc>`.

**Reddit và diễn đàn**: WebSearch với mẫu `<việc cần làm> app reddit`, `"is there an app" <ngách>`, `<tên app đối thủ> alternative`, rồi WebFetch thread. Diễn đàn nghề (thợ, kế toán, giáo viên…) thường giá trị hơn subreddit chung.

**Nhu cầu tìm kiếm**: Google Trends (WebFetch/WebSearch), gợi ý tìm kiếm của store qua kết quả `itunes search`, số app trả về và điểm trung bình của top 10 cho một từ khoá.

**App nhỏ đã có doanh thu**: Product Hunt, Indie Hackers, bài "revenue" của founder. Số tự công bố ghi mức `ước lượng`.

**Quảng cáo đối thủ**: Thư viện quảng cáo Meta, TikTok Creative Center (cần trình duyệt). Đối thủ chạy cùng một mẫu quảng cáo trên 30 ngày là tín hiệu mẫu đó có lãi.

Giới hạn tần suất: tối đa 1 yêu cầu/giây tới cùng một máy chủ, không tải quá 500 review mỗi app. Không lưu tên tài khoản người viết review — chỉ lưu nội dung, điểm, ngày, link.

# TRACK — đọc `scout/CONFIG.md`
- `sub`: app subscription, ưu tiên iOS, thị trường Mỹ và Tây Âu. Thước đo chính: doanh thu mỗi lượt cài, tỉ lệ trial thành trả tiền.
- `ads`: app miễn phí có quảng cáo (kèm gói bỏ quảng cáo), ưu tiên Android, thị trường Tier 2/3. Thước đo chính: lượt tải tự nhiên, số phiên mỗi ngày, eCPM theo nước.
- `b2b`: sản phẩm white-label bán cho doanh nghiệp nhỏ. Thước đo chính: số doanh nghiệp cùng nhu cầu, giá họ đang trả cho giải pháp hiện có.

# THANG ĐIỂM 100
| # | Tiêu chí | Tối đa | Đo bằng gì |
|---|---|---|---|
| 1 | Nỗi đau có bằng chứng | 25 | Số nguồn độc lập cùng nói một vấn đề. ≥15 trích dẫn từ ≥3 nguồn = 25; 5–14 = 15; <5 = 5; không có = 0 |
| 2 | Có tiền trong ngách | 20 | `sub`: ≥3 đối thủ có doanh thu đo được, không app nào quá nửa ngách. `ads`: ≥3 đối thủ trên 100 nghìn lượt tải/tháng. `b2b`: ≥3 nhà cung cấp đang bán có bảng giá công khai |
| 3 | Khoảng trống cạnh tranh | 15 | Top 5 có điểm dưới 4,2, hoặc không cập nhật trên 6 tháng, hoặc thiếu ngôn ngữ/tính năng bị đòi nhiều trong review |
| 4 | Kênh phân phối rẻ | 15 | Có từ khoá store mà top 10 yếu; có cộng đồng tiếp cận được; hợp ngân sách trong CONFIG |
| 5 | Dễ build và vận hành | 15 | MVP ≤ số tuần trong CONFIG; chi phí server và API mỗi người dùng gần 0; không cần dữ liệu độc quyền |
| 6 | Rủi ro chính sách thấp | 10 | Không cần giấy phép; không đụng luật store (Apple 4.1 sao chép, 4.3 spam, 5.1 riêng tư; Google quyền nhạy cảm); không đụng thương hiệu bên khác |

Ngưỡng: **≥70** → `KEEP` (sang kiểm chứng) · **55–69** → `PARK` (ghi thiếu bằng chứng gì) · **<55** → `KILL`.

**Phủ quyết** (KILL bất kể điểm): không đối thủ nào thu được tiền và chưa có bằng chứng người dùng muốn trả · MVP vượt gấp đôi số tuần trong CONFIG · rủi ro chính sách chắc chắn bị từ chối · ý tưởng nằm trong danh sách loại.

`scout/LESSONS.md` có mục `## Chỉnh thang điểm` thì áp dụng các chỉnh sửa ở đó đè lên bảng này.

# LOẠI NGAY (trừ khi CONFIG mở lại)
Game · mạng xã hội · chợ hai phía cần hiệu ứng mạng lưới · chatbot AI chung · tài chính, y tế, cờ bạc và mọi thứ cần giấy phép · app cho trẻ dưới 13 tuổi · ý tưởng phụ thuộc API trả phí theo lượt mà giá gói không gánh nổi · sao chép tên, icon, giao diện, nội dung của app khác.

**Học ý tưởng, không sao chép sản phẩm.** Mỗi thẻ phải có mục `Khác biệt` nêu ít nhất một điểm cụ thể kiểm chứng được: phục vụ nhóm người dùng hẹp hơn, sửa một nỗi đau có trích dẫn, ngôn ngữ/thị trường đối thủ bỏ qua, hoặc mô hình giá khác.

# BÁO CÁO VỀ ĐIỀU PHỐI
Mọi agent kết thúc bằng báo cáo ≤20 dòng: `RESULT: OK | PARTIAL | BLOCKED`, file đã ghi, 3–5 phát hiện chính (mỗi cái một dòng), nguồn nào lỗi, `NEXT:` gợi ý bước tiếp. Chi tiết nằm trong file, không nằm trong báo cáo.
