#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat >&2 <<'USAGE'
Usage: ./recode_texts.sh DIRECTORY FROM_ENCODING TO_ENCODING

Recursively recode all text files under DIRECTORY using iconv.
Example: ./recode_texts.sh ./data WINDOWS-1251 UTF-8
USAGE
}

if [[ $# -ne 3 ]]; then
  usage
  exit 2
fi

directory="$1"
from_encoding="$2"
to_encoding="$3"

if [[ ! -d "$directory" ]]; then
  printf 'Error: directory does not exist: %s\n' "$directory" >&2
  exit 1
fi

command -v file >/dev/null || {
  printf 'Error: required command not found: file\n' >&2
  exit 1
}

command -v iconv >/dev/null || {
  printf 'Error: required command not found: iconv\n' >&2
  exit 1
}

is_text_file() {
  local path="$1"
  local mime

  mime="$(file -b --mime-type "$path" 2>/dev/null || file -bI "$path" 2>/dev/null || true)"
  [[ "$mime" == text/* ]]
}

processed=0
skipped=0
failed=0

while IFS= read -r -d '' path; do
  if ! is_text_file "$path"; then
    ((skipped += 1))
    continue
  fi

  tmp="$(mktemp "${path}.tmp.XXXXXX")"

  if iconv -f "$from_encoding" -t "$to_encoding" "$path" > "$tmp"; then
    cat "$tmp" > "$path"
    rm -f "$tmp"
    ((processed += 1))
    printf 'recoded: %s\n' "$path"
  else
    rm -f "$tmp"
    ((failed += 1))
    printf 'failed: %s\n' "$path" >&2
  fi
done < <(find "$directory" -type f -print0)

printf 'processed=%d skipped=%d failed=%d\n' "$processed" "$skipped" "$failed"

if ((failed > 0)); then
  exit 1
fi
