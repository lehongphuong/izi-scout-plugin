#!/usr/bin/env bash
# izi-scout scout-guard — một script cho 4 hook, tách nhánh theo hook_event_name:
#   UserPromptSubmit : prompt là lệnh /scout, /scout-spec, /scout-review (kể cả dạng
#                      <command-name>/izi-scout:scout…) → ghi session_id vào scout/.pm-sessions.
#   SubagentStart    : tạo scout/.agents/<agent_id> — chỉ khi đã có scout/.
#   SubagentStop     : xoá scout/.agents/<agent_id>.
#   PreToolUse       : (1) phiên chính ghi scout/STATE.md → cũng ghi vào sổ phiên điều phối;
#                      (2) khi STATUS: RUNNING và phiên chính nằm trong sổ → chặn điều phối tự làm:
#                          R1 chờ bằng vòng lặp, R2 tự nghiên cứu (WebSearch/WebFetch/trình duyệt/
#                          Sensor Tower), R3 ghi file ngoài scout/ và .claude/.
# Tắt chặn: IZI_SCOUT_GUARD=0 hoặc touch scout/.guard-off.
# Không bao giờ làm hỏng Claude Code: chỉ in JSON deny khi chặn, còn lại im lặng, luôn exit 0.
# Tương thích bash 3.2 (macOS).

IN=$(cat 2>/dev/null) || IN=""
[ -n "$IN" ] || exit 0

re_ev='"hook_event_name"[[:space:]]*:[[:space:]]*"([A-Za-z]+)"'
re_tool='"tool_name"[[:space:]]*:[[:space:]]*"([^"]*)"'
re_cwd='"cwd"[[:space:]]*:[[:space:]]*"([^"]*)"'
re_aid='"agent_id"[[:space:]]*:[[:space:]]*"[^"]'

EV=""; [[ $IN =~ $re_ev ]] && EV=${BASH_REMATCH[1]}
JCWD=""; [[ $IN =~ $re_cwd ]] && JCWD=${BASH_REMATCH[1]}

