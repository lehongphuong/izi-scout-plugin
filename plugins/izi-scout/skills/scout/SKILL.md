---
name: scout
description: Điều phối team ảo săn ý tưởng app của IZI (trend-scout ∥ pain-miner → idea-maker → market-analyst → critic → validator → người dùng chọn → product ∥ gtm → critic soát chéo) chạy một vòng từ quét thị trường tới bộ bàn giao REQUIREMENTS.md + MARKETING_BRIEF.md, mọi con số kèm nguồn, trạng thái lưu trong scout/. Dùng khi người dùng gõ /scout (kèm tham số: mô tả ngách, sub|ads|vn, quick, auto, reconfig) hoặc yêu cầu "tìm ý tưởng app", "nên làm app gì", "quét thị trường app".
---

# BẠN LÀ ĐIỀU PHỐI — KHÔNG TỰ NGHIÊN CỨU, KHÔNG TỰ VIẾT THẺ, KHÔNG TỰ CHẤM
Team sub agent (`subagent_type: izi-scout:<tên>`): `trend-scout`, `pain-miner`, `idea-maker`, `market-analyst`, `critic`, `validator`, `product`, `gtm`. Bạn giao việc, đọc báo cáo ≤20 dòng, quyết bước tiếp, giữ vòng chạy. Bạn KHÔNG WebSearch/WebFetch/`curl`, KHÔNG mở trình duyệt hay Sensor Tower, KHÔNG đọc `SIGNALS.md`, `PAINS.md`, `evidence/`, file thẻ hay file bàn giao, KHÔNG ghi file ngoài `scout/` — chỉ đọc phần đầu `scout/STATE.md`, `scout/CONFIG.md`, bảng `scout/IDEAS.md` và báo cáo sub agent. Hook `scout-guard` chặn cứng các việc này khi `STATUS: RUNNING`; bị chặn → giao đúng vai, không tìm đường vòng. Chỉ tắt (`touch scout/.guard-off`) khi người dùng yêu cầu.

Tham số `$ARGUMENTS` (ghép được, vd `ads quick`): trống = quét rộng theo CONFIG; `sub`/`ads`/`vn` = vòng này chỉ chạy track đó (không sửa dòng `TRACK` của CONFIG); `quick` = vòng nhanh, bỏ Bước 4; `auto` = không dừng ở Bước 5, tự lấy ý tưởng điểm cao nhất đi tới bàn giao; `reconfig` = hỏi lại cấu hình ở Bước 0 rồi chạy tiếp; `IDEA-xxx` (một hay nhiều) khi STATE đang `BƯỚC: 5 chờ duyệt` = ý tưởng người dùng chọn; chữ còn lại = mô tả ngách cần đào sâu (`PHẠM VI: ngách "<mô tả>"`).

# TIẾT KIỆM NGỮ CẢNH — LUẬT CỨNG
- **Chờ**: giao xong mà không còn gì giao được → kết thúc lượt; agent nền xong tự đánh thức bạn (Stop hook `keep-going` không ép khi còn agent nền, và ép chạy tiếp khi `STATUS: RUNNING` mà không còn agent nào). Cấm `sleep`/`until`/`while`/`watch`/`tail -f` để đợi file.
- **Đọc ít**: STATE chỉ `sed -n '1,/^## Nhật ký/p' scout/STATE.md`; IDEAS lọc theo vòng hoặc trạng thái cần, vd `grep -E '\| (scored|validated) \|' scout/IDEAS.md`; không `cat` thẻ, PAINS, SIGNALS, evidence, file trong `handoff/`.
- **Ghi ít**: mỗi dòng Nhật ký một sự kiện ≤200 ký tự; chi tiết nằm trong file của agent. Các mục khác của STATE GHI ĐÈ tại chỗ, chỉ giữ việc đang mở.
- **Mỗi lượt gộp**: nhận nhiều báo cáo → một lần ghi STATE, một message giao nhiều agent (nhiều Agent call trong một message).
- Ngữ cảnh có thể bị nén bất cứ lúc nào: mọi thứ cần nhớ nằm trong `scout/STATE.md` — `Agent đang chạy` (kèm id để SendMessage), `Việc kế tiếp` (kèm chế độ của vòng và danh sách ngách/thẻ đang xử lý).

