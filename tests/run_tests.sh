#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPT="$ROOT_DIR/recode_texts.sh"

pass() {
  printf 'ok - %s\n' "$1"
}

fail() {
  printf 'not ok - %s\n' "$1" >&2
  exit 1
}

assert_eq() {
  local expected="$1"
  local actual="$2"
  local name="$3"

  if [[ "$actual" != "$expected" ]]; then
    printf 'expected: %s\nactual:   %s\n' "$expected" "$actual" >&2
    fail "$name"
  fi
}

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

test_recodes_text_files_recursively() {
  mkdir -p "$tmpdir/input/nested"
  printf '\xcf\xf0\xe8\xe2\xe5\xf2\n' > "$tmpdir/input/root.txt"
  printf '\xd2\xe5\xf1\xf2\n' > "$tmpdir/input/nested/child.txt"

  "$SCRIPT" "$tmpdir/input" WINDOWS-1251 UTF-8 >/dev/null

  assert_eq "Привет" "$(LC_ALL=C.UTF-8 sed -n '1p' "$tmpdir/input/root.txt")" "root file recoded"
  assert_eq "Тест" "$(LC_ALL=C.UTF-8 sed -n '1p' "$tmpdir/input/nested/child.txt")" "nested file recoded"
  pass "recodes text files recursively"
}

test_skips_binary_files() {
  mkdir -p "$tmpdir/binary"
  printf '\x00\xff\x00\x01binary' > "$tmpdir/binary/blob.bin"

  before="$(LC_ALL=C od -An -tx1 "$tmpdir/binary/blob.bin" | tr -d ' \n')"
  "$SCRIPT" "$tmpdir/binary" WINDOWS-1251 UTF-8 >/dev/null
  after="$(LC_ALL=C od -An -tx1 "$tmpdir/binary/blob.bin" | tr -d ' \n')"

  assert_eq "$before" "$after" "binary file unchanged"
  pass "skips binary files"
}

test_rejects_missing_directory() {
  if "$SCRIPT" "$tmpdir/missing" WINDOWS-1251 UTF-8 >/dev/null 2>&1; then
    fail "rejects missing directory"
  fi

  pass "rejects missing directory"
}

test_recodes_text_files_recursively
test_skips_binary_files
test_rejects_missing_directory
