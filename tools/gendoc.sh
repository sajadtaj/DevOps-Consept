#!/usr/bin/env bash
# encoding: UTF-8
# -----------------------------------------------------------------------------
# docgen.sh  —  تولید coddoc.md
# -----------------------------------------------------------------------------
set -euo pipefail
export LC_ALL=C.UTF-8

# ------------------------- تنظیمات قابل ویرایش -------------------------------
IMPORTANT_EXTS=("yml" "yaml" "py" "sh" "sql" "json" "conf" "env.example" "enc.example" "Dockerfile" "cfg")
EXCLUDES=(".git" ".vagrant" "node_modules" "__pycache__" ".idea" ".vscode" ".cache" "ENV" "venv" ".venv")

MAX_LINES=1000
HEAD_TAKE=500
TAIL_TAKE=500

OUT_FILE="coddoc.md"

# -------------------------- توابع کمکی --------------------------------------
project_name() { basename "$(pwd)"; }

human_size() {
  local bytes="$1"
  awk -v b="$bytes" '
    function human(x,   u,i){u[0]="B";u[1]="KB";u[2]="MB";u[3]="GB";u[4]="TB";i=0;while(x>=1024&&i<4){x/=1024;i++}
      if(i==0) printf "%d %s", x,u[i]; else printf "%.2f %s", x,u[i]}
    BEGIN{human(b)}
  '
}

# شمارش امن تعداد "/" بدون grep (سازگار با set -e)
count_slashes() {
  # نمونه ورودی: ansible/roles/db/tasks/main.yml -> خروجی: 4
  local p="$1"
  local only_slashes="${p//[^\/]/}"   # تمام کاراکترهای غیر "/" حذف می‌شوند
  echo "${#only_slashes}"
}

is_excluded() {
  local path="$1"
  for ex in "${EXCLUDES[@]}"; do
    if [[ "$path" == "./$ex"* ]] || [[ "$path" == "$ex"* ]]; then
      return 0
    fi
  done
  return 1
}

is_important_file() {
  local path="$1" base ext
  base="$(basename -- "$path")"
  # Dockerfile
  if [[ "$base" == "Dockerfile" ]]; then
    echo "Dockerfile"; return 0
  fi
  # الگوهای چندبخشی
  if [[ "$base" == *.env.example ]]; then
    echo "env.example"; return 0
  fi
  if [[ "$base" == *.enc.example ]]; then
    echo "enc.example"; return 0
  fi
  # پسوند ساده
  ext="${base##*.}"
  for e in "${IMPORTANT_EXTS[@]}"; do
    if [[ "$ext" == "$e" ]]; then
      echo "$ext"; return 0
    fi
  done
  return 1
}

icon_for() {
  case "$1" in
    Dockerfile)  echo "🐳" ;;
    env.example) echo "⚙️" ;;
    enc.example) echo "🔐" ;;
    yml|yaml|py|sh|sql|json) echo "🧩" ;;
    conf)        echo "⚙️" ;;
    *)           echo "🧩" ;;
  esac
}

lang_for() {
  case "$1" in
    Dockerfile)  echo "dockerfile" ;;
    yml|yaml)    echo "yaml" ;;
    py)          echo "python" ;;
    sh)          echo "bash" ;;
    sql)         echo "sql" ;;
    json)        echo "json" ;;
    conf)        echo "conf" ;;
    env.example) echo "ini" ;;
    enc.example) echo "text" ;;
    *)           echo "text" ;;
  esac
}

