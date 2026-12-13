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
  # 構造を先に検査する。jq の失敗を process substitution に渡すと終了コードが失われ、黙って合格してしまうため
  if ! jq -e '(.plugins | type) == "array" and (.plugins | length) > 0
              and all(.plugins[]; (.source | type) == "string"
                                  and ((.skills // []) | type) == "array"
                                  and all((.skills // [])[]; type == "string"))' "$m" >/dev/null 2>&1; then
    err ".claude-plugin/marketplace.json の plugins が空でない配列ではないか、source / skills の型が不正です"
    return
  fi
  local list src skill dir
  list="$(jq -r '.plugins[] | .source as $s | (.skills // [])[] | [$s, .] | @tsv' "$m")" \
    || { err "marketplace.json のスキル一覧を読めません"; return; }
  while IFS=$'\t' read -r src skill; do
    [ -n "$skill" ] || continue
    dir="$root/${src#./}/${skill#./}"
    [ -d "$dir" ] || err "marketplace.json が列挙した $skill（plugin source: $src）のディレクトリがありません"
  done <<< "$list"
}

# SKILL.md 先頭の --- で囲まれた frontmatter に、空でない name と description があること
check_skill_frontmatter() {
  local f fm key n=0
  for f in "$root"/skills/*/SKILL.md; do
    [ -e "$f" ] || continue
    n=$((n+1))
    # CRLF でも判定できるよう行末の \r を除く。awk にファイルを直接読ませるのは、
    # パイプの途中で awk が抜けると pipefail 下で SIGPIPE が失敗扱いになるため
    if [ "$(awk '{sub(/\r$/, ""); print; exit}' "$f")" != "---" ]; then
      err "${f#$root/}: 1行目が --- ではありません（frontmatter がありません）"; continue
    fi
    if ! awk '{sub(/\r$/, "")} NR>1 && /^---$/{found=1; exit} END{exit !found}' "$f"; then
      err "${f#$root/}: frontmatter を閉じる --- がありません"; continue
    fi
    fm="$(awk '{sub(/\r$/, "")} NR==1{next} /^---$/{exit} {print}' "$f")"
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
