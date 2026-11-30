#!/usr/bin/env bash
# Kiểm thử keep-going.sh (Stop) + scout-guard.sh. Chạy: bash scripts/tests/hooks.test.sh
# In "PASS n/n"; có ca hỏng thì exit 1. Mọi thứ chạy trong thư mục tạm.

# bash 3.2 (macOS) brace-expand chuỗi JSON "{…,…}" nằm trong "$(…)" làm lệch tham số của check → tắt.
set +B

SRC=$(cd "$(dirname "$0")/.." && pwd)
T=$(mktemp -d 2>/dev/null || mktemp -d -t scouthooks)
trap 'rm -rf "$T"' EXIT
T=$(cd "$T" && pwd -P)
P="$T/proj"; mkdir -p "$P" "$T/home"
export HOME="$T/home"
unset CLAUDE_PROJECT_DIR IZI_SCOUT_GUARD
KG="$SRC/keep-going.sh"; SG="$SRC/scout-guard.sh"
pass=0; total=0

check() { # tên, mong đợi (chuỗi con; "" = phải rỗng), thực tế
  total=$((total+1))
  if [ -z "$2" ]; then
    if [ -z "$3" ]; then pass=$((pass+1)); else echo "FAIL: $1 — mong rỗng, được: $3"; fi
  else
    case "$3" in *"$2"*) pass=$((pass+1)) ;; *) echo "FAIL: $1 — mong chứa '$2', được: $3" ;; esac
  fi
}
kg() { printf '%s' "$1" | bash "$KG"; }
sg() { printf '%s' "$1" | bash "$SG"; }
pre() { # session, tool, tool_input json, [agent_id]
  local a=""; [ -n "$4" ] && a=",\"agent_id\":\"$4\""
  sg "{\"hook_event_name\":\"PreToolUse\",\"session_id\":\"$1\",\"cwd\":\"$P\",\"tool_name\":\"$2\",\"tool_input\":$3$a}"
}

# --- keep-going ---
check "không có STATE → cho dừng" "" "$(kg "{\"session_id\":\"s1\",\"cwd\":\"$P\"}")"
mkdir -p "$P/scout"
printf 'STATUS: RUNNING\nBƯỚC: 2\n' > "$P/scout/STATE.md"
check "RUNNING → block" '"decision":"block"' "$(kg "{\"session_id\":\"s1\",\"cwd\":\"$P\"}")"
check "cwd là thư mục con → vẫn tìm thấy" '"decision":"block"' "$(mkdir -p "$P/a/b"; kg "{\"session_id\":\"s1\",\"cwd\":\"$P/a/b\"}")"
printf 'STATUS: DONE\n' > "$P/scout/STATE.md"
check "DONE → cho dừng" "" "$(kg "{\"session_id\":\"s1\",\"cwd\":\"$P\"}")"
printf 'STATUS: NEED_HUMAN\n' > "$P/scout/STATE.md"
check "NEED_HUMAN → cho dừng" "" "$(kg "{\"session_id\":\"s1\",\"cwd\":\"$P\"}")"
printf 'STATUS: RUNNING\n' > "$P/scout/STATE.md"

# --- đăng ký phiên điều phối ---
sg "{\"hook_event_name\":\"UserPromptSubmit\",\"session_id\":\"pm1\",\"cwd\":\"$P\",\"prompt\":\"/scout app cho thợ xây\"}"
check "/scout ghi sổ phiên" "pm1" "$(cat "$P/scout/.pm-sessions" 2>/dev/null)"
sg "{\"hook_event_name\":\"UserPromptSubmit\",\"session_id\":\"x9\",\"cwd\":\"$P\",\"prompt\":\"scout là gì vậy\"}"
check "nhắc chữ scout không phải lệnh → không ghi" "" "$(grep x9 "$P/scout/.pm-sessions")"
sg "{\"hook_event_name\":\"UserPromptSubmit\",\"session_id\":\"pm2\",\"cwd\":\"$P\",\"prompt\":\"<command-name>/izi-scout:scout-spec</command-name>\"}"
check "dạng command-name ghi sổ" "pm2" "$(cat "$P/scout/.pm-sessions")"
check "phiên phụ không trong sổ → cho dừng" "" "$(kg "{\"session_id\":\"other\",\"cwd\":\"$P\"}")"
check "phiên điều phối → block" '"decision":"block"' "$(kg "{\"session_id\":\"pm1\",\"cwd\":\"$P\"}")"