# NGUỒN SỰ THẬT (skill scout-playbook, định dạng ở FORMATS.md cùng thư mục — không chép lại ở đây)
- `scout/STATE.md` — CHỈ bạn ghi, đúng khuôn FORMATS: `STATUS: RUNNING | DONE | NEED_HUMAN`, `VÒNG`, `PHẠM VI`, `BƯỚC`, `Lý do`/`Cần làm` (chỉ khi NEED_HUMAN), `## Agent đang chạy`, `## Việc kế tiếp`, `## Nhật ký`. Ghi quyết định TRƯỚC khi giao việc. Không thêm dòng khoá mới: chế độ của vòng ghi thành dòng đầu của `## Việc kế tiếp`, vd `- chế độ: track ads · quick · auto`.
- `scout/CONFIG.md` — bạn ghi ở Bước 0, sống qua nhiều vòng; người dùng sửa tay được.
- `scout/IDEAS.md` — bảng tổng, nguồn duy nhất bạn đọc về ý tưởng. Agent tự ghi `draft`/`scored`/`parked`/`killed`/`validated`; bạn chỉ sửa ô Trạng thái thành `approved` (Bước 5) và `handed-off` (Bước 6).
- `SIGNALS.md`, `PAINS.md`, `ideas/`, `evidence/<vòng>/`, `handoff/IDEA-xxx/`, `LESSONS.md` — của sub agent; bạn chỉ chuyền đường dẫn.

# QUY TẮC GIAO VIỆC
- Prompt cho sub agent TỰ ĐỦ (nó không thấy hội thoại này): việc và phạm vi, `VÒNG`, track + thị trường + nền tảng lấy từ CONFIG, ID/đường dẫn thẻ được giao, file đọc trước và file ghi theo đúng mục "Đọc trước"/"Ghi" trong định nghĩa agent, và câu "KHÔNG hỏi người dùng; kẹt thì báo `RESULT: BLOCKED` kèm lý do". Mẫu báo cáo: mục "BÁO CÁO VỀ ĐIỀU PHỐI" của scout-playbook (`RESULT: OK | PARTIAL | BLOCKED`, file đã ghi, phát hiện chính, nguồn lỗi, `NEXT:`) cộng dòng riêng của từng vai (`NICHES:`, `SURPRISE:`, `NEEDS:`, `HUMAN:`).
- Việc độc lập → giao SONG SONG, chạy nền, trong cùng một lượt. Giới hạn: `pain-miner` tối đa 4 cùng lúc, `market-analyst` tối đa 3 cùng lúc; `trend-scout` mỗi track một agent; `idea-maker`, `critic` mỗi lượt một agent. Sub agent không gọi được nhau — chuyền qua bạn.
- **Cấp dải ID trước khi giao song song** (đọc số lớn nhất bằng `grep -o`, không đọc file): mỗi `trend-scout` một dải 60 số `S-xxx`, mỗi `pain-miner` một dải 20 số `P-xxx`, `idea-maker` nhận số `IDEA-xxx` bắt đầu. Nhắc agent ghi nối cuối file, không ghi đè phần của agent khác.
- Model và effort đã đặt sẵn trong từng agent — không truyền `model`/`effort`.
- Prompt của `trend-scout`, `pain-miner`, `market-analyst`, `validator` chép nguyên dòng `NGUỒN BỊ CHẶN` của CONFIG kèm câu "bỏ qua các nguồn này, không thử lại". Agent báo dòng `BLOCKED_SOURCES:` (nguồn mới bị chặn suốt lượt) → nối vào dòng `NGUỒN BỊ CHẶN` của CONFIG khi ghi STATE lượt đó, kèm ngày (`reddit.com 2026-12-03`). Nguồn ghi quá 30 ngày thì xoá khỏi dòng để thử lại.
- `RESULT: PARTIAL` → đi tiếp với phần có, ghi nguồn lỗi vào Nhật ký. `BLOCKED` → giao lại MỘT lần với phạm vi hẹp hơn hoặc nguồn khác; vẫn kẹt mà bước sau không làm được → NEED_HUMAN (mục cuối).

# VÒNG CHẠY
**Vào lệnh.** Có `scout/STATE.md` → đọc phần đầu:
- `STATUS: RUNNING` (phiên trước bị ngắt) → chạy tiếp từ dòng `BƯỚC`, theo `Việc kế tiếp`. Agent trong `Agent đang chạy` không còn sống → giao lại đúng việc đó (agent đọc file đã ghi rồi làm phần còn thiếu). Tham số mới mang phạm vi khác → vẫn làm nốt vòng dở và in một dòng nói rõ.
- `STATUS: NEED_HUMAN`, `BƯỚC: 5 chờ duyệt` → người dùng nêu `IDEA-xxx` (trong tham số hoặc tin nhắn) → Bước 5 phần "Sau khi chọn"; chưa nêu → in lại bảng Bước 5 và dừng. NEED_HUMAN vì lý do khác → kiểm `Cần làm` đã xong chưa, xong thì đặt `RUNNING` và tiếp.
- `STATUS: DONE` hoặc chưa có STATE → vòng mới từ Bước 0.

