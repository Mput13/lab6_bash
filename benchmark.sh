#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT="$ROOT_DIR/recode_texts.sh"

files="${1:-500}"
lines_per_file="${2:-200}"

workdir="$(mktemp -d)"
trap 'rm -rf "$workdir"' EXIT

mkdir -p "$workdir/data"/{a,b,c}

sample=$'\xcf\xf0\xe8\xe2\xe5\xf2, \xec\xe8\xf0!\n'

for ((i = 1; i <= files; i++)); do
  case $((i % 3)) in
    0) dir="$workdir/data/a" ;;
    1) dir="$workdir/data/b" ;;
    *) dir="$workdir/data/c" ;;
  esac

  path="$dir/file_$i.txt"
  for ((line = 1; line <= lines_per_file; line++)); do
    printf '%s' "$sample" >> "$path"
  done
done

printf '\x00\xff\x00binary\n' > "$workdir/data/blob.bin"

printf 'dataset: files=%d lines_per_file=%d directory=%s\n' "$files" "$lines_per_file" "$workdir/data"
/usr/bin/time -p "$SCRIPT" "$workdir/data" WINDOWS-1251 UTF-8 >/dev/null