# --- theo dõi agent nền ---
sg "{\"hook_event_name\":\"SubagentStart\",\"session_id\":\"pm1\",\"cwd\":\"$P\",\"agent_id\":\"ag1\",\"agent_type\":\"izi-scout:pain-miner\"}"
check "SubagentStart tạo file" "session_id=pm1" "$(cat "$P/scout/.agents/ag1" 2>/dev/null)"
check "còn agent nền → cho dừng" "" "$(kg "{\"session_id\":\"pm1\",\"cwd\":\"$P\"}")"
sg "{\"hook_event_name\":\"SubagentStop\",\"session_id\":\"pm1\",\"cwd\":\"$P\",\"agent_id\":\"ag1\"}"
check "SubagentStop xoá file" "" "$(ls "$P/scout/.agents")"
check "hết agent → block lại" '"decision":"block"' "$(kg "{\"session_id\":\"pm1\",\"cwd\":\"$P\"}")"

# --- chặn điều phối tự làm ---
check "điều phối WebSearch → chặn" '"permissionDecision": "deny"' "$(pre pm1 WebSearch '{"query":"top apps"}')"
check "điều phối WebFetch → chặn" 'deny' "$(pre pm1 WebFetch '{"url":"https://x.y"}')"
check "sub agent WebSearch → cho" "" "$(pre pm1 WebSearch '{"query":"top apps"}' ag2)"
check "phiên phụ WebSearch → cho" "" "$(pre other WebSearch '{"query":"q"}')"
check "điều phối curl → chặn" 'deny' "$(pre pm1 Bash '{"command":"curl -s https://itunes.apple.com/search?term=x"}')"
check "điều phối sleep chờ → chặn" 'vòng lặp' "$(pre pm1 Bash '{"command":"sleep 30; cat scout/IDEAS.md"}')"
check "chữ sleep trong chuỗi → cho" "" "$(pre pm1 Bash '{"command":"echo \"sleep 5 la gi\" >> scout/notes.md"}')"
check "điều phối đọc STATE → cho" "" "$(pre pm1 Bash '{"command":"sed -n 1,20p scout/STATE.md"}')"
check "điều phối ghi scout/ → cho" "" "$(pre pm1 Write "{\"file_path\":\"$P/scout/STATE.md\",\"content\":\"x\"}")"
check "điều phối ghi ngoài scout/ → chặn" 'deny' "$(pre pm1 Write "{\"file_path\":\"$P/src/app.ts\",\"content\":\"x\"}")"
check "đường dẫn tương đối ngoài scout/ → chặn" 'deny' "$(pre pm1 Edit '{"file_path":"README.md","old_string":"a","new_string":"b"}')"
touch "$P/scout/.guard-off"
check "có .guard-off → không chặn" "" "$(pre pm1 WebSearch '{"query":"q"}')"
rm -f "$P/scout/.guard-off"
check "IZI_SCOUT_GUARD=0 → không chặn" "" "$(IZI_SCOUT_GUARD=0 pre pm1 WebSearch '{"query":"q"}')"
printf 'STATUS: DONE\n' > "$P/scout/STATE.md"
check "STATUS DONE → không chặn" "" "$(pre pm1 WebSearch '{"query":"q"}')"

# --- ghi STATE tự đăng ký phiên ---
printf 'STATUS: RUNNING\n' > "$P/scout/STATE.md"
pre pm3 Write "{\"file_path\":\"$P/scout/STATE.md\",\"content\":\"STATUS: RUNNING\"}" >/dev/null
check "ghi STATE → vào sổ" "pm3" "$(cat "$P/scout/.pm-sessions")"

# --- không làm hỏng khi đầu vào rác ---
check "stdin rỗng" "" "$(sg "")"
check "JSON rác" "" "$(sg "{{{not json")"
check "event lạ" "" "$(sg "{\"hook_event_name\":\"SessionStart\",\"cwd\":\"$P\"}")"

# --- unattended: chặn hộp hỏi khi chạy không người ---
UA="$SRC/unattended.sh"
check "unattended tắt → im lặng" "" "$(printf '{}' | env -u IZI_COMPANY -u IZI_UNATTENDED bash "$UA")"
check "IZI_COMPANY=1 → chặn AskUserQuestion" '"permissionDecision":"deny"' "$(printf '{}' | IZI_COMPANY=1 bash "$UA")"
check "IZI_UNATTENDED=1 → chặn, trỏ đúng STATE" 'scout/STATE.md' "$(printf '{}' | IZI_UNATTENDED=1 bash "$UA")"
check "kết quả là JSON hợp lệ" "ok" "$(printf '{}' | IZI_COMPANY=1 bash "$UA" | python3 -c 'import json,sys; json.load(sys.stdin); print("ok")')"

echo "PASS $pass/$total"
[ "$pass" = "$total" ]