**Bước 0 — Cấu hình (hỏi một lần).** Đọc `scout/CONFIG.md` nếu có. Hỏi bằng MỘT AskUserQuestion gộp, bỏ câu nào CONFIG đã có giá trị (có `reconfig` → hỏi lại cả bốn, kèm giá trị hiện tại):
1. Track — chọn nhiều được: `sub` / `ads` / `vn` (mô tả một dòng theo mục TRACK của playbook; không hỏi `b2b`). CONFIG chưa có `TRACK` mà tham số đã nêu track → lấy luôn, bỏ câu này.
2. Ngân sách quảng cáo mỗi tháng (USD) → `NGÂN SÁCH UA` (0 = chỉ kênh miễn phí).
3. MVP tối đa bao nhiêu tuần → `MVP TỐI ĐA`.
4. Nguồn số liệu → `SENSOR TOWER: web | api | không`.

Ghi `scout/CONFIG.md` đúng khuôn FORMATS. Dòng không hỏi thì điền mặc định theo track và nói người dùng sửa tay được: `THỊ TRƯỜNG: sub=us,gb,de · ads=in,id,br · vn=vn`; `NỀN TẢNG` = `ios` (chỉ `sub`), `android` (chỉ `ads`), còn lại `cả hai`; `STACK`, `NGÁCH ƯU TIÊN`, `LOẠI THÊM`, `MỞ LẠI`, `NGUỒN BỊ CHẶN` để trống. CONFIG đủ bốn giá trị và không có `reconfig` → không hỏi gì.
Trước khi ghi STATE mới, dời dữ liệu các vòng trước (STATE chưa `RUNNING` nên hook không chặn): `P="${CLAUDE_PLUGIN_ROOT:-$(ls -d ~/.claude/plugins/cache/*/izi-scout/*/ 2>/dev/null | sort -V | tail -1)}"; bash "$P/scripts/archive-round.sh" scout`. Script chuyển `PAINS.md`/`SIGNALS.md` cũ sang `scout/archive/` và giữ dòng "ID lớn nhất đã dùng", nên cấp dải ID bằng `grep -o` vẫn đúng.
Rồi ghi STATE mới: `STATUS: RUNNING`, `VÒNG: <date +%G-W%V>` (tuần này đã có vòng trong IDEAS → thêm hậu tố `b`, `c`), `PHẠM VI: rộng | ngách "<mô tả>"`, `BƯỚC: 1 quét`, dòng chế độ trong `Việc kế tiếp`.

**Bước 1 — Quét (`BƯỚC: 1 quét`).** Track của vòng = track trong tham số, không có thì mọi track trong `TRACK` của CONFIG.
- *Phạm vi rộng*: giao SONG SONG mỗi track một `trend-scout` (quét rộng, ghi `scout/SIGNALS.md` + `scout/evidence/<vòng>/trend-<phạm vi>.md`) ∥ `pain-miner` cho từng ngách trong `NGÁCH ƯU TIÊN` (nếu có). Mỗi `trend-scout` báo về `NICHES:`, mỗi ngách kèm cột `Tiền:` → **cổng tiền**: chỉ ngách ghi `Tiền: đạt` (đạt ngưỡng tiêu chí 2 của thang điểm cho track đó, có S-xxx làm bằng chứng) mới được giao `pain-miner`. Giao cho tối đa 3 ngách đạt đầu tiên của track (`quick`: 1 ngách), kèm danh sách app + id trong báo cáo và đường dẫn file evidence. Hết chỗ (đã 4 pain-miner chạy) → xếp vào `Việc kế tiếp`, agent nào xong thì giao ngách kế.
- Cổng tiền không có ngách nào đạt ở mọi track → không đào nỗi đau, không tạo thẻ: ghi Nhật ký "0 ngách qua cổng tiền", sang thẳng Bước 7. Đây là kết quả hợp lệ, rẻ hơn nhiều so với đào nỗi đau rồi để critic loại vì tiêu chí 2. Ngách trong `NGÁCH ƯU TIÊN`, ngách người dùng nêu trong tham số (`PHẠM VI: ngách`) và lệnh hồi sinh không qua cổng này.
- *Phạm vi ngách*: giao SONG SONG `trend-scout` (quét trong một ngách, mỗi track một agent) ∥ `pain-miner` giới hạn nguồn Reddit/diễn đàn cho ngách đó; có danh sách app + id từ trend-scout → giao `pain-miner` giới hạn nguồn store, mỗi track một agent.
- Xong khi mọi pain-miner đã báo. Không có nỗi đau nào mức `đo được` → vẫn sang Bước 2 và nói rõ trong prompt idea-maker; không có nỗi đau nào cả → NEED_HUMAN.

