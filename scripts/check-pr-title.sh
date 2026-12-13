#!/usr/bin/env bash
# Usage: scripts/check-pr-title.sh "<PR title>"
# PR タイトルが Conventional Commits 形式で、許可した型かを検査する。版番号はこの型で決まる（README「コントリビュート」）。
# 終了コード: 0=合格, 1=不合格
set -euo pipefail
title="${1-}"
types='feat|fix|docs|test|chore|ci|refactor'
if printf '%s' "$title" | grep -qE "^(${types})(\([a-z0-9._/-]+\))?!?: [^[:space:]]"; then
  echo "ok: $title"
  exit 0
fi
cat >&2 <<MSG
error: PR タイトルが規約に合いません: "$title"
  形式: <type>[(scope)][!]: <summary>   例: feat(spec-interviewer): Ask about data scope
  type: ${types//|/, }
  リリース: feat=minor, fix=patch, ! または本文の BREAKING CHANGE:=major, それ以外はリリースしない
MSG
exit 1
