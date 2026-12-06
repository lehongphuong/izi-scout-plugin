#!/usr/bin/env bash
# archive-round.sh [thư mục scout] — đầu vòng mới: dời PAINS.md và SIGNALS.md của các vòng trước sang scout/archive/
# để agent không phải đọc lại hàng trăm KB dữ liệu cũ mỗi vòng. ID không bị dùng lại: file mới giữ một dòng
# "ID lớn nhất đã dùng", nên `grep -o 'P-[0-9]*'` vẫn ra số lớn nhất. Tra ID cũ: grep trong scout/archive/.
# Chỉ chạy khi STATE không RUNNING (giữa hai vòng). Không có gì để dời → im lặng, mã 0.
set -euo pipefail
S="${1:-scout}"
[ -d "$S" ] || { echo "không có thư mục $S"; exit 0; }
if [ -f "$S/STATE.md" ] && grep -q '^STATUS: RUNNING' "$S/STATE.md"; then
  echo "vòng đang chạy — không dời"; exit 0
fi
MIN_BYTES="${SCOUT_ARCHIVE_MIN_BYTES:-20000}"   # file nhỏ hơn thì để nguyên
stamp=$(date +%Y%m%d-%H%M)
mkdir -p "$S/archive"
moved=""
for kind in PAINS SIGNALS; do
  f="$S/$kind.md"; [ -f "$f" ] || continue
  size=$(wc -c <"$f" | tr -d ' ')
  [ "$size" -ge "$MIN_BYTES" ] || continue
  case $kind in PAINS) p=P ;; SIGNALS) p=S ;; esac
  # số lớn nhất trong file hiện tại và mọi file lưu trữ
  max=$( { cat "$f" "$S"/archive/*-"$kind".md 2>/dev/null || true; } | grep -oE "\b$p-[0-9]+" | sed "s/^$p-//" | sort -n | tail -1 || true)
  max=${max:-0}
  dest="$S/archive/$stamp-$kind.md"
  mv "$f" "$dest"
  {
    echo "# $kind — chỉ vòng hiện tại"
    echo
    echo "Vòng trước đã dời sang \`scout/archive/*-$kind.md\`. Tra một ID cũ: \`grep -n -A25 '<ID>' scout/archive/*-$kind.md\`."
    echo "ID lớn nhất đã dùng: $p-$max (ID mới nối tiếp từ số này)."
    echo
    if [ "$kind" = SIGNALS ]; then
      echo "| ID | Ngày | Loại | Tín hiệu | Số liệu | Nguồn | Ngách gợi ý |"
      echo "|---|---|---|---|---|---|---|"
    fi
  } >"$f"
  moved="$moved $kind.md(${size}B→$(basename "$dest"))"
done
[ -n "$moved" ] && echo "đã dời:$moved" || true