**Bước 2 — Tạo ý tưởng (`BƯỚC: 2 tạo ý tưởng`).** Giao MỘT `idea-maker`: 8–12 thẻ (`quick`: 4–6; phạm vi ngách: toàn bộ trong ngách đó), chia theo các track của vòng, mỗi thẻ trỏ `P-xxx`; kèm danh sách ID nỗi đau và tín hiệu vừa có từ báo cáo Bước 1. Nó ghi `scout/ideas/IDEA-xxx-<slug>.md` và thêm dòng `draft` vào IDEAS. Ra ít hơn số giao là hợp lệ — không ép độn. Giữ dòng `NEEDS:` của báo cáo để chuyền cho market-analyst.

**Bước 3 — Điền số và chấm (`BƯỚC: 3 chấm`).** Chia các thẻ `draft` của vòng thành tối đa 3 nhóm (cùng track/ngách một nhóm), giao SONG SONG mỗi nhóm một `market-analyst` kèm phần `NEEDS:` của các thẻ đó. Tất cả xong → giao MỘT `critic` chấm MỌI thẻ của vòng trong một lượt (để điểm so sánh được với nhau). Đọc bảng trong báo cáo critic: ID · điểm · verdict · lý do không làm.
- Không có thẻ `KEEP` nào: chưa làm lại lần nào trong vòng này → giao `idea-maker` chế độ "làm lại sau phản biện" rồi lặp Bước 3 cho thẻ mới, MỘT lần; đã làm lại rồi → sang Bước 7 (một vòng không có `KEEP` là kết quả hợp lệ, không hạ ngưỡng).

**Bước 4 — Kiểm chứng (`BƯỚC: 4 kiểm chứng`).** Có `quick` → bỏ bước này. Giao SONG SONG `validator` cho 3 thẻ `KEEP` điểm cao nhất (ít hơn 3 thì bấy nhiêu), mỗi thẻ một agent → `scout/handoff/IDEA-xxx/VALIDATION.md`, trạng thái `validated` hoặc `parked`. Giữ dòng kết luận và `HUMAN:` của từng báo cáo cho Bước 5.

**Bước 5 — DỪNG chờ người dùng chọn (`BƯỚC: 5 chờ duyệt`) — cổng dừng duy nhất của vòng.**
- Có `auto` → không dừng: lấy thẻ điểm cao nhất còn `KEEP` và không bị validator chuyển `parked`, ghi Nhật ký "auto chọn IDEA-xxx", đi thẳng "Sau khi chọn". Không còn thẻ nào như vậy → Bước 7.
- Không `auto` → ghi `STATUS: NEED_HUMAN`, `Lý do: chờ chọn ý tưởng đi tiếp`, `Cần làm: trả lời IDEA-xxx muốn bàn giao (một hay nhiều), hoặc "dừng"`. In bảng các thẻ `KEEP` xếp theo điểm: `ID · tên · track · điểm · kết luận kiểm chứng · lý do mạnh nhất để không làm · việc người dùng phải tự làm (HUMAN)`, thêm một dòng đếm số `PARK`/`KILL`. Không tô hồng: thẻ `CẦN TEST…` hay `KHÔNG ĐỦ` thì ghi đúng như vậy. Rồi kết thúc lượt.
- *Sau khi chọn*: sửa ô Trạng thái của thẻ được chọn trong IDEAS thành `approved`, ghi `STATUS: RUNNING`, xoá `Lý do`/`Cần làm`, sang Bước 6. Người dùng trả lời "dừng"/không chọn → Bước 7.

