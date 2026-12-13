#!/usr/bin/env bash
# Usage: scripts/validate-repo.sh <manifest|skill-frontmatter|openai-yaml> [--root DIR]
# 配布物の静的検査。CI の必須チェック（.github/workflows/pr-checks.yml）と手元の両方で使う。
# 終了コード: 0=合格, 1=不合格, 2=使い方の誤り
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cmd="${1:-}"; shift || true
while [ $# -gt 0 ]; do
  case "$1" in
    --root) root="$(cd "${2:?--root needs a directory}" && pwd)"; shift 2 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done
errors=0
err() { echo "error: $*" >&2; errors=$((errors+1)); }

check_manifest() {
  local m="$root/.claude-plugin/marketplace.json"
  [ -f "$m" ] || { err "$m がありません"; return; }
  if ! jq empty "$m" 2>/dev/null; then
    err ".claude-plugin/marketplace.json は JSON として解析できません: $(jq empty "$m" 2>&1 | head -1)"
    return
  fi
  jq -e '.metadata.version | type == "string"' "$m" >/dev/null \
    || err ".claude-plugin/marketplace.json に文字列の metadata.version がありません"
  local src skill dir
  while IFS=$'\t' read -r src skill; do
    dir="$root/${src#./}/${skill#./}"
    [ -d "$dir" ] || err "marketplace.json が列挙した $skill（plugin source: $src）のディレクトリがありません"
  done < <(jq -r '.plugins[] | .source as $s | (.skills // [])[] | [$s, .] | @tsv' "$m")
}

# SKILL.md 先頭の --- で囲まれた frontmatter に、空でない name と description があること
check_skill_frontmatter() {
  local f fm key n=0
  for f in "$root"/skills/*/SKILL.md; do
    [ -e "$f" ] || continue
    n=$((n+1))
    if [ "$(head -1 "$f")" != "---" ]; then
      err "${f#$root/}: 1行目が --- ではありません（frontmatter がありません）"; continue
    fi
    fm="$(awk 'NR==1{next} /^---$/{exit} {print}' "$f")"
    for key in name description; do
      printf '%s\n' "$fm" | grep -qE "^${key}:[[:space:]]*[^[:space:]]" \
        || err "${f#$root/}: frontmatter に空でない ${key} がありません"
    done
  done
  [ "$n" -gt 0 ] || err "skills/*/SKILL.md が1つもありません"
}

check_openai_yaml() {
  local d n=0
  for d in "$root"/skills/*/; do
    [ -d "$d" ] || continue
    n=$((n+1))
    [ -f "$d/agents/openai.yaml" ] || err "${d#$root/}agents/openai.yaml がありません"
  done
  [ "$n" -gt 0 ] || err "skills/ にスキルが1つもありません"
}

case "$cmd" in
  manifest) check_manifest ;;
  skill-frontmatter) check_skill_frontmatter ;;
  openai-yaml) check_openai_yaml ;;
  *) echo "usage: $0 <manifest|skill-frontmatter|openai-yaml> [--root DIR]" >&2; exit 2 ;;
esac
if [ "$errors" -gt 0 ]; then echo "$cmd: ${errors} 件の問題" >&2; exit 1; fi
echo "$cmd: ok"