# find_root f|d — gốc dự án có scout/STATE.md (f) hoặc có scout/ (d), đi ngược lên tối đa 8 cấp
find_root() {
  local b p q i
  for b in "$CLAUDE_PROJECT_DIR" "$JCWD" "$PWD"; do
    p=$b; i=0
    while [ -n "$p" ] && [ "$i" -lt 8 ]; do
      if [ "$1" = f ]; then
        [ -f "$p/scout/STATE.md" ] && { printf '%s' "$p"; return 0; }
      else
        [ -d "$p/scout" ] && { printf '%s' "$p"; return 0; }
      fi
      q=${p%/*}; [ -n "$q" ] || q=/
      [ "$q" = "$p" ] && break
      p=$q; i=$((i+1))
    done
  done
  return 1
}

ROOT=""; SROOT=""

case "$EV" in
  PreToolUse)
    [[ $IN =~ $re_aid ]] && exit 0
    TOOL=""; [[ $IN =~ $re_tool ]] && TOOL=${BASH_REMATCH[1]}
    case "$TOOL" in
      Bash|Write|Edit|MultiEdit|NotebookEdit|WebSearch|WebFetch) ;;
      mcp__claude-in-chrome__*|mcp__*sensor*|mcp__*playwright*) ;;
      *) exit 0 ;;
    esac
    ROOT=$(find_root f) || ROOT=""
    SROOT=$ROOT
    [ -n "$SROOT" ] || SROOT=$(find_root d) || SROOT=""
    # chưa có STATE và lệnh không nhắc tới STATE.md → không có gì để làm
    if [ -z "$ROOT" ]; then case "$IN" in *STATE.md*) ;; *) exit 0 ;; esac; fi
    ;;
  UserPromptSubmit)
    case "$IN" in *scout*) ;; *) exit 0 ;; esac
    SROOT=$(find_root d) || SROOT=""
    ;;
  SubagentStart|SubagentStop)
    SROOT=$(find_root d) || exit 0
    ;;
  *) exit 0 ;;
esac

command -v python3 >/dev/null 2>&1 || exit 0
FALLBACK=${CLAUDE_PROJECT_DIR:-${JCWD:-$PWD}}

printf '%s' "$IN" | SG_ROOT="$ROOT" SG_SROOT="$SROOT" SG_FALLBACK="$FALLBACK" python3 -I -S -c '
import sys, os, json, re, time

OFF = " (tắt: touch scout/.guard-off)"
CMD_RE = re.compile(r"(^|\s|>)/(izi-scout:)?scout(-spec|-review)?(\s|$|<)")
TAG_RE = re.compile(r"<command-name>/?(izi-scout:)?scout(-spec|-review)?</command-name>")
R1_MSG = "Không chờ bằng vòng lặp. Agent nền xong sẽ tự báo; hết việc giao thì kết thúc lượt."
R2_MSG = "Điều phối không tự nghiên cứu. Quét tín hiệu → trend-scout; review/Reddit → pain-miner; số liệu đối thủ → market-analyst."
R3_MSG = "Điều phối chỉ ghi trong scout/. Thẻ ý tưởng, đặc tả, brief → giao sub agent."
R1 = [re.compile(p, f) for p, f in (
    (r"\bsleep\s+[0-9]", 0),
    (r"\buntil\b", 0),
    (r"\bwhile\s+(true\b|:(\s|;|$))", re.I | re.M),
    (r"\bwhile\b.*\bsleep\b", re.S),
    (r"(?<![\w-])watch\s", 0),
    (r"\btail\b[^\n|;&]*\s-[A-Za-z0-9]*[fF]\b", 0),
)]
R2_BASH = re.compile(r"(?<![\w./-])(curl|wget)\s")

def strip_quotes(s):
    out, i, n = [], 0, len(s)
    while i < n:
        c = s[i]
        if c == "\\" and i + 1 < n:
            out.append(s[i:i + 2]); i += 2; continue
        if c == "\x27":
            j = s.find("\x27", i + 1)
            i = n if j < 0 else j + 1
            out.append("\x27\x27"); continue
        if c == "\"":
            j = i + 1
            while j < n and s[j] != "\"":
                j += 2 if s[j] == "\\" else 1
            i = j + 1
            out.append("\"\""); continue
        out.append(c); i += 1
    return "".join(out)

def variants(p):
    out = set()
    for fn in (os.path.normpath, os.path.realpath):
        try: out.add(fn(p))
        except Exception: pass
    return out

def under(p, d):
    d = d.rstrip("/") or "/"
    return p == d or p.startswith(d + "/")

def write_rule(fp, root, cwd):
    if not isinstance(fp, str) or not fp: return None
    if not os.path.isabs(fp): fp = os.path.join(cwd or root, fp)
    allowed = set()
    for r in variants(root):
        allowed.add(os.path.join(r, "scout")); allowed.add(os.path.join(r, ".claude"))
    home = os.environ.get("HOME")
    if home:
        for h in variants(home): allowed.add(os.path.join(h, ".claude"))
    for c in variants(fp):
        if any(under(c, a) for a in allowed): return None
    return R3_MSG

def writes_state(tool, ti):
    if tool in ("Write", "Edit", "MultiEdit"):
        fp = str(ti.get("file_path") or "").replace("\\", "/")
        return fp == "scout/STATE.md" or fp.endswith("/scout/STATE.md")
    if tool == "Bash":
        c = str(ti.get("command") or "")
        if "STATE.md" not in c: return False
        if re.search(r"(>>?|\btee\b(\s+-a)?)\s*[\x27\"]?[^\s;&|]*scout/STATE\.md", c): return True
        if "scout/STATE.md" in c and re.search(r"\bsed\s+(-[A-Za-z]*\s+)*-[A-Za-z]*i|\bperl\s+(-[A-Za-z]*\s+)*-[A-Za-z]*i|open\(", c): return True
    return False

def read_lines(p):
    try:
        with open(p, encoding="utf-8", errors="replace") as f: return set(l.strip() for l in f)
    except Exception: return None

def main():
    try: d = json.loads(sys.stdin.read() or "{}")
    except Exception: return
    if not isinstance(d, dict): return
    ev = d.get("hook_event_name") or ""
    sid = re.sub(r"\s", "", str(d.get("session_id") or ""))
    aid = d.get("agent_id")
    root = os.environ.get("SG_ROOT") or ""
    sroot = os.environ.get("SG_SROOT") or root
    cwd = d.get("cwd") if isinstance(d.get("cwd"), str) else ""

    def register(create=False):
        # create=True chỉ khi người dùng gõ lệnh /scout: lúc đó mới được tạo scout/. Phiên khác chỉ nhắc tới
        # <lab>/scout/STATE.md (điều phối izi-company) không được làm mọc scout/ ở thư mục đang đứng.
        if not sid or aid: return
        base = sroot or ((os.environ.get("SG_FALLBACK") or cwd) if create else "")
        if not base: return
        sd = os.path.join(base, "scout")
        try:
            if not os.path.isdir(sd):
                if not create: return
                os.makedirs(sd)
            p = os.path.join(sd, ".pm-sessions")
            if sid in (read_lines(p) or set()): return
            with open(p, "a", encoding="utf-8") as f: f.write(sid + "\n")
        except Exception: pass

    def agent_file():
        if not sroot or not isinstance(aid, str): return None
        name = re.sub(r"[^A-Za-z0-9_.-]", "_", aid)[:120].lstrip(".")
        return os.path.join(sroot, "scout", ".agents", name) if name else None

    if ev == "UserPromptSubmit":
        pr = d.get("prompt")
        pr = pr if isinstance(pr, str) else ""
        if CMD_RE.search(pr) or TAG_RE.search(pr): register(True)
        return
    if ev == "SubagentStart":
        p = agent_file()
        if not p: return
        try:
            if not os.path.isdir(os.path.dirname(p)): os.makedirs(os.path.dirname(p))
            with open(p, "w", encoding="utf-8") as f:
                f.write("agent_type=%s\nsession_id=%s\nstarted=%d\n" % (
                    re.sub(r"\s", " ", str(d.get("agent_type") or "")), sid, int(time.time())))
        except Exception: pass
        return
    if ev == "SubagentStop":
        p = agent_file()
        if p:
            try: os.remove(p)
            except Exception: pass
        return
    if ev != "PreToolUse" or aid: return

    tool = str(d.get("tool_name") or "")
    ti = d.get("tool_input") if isinstance(d.get("tool_input"), dict) else {}
    if writes_state(tool, ti): register()

    if not root: return
    try:
        with open(os.path.join(root, "scout", "STATE.md"), encoding="utf-8", errors="replace") as f:
            if not re.search(r"^STATUS:\s*RUNNING", f.read(), re.M): return
    except Exception: return
    if os.environ.get("IZI_SCOUT_GUARD") == "0" or os.path.exists(os.path.join(root, "scout", ".guard-off")): return
    have = read_lines(os.path.join(root, "scout", ".pm-sessions"))
    if not have or sid not in have: return

    msg = None
    if tool in ("WebSearch", "WebFetch") or tool.startswith("mcp__"): msg = R2_MSG
    elif tool == "Bash":
        code = strip_quotes(str(ti.get("command") or ""))
        if any(r.search(code) for r in R1): msg = R1_MSG
        elif R2_BASH.search(code): msg = R2_MSG
    elif tool in ("Write", "Edit", "MultiEdit", "NotebookEdit"):
        msg = write_rule(ti.get("file_path") or ti.get("notebook_path"), root, cwd)
    if not msg: return
    out = {"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "deny",
                                  "permissionDecisionReason": msg + OFF}}
    sys.stdout.buffer.write(json.dumps(out, ensure_ascii=False).encode("utf-8"))
    sys.stdout.flush()

try: main()
except Exception: pass
' 2>/dev/null
exit 0