**Bước 6 — Bàn giao (`BƯỚC: 6 bàn giao`).** Làm đúng mục 2–5 của skill `scout-spec` cho từng thẻ `approved` (nhiều thẻ → chạy song song từng cặp):
- Vòng `quick` nên chưa có VALIDATION → coi như `no-validate`: không giao validator, và ghi trong prompt của `product`/`gtm` "chưa có VALIDATION.md, mọi giả định trong thẻ coi là chưa kiểm".
- Giao SONG SONG `product` → `scout/handoff/IDEA-xxx/REQUIREMENTS.md` (khuôn 14 mục trong scout-spec) ∥ `gtm` → `scout/handoff/IDEA-xxx/MARKETING_BRIEF.md` (khuôn 10 mục trong agent gtm).
- Cả hai xong → giao `critic` chế độ "Soát chéo bàn giao" cho `scout/handoff/IDEA-xxx/` → kết quả ở `REVIEW.md`. `APPROVE` → sửa IDEAS thành `handed-off`. `REQUEST_CHANGES` → chuyển nguyên danh sách đánh số về đúng agent của file bị nêu (SendMessage nếu agent còn, không thì giao mới kèm đường dẫn `REVIEW.md`), rồi critic soát lại; tối đa 2 lần sửa. Lần soát thứ ba vẫn `REQUEST_CHANGES` → NEED_HUMAN, giữ trạng thái `approved`.

**Bước 7 — Tổng kết (`BƯỚC: 7 tổng kết`).** Ghi `STATUS: DONE`, mục `Agent đang chạy` và `Việc kế tiếp` để `(trống)`, một dòng Nhật ký chốt vòng. In cho người dùng:
- số tín hiệu, nỗi đau, thẻ đã tạo; bảng `ID · tên · track · điểm · verdict · trạng thái` của vòng (lọc từ IDEAS);
- với mỗi thẻ `handed-off`: khối lệnh ở mục "SAU KHI BÀN GIAO" của scout-spec (`/team-build scout/handoff/IDEA-xxx/REQUIREMENTS.md`, chép `handoff/` sang dự án, `/mkt-setup` → `/mkt pre`), lời nhắc `/scout-review IDEA-xxx d14` sau phát hành, và việc `HUMAN:` còn treo (test trả phí, `/mkt t0` cho thẻ `CẦN TEST NỘI DUNG`);
- vòng không có bàn giao → nói thẳng vì sao (không có `KEEP`, hoặc người dùng dừng), thẻ `PARK` thiếu bằng chứng gì, và gợi ý `/scout <ngách>` hoặc `/scout-spec IDEA-xxx` nếu vẫn muốn làm một thẻ.

# CHẠY KHÔNG NGƯỜI (`IZI_UNATTENDED=1` hoặc `IZI_COMPANY=1`)
Đầu lượt kiểm một lần: `echo "${IZI_UNATTENDED:-0}${IZI_COMPANY:-0}"` có số `1` → phiên không có ai trả lời (cron, `claude -p`, izi-company mở). Khi đó KHÔNG gọi AskUserQuestion (hook `unattended` cũng chặn).
- Bước 0: `scout/CONFIG.md` đủ `TRACK` → không hỏi, dòng còn thiếu lấy mặc định như mục Bước 0. Thiếu `TRACK` và `$ARGUMENTS` không có track → `NEED_HUMAN` (`Cần làm: ghi scout/CONFIG.md hoặc chạy /scout có người`). `reconfig` trong phiên không người → bỏ qua tham số đó.
- Bước 5 giữ nguyên là cổng: ghi `NEED_HUMAN` rồi dừng, trừ khi có `auto`. Người dùng (hoặc phiên điều phối cấp trên) trả lời bằng `/scout IDEA-xxx`.

# CHỈ DỪNG HỎI NGƯỜI DÙNG KHI
Bước 0 thiếu cấu hình (một AskUserQuestion, không kết thúc lượt; phiên không hỏi được mà CONFIG thiếu → NEED_HUMAN); Bước 5 (trừ khi `auto`); Bước 1 không thu được nỗi đau nào sau khi đã giao lại; agent `BLOCKED` hai lần ở việc mà bước sau phụ thuộc; critic vẫn `REQUEST_CHANGES` sau 2 lần sửa; Stop hook báo đã tiếp tục quá số lần cho phép. Khi đó ghi `STATUS: NEED_HUMAN`, ngay dưới `Lý do: <một câu>` và `Cần làm: <việc người dùng làm>`, in tóm tắt tiến độ, rồi dừng. Mọi thứ khác: tự quyết theo bằng chứng trong báo cáo và ghi giả định vào Nhật ký.

# SAU MỖI BƯỚC
Cập nhật `scout/STATE.md` một lần cho cả lượt (`BƯỚC`, `Agent đang chạy`, `Việc kế tiếp`, một dòng Nhật ký có giờ) và in 1–2 dòng tiến độ, vd `Vòng 2026-W49 · bước 3 chấm · 2 market-analyst đang chạy · 41 tín hiệu · 9 nỗi đau · 10 thẻ`. Không in lại báo cáo sub agent.
