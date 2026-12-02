# izi-scout

**Một team ảo săn ý tưởng app chạy trong Claude Code: quét thị trường, nghe người dùng than gì, tạo ý tưởng, phản biện, kiểm chứng, rồi bàn giao cho team code và team marketing.**

*A virtual product-discovery team for Claude Code: trend-scout → pain-miner → idea-maker → market-analyst + critic → validator → product + gtm.*

Plugin anh em của [izi-team](https://github.com/lehongphuong/izi-team-plugin). izi-team trả lời câu "làm app này cho sạch bug"; izi-scout trả lời câu đứng trước nó: "nên làm app gì".

## Vấn đề nó giải quyết

Build app giờ rất nhanh, nên phần đắt nhất là build sai thứ. Tự tìm ý tưởng bằng cách hỏi AI "gợi ý app hay" thì nhận về danh sách nghe hợp lý nhưng không có bằng chứng: không biết ai đang cần, đối thủ thu được bao nhiêu, mình chen vào bằng cách nào.

`izi-scout` biến một phiên Claude Code thành một team có quy trình:

- mọi con số phải kèm nguồn, không có nguồn thì không có điểm;
- một agent `critic` chỉ có việc tìm lý do **không** làm;
- ý tưởng phải qua kiểm chứng trước khi tới tay team code;
- đầu ra là hai file dùng được ngay, không phải một bài phân tích.

## Team gồm ai

```
/scout ─ ĐIỀU PHỐI — chỉ giao việc, đọc báo cáo ≤20 dòng, giữ vòng chạy
          │
          ├─ trend-scout     quét bảng xếp hạng store, app mới tăng nhanh, đối thủ bỏ bê, khoảng trống bản địa hoá
          ├─ pain-miner      đọc review 1–3 sao, Reddit, diễn đàn nghề → nỗi đau có trích dẫn và tần suất
          ├─ idea-maker      ghép tín hiệu × nỗi đau → thẻ ý tưởng (ai dùng, khác gì, thu tiền thế nào, MVP)
          ├─ market-analyst  doanh thu và lượt tải đối thủ, từ khoá store, ước lượng kinh tế
          ├─ critic          chấm 100 điểm, tìm lý do không làm → KEEP / PARK / KILL; soát chéo bàn giao
          ├─ validator       kiểm từng giả định bằng dữ liệu miễn phí, soạn kế hoạch test trả phí
          ├─ product         viết REQUIREMENTS.md cho team code
          └─ gtm             viết MARKETING_BRIEF.md cho team marketing
```

## Vòng chạy

```
Bước 0  hỏi 1 lần: track (chọn nhiều được), ngân sách quảng cáo, MVP tối đa, nguồn số liệu → scout/CONFIG.md
Bước 1  trend-scout quét tín hiệu ∥ pain-miner đào từng ngách (tối đa 4 song song)
Bước 2  idea-maker tạo 8–12 thẻ ý tưởng, mỗi thẻ trỏ về nỗi đau có bằng chứng
Bước 3  market-analyst điền số (tối đa 3 song song) → critic chấm tất cả trong một lượt
Bước 4  validator kiểm chứng 3 thẻ điểm cao nhất
Bước 5  DỪNG — bạn chọn ý tưởng đi tiếp (cổng dừng duy nhất)
Bước 6  product ∥ gtm viết bộ bàn giao → critic soát chéo
Bước 7  tổng kết, in lệnh kế tiếp
        ... app lên store ...
        /scout-review sau 14 và 30 ngày → mở rộng / sửa / dừng → bài học chỉnh thang điểm
```

## Cài đặt

Yêu cầu: [Claude Code](https://code.claude.com), `python3`, `bash`. Node ≥ 18 nếu muốn đọc review Google Play bằng thư viện `google-play-scraper`.

```
/plugin marketplace add lehongphuong/izi-scout-plugin
/plugin install izi-scout@izisoft-scout
```

Mở Claude Code ở một thư mục dành cho nghiên cứu (repo riêng, hoặc thư mục cha chứa các dự án app). Team ghi mọi thứ vào `scout/` ở đó.

## Dùng

```
/scout                           quét rộng theo cấu hình
/scout app cho thợ xây           đào sâu một ngách
/scout ads quick                 chỉ track quảng cáo, vòng nhanh, bỏ kiểm chứng
/scout vn                        chỉ track Việt Nam
/scout reconfig                  hỏi lại cấu hình
/scout auto                      không dừng hỏi, tự lấy ý tưởng điểm cao nhất đi tới bàn giao
/scout-spec IDEA-007             viết bộ bàn giao cho một ý tưởng đã có thẻ
/scout-spec "app nhắc tưới cây cho người trồng lan"     ý tưởng của bạn → thẻ, chấm, đặc tả, brief
/scout-review IDEA-007 d14       đánh giá sau phát hành
```

Phiên bị ngắt: gõ lại `/scout` là chạy tiếp từ bước dở.

### Track

Lần chạy đầu `/scout` hỏi bạn chọn track, chọn nhiều được. Mỗi vòng chạy mọi track đã chọn; mỗi ý tưởng thuộc một track và được chấm theo track đó.

| Track | Mô hình | Mặc định | Thước đo chính |
|---|---|---|---|
| `sub` | Subscription | iOS, Mỹ và Tây Âu | Doanh thu mỗi lượt cài, trial thành trả tiền |
| `ads` | Quảng cáo + gói bỏ quảng cáo | Android, Tier 2/3 | Lượt tải tự nhiên, số phiên mỗi ngày |
| `vn` | Theo bằng chứng của từng ý tưởng | iOS và Android, Việt Nam | Lượt tải tự nhiên ở VN, đối thủ nội địa có doanh thu |

Track `b2b` (white-label cho doanh nghiệp nhỏ) vẫn có trong sổ tay nhưng không hỏi ở lần đầu; muốn dùng thì thêm vào dòng `TRACK` của `scout/CONFIG.md`.

## Thang điểm

| Tiêu chí | Tối đa |
|---|---|
| Nỗi đau có bằng chứng | 25 |
| Có tiền trong ngách | 20 |
| Khoảng trống cạnh tranh | 15 |
| Kênh phân phối rẻ | 15 |
| Dễ build và vận hành | 15 |
| Rủi ro chính sách thấp | 10 |

Từ 70 → `KEEP`, 55–69 → `PARK`, dưới 55 → `KILL`. Có bốn điều kiện phủ quyết bất kể điểm. Chi tiết và cách đo từng tiêu chí: [`skills/scout-playbook/SKILL.md`](plugins/izi-scout/skills/scout-playbook/SKILL.md).

Thang điểm và các ngưỡng là điểm xuất phát, chưa được hiệu chỉnh bằng dữ liệu thật. `/scout-review` ghi bài học vào `scout/LESSONS.md`; mục `## Chỉnh thang điểm` ở đó đè lên thang gốc, nên thang sẽ sát dần với kết quả của chính bạn.

## Thư mục `scout/`

```
scout/
  STATE.md       trạng thái vòng hiện tại
  CONFIG.md      track, thị trường, ràng buộc
  SIGNALS.md     tín hiệu thị trường
  PAINS.md       nỗi đau người dùng, có trích dẫn
  IDEAS.md       bảng tổng mọi ý tưởng qua các vòng
  ideas/         thẻ ý tưởng IDEA-xxx
  evidence/      ghi chú thô theo nguồn
  handoff/IDEA-xxx/
    REQUIREMENTS.md       → /team-build
    MARKETING_BRIEF.md    → team marketing
    VALIDATION.md         giả định nào đứng, cái nào chưa kiểm
    REVIEW.md             kết quả critic soát chéo
  reviews/       đánh giá sau phát hành
  LESSONS.md     bài học + chỉnh thang điểm
```

Nên commit `scout/` để giữ lịch sử ý tưởng. Thêm vào `.gitignore` của dự án:

```
scout/.pm-sessions
scout/.agents/
scout/.scout-continues
scout/.guard-off
```

## Nối với izi-team

```
/team-build scout/handoff/IDEA-007/REQUIREMENTS.md
```

`/team-build` làm đúng và đủ yêu cầu, không thêm. Vì vậy `REQUIREMENTS.md` của izi-scout viết sẵn cả những thứ dễ bị quên: paywall, khôi phục giao dịch, xoá tài khoản, sự kiện analytics, mục Ngoài phạm vi, thứ tự cắt khi thiếu thời gian. Agent `store-review` của izi-team lấy mục Store listing trong `MARKETING_BRIEF.md` làm bản gốc khi soạn listing (izi-team ≥ 0.6.5).

## Nối với izi-marketing

[izi-marketing](https://github.com/lehongphuong/izi-marketing-plugin) (≥ 0.1.1) là team marketing ảo nhận brief:

```
mkdir -p <dự án>/handoff && cp scout/handoff/IDEA-007/*.md <dự án>/handoff/
cd <dự án> && /mkt-setup      # tự thấy handoff/MARKETING_BRIEF.md
/mkt pre                      # chạy song song với /team-build
```

| Chiều | File | Dùng để |
|---|---|---|
| scout → marketing | `MARKETING_BRIEF.md` | strategist và aso bắt đầu từ brief; KPI, mốc D14/D30 và mốc dừng giữ nguyên |
| scout → marketing | `VALIDATION.md` mục "Test nội dung t0" | `/mkt t0` thử 2–3 ý tưởng bằng nội dung trước khi build |
| marketing → scout | `mkt/T0_RESULT.md` | `validator` cập nhật giả định ĐỨNG / GÃY bằng số thật |
| marketing → scout | `mkt/METRICS.md` mục `Phễu sản phẩm` | `/scout-review` lấy số ngày 14 và 30, chỉ hỏi bạn phần còn thiếu |

## Nguồn dữ liệu

| Nguồn | Dùng cho | Cần gì |
|---|---|---|
| RSS và API tìm kiếm của App Store | Bảng xếp hạng, chi tiết app, review | Không cần khoá |
| `google-play-scraper` (npm) | Bảng xếp hạng và review Google Play | Node |
| WebSearch / WebFetch | Reddit, diễn đàn, Product Hunt, Indie Hackers, Google Trends | Có sẵn |
| Sensor Tower bản web | Doanh thu, lượt tải của 3–5 đối thủ chính mỗi ý tưởng | Trình duyệt đã đăng nhập (Claude in Chrome) |
| AppMagic, Appfigures, AppBrain, AppFollow, AppTweak, Similarweb | Số ước lượng để đối chiếu | Bản miễn phí, tới đâu dùng tới đó |
| Dữ liệu store công khai | Khung lượt cài, tốc độ tăng đánh giá, thời gian trụ hạng | Không cần khoá |
| Số founder tự công bố, báo cáo benchmark | Doanh thu app nhỏ, tỉ lệ chuyển đổi của ngành | WebSearch |
| Thư viện quảng cáo Meta / TikTok | Đối thủ đang chạy mẫu nào | Trình duyệt |
| Nhóm Facebook, Tinhte, Voz, TikTok, YouTube | Nỗi đau của người dùng Việt (track `vn`) | WebSearch, trình duyệt |

Không nguồn nào được dùng một mình cho số doanh thu. Hai nguồn độc lập khớp nhau trong 2 lần thì ghi `đo được`; một nguồn thì ghi `ước lượng` và critic cho tối đa nửa điểm; lệch quá 2 lần thì ghi cả hai và tính theo số thấp. Sensor Tower bản web có giới hạn lượt xem nên team chỉ dùng cho vài đối thủ quan trọng nhất. Có API hoặc MCP của Sensor Tower thì ghi `SENSOR TOWER: api` trong `scout/CONFIG.md`.

## Hook

- `keep-going.sh` (Stop): không cho phiên điều phối dừng khi `scout/STATE.md` còn `STATUS: RUNNING` và không còn agent nền nào chạy. Dừng được khi `DONE` hoặc `NEED_HUMAN`.
- `scout-guard.sh`: chặn điều phối tự nghiên cứu (WebSearch, WebFetch, `curl`), chờ bằng vòng lặp, hoặc ghi file ngoài `scout/`. Sub agent và các phiên khác không bị ảnh hưởng. Tắt: `touch scout/.guard-off` hoặc `IZI_SCOUT_GUARD=0`.

- `unattended.sh`: chặn AskUserQuestion khi `IZI_UNATTENDED=1` hoặc `IZI_COMPANY=1` (xem "Chạy không người").

Chạy kiểm thử hook: `bash plugins/izi-scout/scripts/tests/hooks.test.sh`.

### Chạy không người

Đặt `IZI_UNATTENDED=1` (cron, `claude -p`) hoặc để [izi-company](https://github.com/lehongphuong/izi-company-plugin) mở phiên (`IZI_COMPANY=1`): hook `unattended.sh` chặn mọi hộp hỏi, và điều phối lấy câu trả lời từ tham số lệnh, rồi mục `## Trả lời sẵn` trong `CLAUDE.md` của dự án, rồi phương án được khuyên (ghi giả định vào `scout/STATE.md`). Việc chỉ người thật làm được thì ghi `STATUS: NEED_HUMAN` kèm `Lý do` và `Cần làm` rồi dừng. Ví dụ: `IZI_UNATTENDED=1 claude -p "/scout vn"`.

## Giới hạn hiện tại (0.2.4)

- Chưa chạy trọn một vòng `/scout` trên dữ liệu thật. Hook đã có kiểm thử tự động; skill và agent thì chưa.
- Các địa chỉ RSS/API của App Store trong playbook chưa được gọi thử từ môi trường viết plugin này. Địa chỉ nào đổi thì agent chuyển sang nguồn dự phòng và ghi lại trong `evidence/`.
- Chưa kiểm tra bản miễn phí của từng công cụ ước lượng (AppMagic, Appfigures…) cho xem được những gì; agent gặp chỗ bị chặn thì ghi lại và sang nguồn kế.
- Validator không chạy quảng cáo. Test trả phí nó chỉ soạn kế hoạch; bạn tự chạy. Test nội dung miễn phí thì giao được cho izi-marketing (`/mkt t0`).
- Chưa có văn phòng `office` như izi-team.
- Các file nối với izi-team và izi-marketing mới được kiểm bằng cách đọc chéo định dạng, chưa chạy trọn một app qua cả ba plugin.

## Giấy phép

MIT © IZI Software