header_for() {
  # depth: تعداد "/" در مسیر نسبی (بدون ./) ؛ is_file: 0/1
  local depth="$1" is_file="${2:-0}" level hashes=""
  if [[ "$is_file" -eq 1 ]]; then
    level=$(( 3 + depth ))
  else
    level=$(( 2 + depth ))
  fi
  (( level > 6 )) && level=6
  while (( ${#hashes} < level )); do hashes+="#"; done
  echo "$hashes"
}

emit_file_content() {
  local path="$1" lang="$2"
  if ! [[ -r "$path" ]]; then
    echo ""
    echo "_<خطا: دسترسی به فایل ممکن نیست>_"
    return
  fi
  # آمار
  local total sizeB sizeH
  total=$(wc -l < "$path" 2>/dev/null || echo 0)
  # stat GNU/ BSD
  sizeB=$(stat -c %s "$path" 2>/dev/null || stat -f%z "$path" 2>/dev/null || echo 0)
  sizeH=$(human_size "$sizeB")

  echo ""
  echo "**متادیتا:** خطوط: \`$total\` | حجم: \`$sizeH\`"
  echo ""
  echo "\`\`\`$lang"
  if (( total <= MAX_LINES )); then
    cat -- "$path"
  else
    head -n "$HEAD_TAKE" -- "$path"
    echo "# --- [ محتوا خلاصه شد ] ---"
    tail -n "$TAIL_TAKE" -- "$path"
  fi
  echo "\`\`\`"
  echo ""
}

emit_tree_block() {
  echo '```text'
  if command -v tree >/dev/null 2>&1; then
    local pattern=""
    for ex in "${EXCLUDES[@]}"; do
      [[ -n "$pattern" ]] && pattern+="|"
      pattern+="$ex"
    done
    if [[ -n "$pattern" ]]; then
      tree -a -I "$pattern"
    else
      tree -a
    fi
  else
    # find fallback
    find . -mindepth 1 \
      $(for ex in "${EXCLUDES[@]}"; do printf -- "-path ./%q -prune -o " "$ex"; done) \
      -print | sed -e 's#^\./##' | sort
  fi
  echo '```'
}

# -------------------------- گردآوری مسیرها -------------------------------
# دایرکتوری‌ها
mapfile -d '' ALL_DIRS < <(
  find . -type d \
    $(for ex in "${EXCLUDES[@]}"; do printf -- "-path ./%q -prune -o " "$ex"; done) \
    -print0 | sort -z
)

# فایل‌ها
mapfile -d '' ALL_FILES < <(
  find . -type f \
    $(for ex in "${EXCLUDES[@]}"; do printf -- "-path ./%q -prune -o " "$ex"; done) \
    -print0 | sort -z
)

# فایل‌های مهم
IMPORTANT_FILES_REL=()
IMPORTANT_KINDS=()
for fz in "${ALL_FILES[@]}"; do
  rel="${fz#./}"
  if is_excluded "$fz"; then
    continue
  fi
  # خروجی تابع را در متغیر بگیر، شکست تابع باعث خروج نشود
  kind="$(is_important_file "$rel" || true)"
  if [[ -n "${kind:-}" ]]; then
    IMPORTANT_FILES_REL+=("$rel")
    IMPORTANT_KINDS+=("$kind")
  fi
done

# -------------------------- تولید Markdown -------------------------------
PROJ_NAME="$(project_name)"

{
  echo "# ${PROJ_NAME}"
  echo
  echo "> مستند خودکار کد و ساختار پروژه."
  echo
  echo "## ساختار درختی پروژه"
  emit_tree_block

  echo
  echo "## فهرست فایل‌های مهم"
  if [[ "${#IMPORTANT_FILES_REL[@]}" -eq 0 ]]; then
    echo "- _فایلی مطابق الگوهای مهم یافت نشد._"
  else
    for idx in "${!IMPORTANT_FILES_REL[@]}"; do
      echo "- \`${IMPORTANT_FILES_REL[$idx]}\`"
    done
  fi

  echo
  echo "## محتوا بر اساس ساختار"

  # هدینگ برای دایرکتوری‌ها
  for d in "${ALL_DIRS[@]}"; do
    # skip ریشه
    [[ "$d" == "." || "$d" == "./" ]] && continue
    if is_excluded "$d"; then
      continue
    fi
    rel="${d#./}"
    depth=$(count_slashes "$rel")
    H="$(header_for "$depth" 0)"
    echo
    echo "$H 📁 $rel"
    echo
  done

  # هدینگ + محتوا برای فایل‌های مهم
  for idx in "${!IMPORTANT_FILES_REL[@]}"; do
    rel="${IMPORTANT_FILES_REL[$idx]}"
    kind="${IMPORTANT_KINDS[$idx]}"
    icon="$(icon_for "$kind")"
    lang="$(lang_for "$kind")"
    depth=$(count_slashes "$rel")
    H="$(header_for "$depth" 1)"

    echo
    echo "$H $icon $rel"
    emit_file_content "$rel" "$lang"
  done

} > "$OUT_FILE"

echo "✅ مستند تولید شد: $OUT_FILE"
