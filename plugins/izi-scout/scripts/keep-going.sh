#!/usr/bin/env bash
# Stop hook của izi-scout: không cho phiên điều phối dừng khi vòng /scout chưa xong.
# In {"decision":"block","reason":"..."} thì Claude phải làm tiếp theo reason.
# Cho dừng khi:
#   - không có scout/STATE.md, hoặc STATUS: DONE | NEED_HUMAN;
#   - có scout/.pm-sessions mà session_id không nằm trong đó (phiên phụ của người dùng);
#   - còn file trong scout/.agents/ của phiên này, sửa trong 3 giờ qua (agent nền đang chạy,
#     harness sẽ tự đánh thức phiên khi agent xong). File cũ hơn 3 giờ là rác → xoá.
# Còn lại → block. Bộ đếm chỉ tăng khi thật sự block; quá SCOUT_MAX_CONTINUES thì yêu cầu NEED_HUMAN.
# Thiếu python3 hoặc lỗi đọc JSON → block khi chưa xong. Luôn exit 0. Tương thích bash 3.2.

IN=$(cat 2>/dev/null) || IN=""
MAX_CONTINUES=${SCOUT_MAX_CONTINUES:-120}
case "$MAX_CONTINUES" in ''|*[!0-9]*) MAX_CONTINUES=120 ;; esac

re_cwd='"cwd"[[:space:]]*:[[:space:]]*"([^"]*)"'
JCWD=""; [[ $IN =~ $re_cwd ]] && JCWD=${BASH_REMATCH[1]}

# gốc dự án có scout/STATE.md: CLAUDE_PROJECT_DIR → cwd của hook → thư mục hiện tại, đi ngược lên ≤8 cấp
ROOT=""
for b in "$CLAUDE_PROJECT_DIR" "$JCWD" "$PWD"; do
  p=$b; i=0
  while [ -n "$p" ] && [ "$i" -lt 8 ]; do
    if [ -f "$p/scout/STATE.md" ]; then ROOT=$p; break 2; fi
    q=${p%/*}; [ -n "$q" ] || q=/
    [ "$q" = "$p" ] && break
    p=$q; i=$((i+1))
  done
done

[ -n "$ROOT" ] || exit 0
STATE="$ROOT/scout/STATE.md"
COUNTER="$ROOT/scout/.scout-continues"

if grep -qE '^STATUS:[[:space:]]*(DONE|NEED_HUMAN)' "$STATE" 2>/dev/null; then
  rm -f "$COUNTER"
  exit 0
fi

DEC=""
if command -v python3 >/dev/null 2>&1; then
  DEC=$(printf '%s' "$IN" | KG_DIR="$ROOT/scout" python3 -I -S -c '
import sys, os, json, time
def decide():
    try: d = json.loads(sys.stdin.read())
    except Exception: return "block"
    if not isinstance(d, dict): return "block"
    sd = os.environ.get("KG_DIR") or ""
    if not sd: return "block"
    sid = "".join(str(d.get("session_id") or "").split())
    sp = os.path.join(sd, ".pm-sessions")
    if sid and os.path.isfile(sp):
        try:
            with open(sp, encoding="utf-8", errors="replace") as f: have = set(l.strip() for l in f)
            if sid not in have: return "allow:other-session"
        except Exception: pass
    ad = os.path.join(sd, ".agents")
    try: names = os.listdir(ad)
    except Exception: names = []
    now, live = time.time(), False
    for n in names:
        p = os.path.join(ad, n)
        try:
            if not os.path.isfile(p): continue
            if now - os.path.getmtime(p) > 3 * 3600:
                os.remove(p); continue
            fs = ""
            with open(p, encoding="utf-8", errors="replace") as f:
                for l in f:
                    if l.startswith("session_id="): fs = l.split("=", 1)[1].strip()
            if not fs or not sid or fs == sid: live = True
        except Exception: continue
    return "allow:agents" if live else "block"
try: print(decide())
except Exception: print("block")
' 2>/dev/null)
fi

case "$DEC" in
  allow*) exit 0 ;;
esac

n=0; [ -f "$COUNTER" ] && n=$(cat "$COUNTER" 2>/dev/null)
case "$n" in ''|*[!0-9]*) n=0 ;; esac
n=$((n+1)); echo "$n" > "$COUNTER" 2>/dev/null
if [ "$n" -gt "$MAX_CONTINUES" ]; then
  echo "{\"decision\":\"block\",\"reason\":\"Đã tiếp tục $n lần. Ghi STATUS: NEED_HUMAN vào scout/STATE.md kèm lý do, in tóm tắt tiến độ, rồi dừng.\"}"
  exit 0
fi

cat <<'EOF'
{"decision":"block","reason":"Vòng /scout chưa xong và không còn agent nền nào chạy. Giao việc kế tiếp theo skill scout (xem dòng BƯỚC trong scout/STATE.md; chỉ đọc phần đầu: `sed -n '1,/^## Nhật ký/p' scout/STATE.md`). Xong vòng hoặc phải hỏi người dùng → ghi STATUS: DONE / NEED_HUMAN rồi dừng."}
EOF
exit 0
