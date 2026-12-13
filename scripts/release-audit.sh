#!/usr/bin/env bash
# Usage: scripts/release-audit.sh [--repo OWNER/NAME] [--input FILE] [--now ISO8601]
# vX.Y.Z の tag のうち、作成から24時間を過ぎても GitHub Release が無いものを報告する（spec 001 Observability）。
# tag の作成時刻は、注釈付き tag なら tagger の日時、軽量 tag なら指すコミットの committedDate で近似する。
# --input は gh api graphql の応答 JSON を渡すテスト用。
# 終了コード: 0=欠落なし, 1=欠落あり, 2=使い方の誤り・取得件数の上限超過
set -euo pipefail
repo="${GITHUB_REPOSITORY:-}"; input=""; now=""
while [ $# -gt 0 ]; do
  case "$1" in
    --repo) repo="$2"; shift 2 ;;
    --input) input="$2"; shift 2 ;;
    --now) now="$2"; shift 2 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done
if [ -n "$input" ]; then
  data="$(cat "$input")"
else
  [ -n "$repo" ] || { echo "--repo か GITHUB_REPOSITORY が必要です" >&2; exit 2; }
  data="$(gh api graphql -F owner="${repo%%/*}" -F name="${repo#*/}" -f query='
    query($owner: String!, $name: String!) {
      repository(owner: $owner, name: $name) {
        refs(refPrefix: "refs/tags/", first: 100, orderBy: {field: TAG_COMMIT_DATE, direction: DESC}) {
          totalCount
          nodes { name target { __typename ... on Commit { committedDate } ... on Tag { tagger { date } } } }
        }
        releases(first: 100) { totalCount nodes { tagName } }
      }
    }')"
fi
now_epoch="$(jq -rn --arg n "${now:-$(date -u +%Y-%m-%dT%H:%M:%SZ)}" '$n | fromdateiso8601')"
for kind in refs releases; do
  total="$(printf '%s' "$data" | jq -r ".data.repository.${kind}.totalCount")"
  if [ "$total" -gt 100 ]; then
    echo "error: ${kind} が ${total} 件あり、1回の取得上限（100件）を超えています。スクリプトにページングを追加してください" >&2
    exit 2
  fi
done
missing="$(printf '%s' "$data" | jq -r --argjson now "$now_epoch" '
  .data.repository as $r
  | ([$r.releases.nodes[].tagName]) as $released
  | $r.refs.nodes[]
  | select(.name | test("^v[0-9]+\\.[0-9]+\\.[0-9]+$"))
  | select(.name as $n | $released | index($n) | not)
  | (if .target.__typename == "Tag" then .target.tagger.date else .target.committedDate end) as $at
  | select(($now - ($at | fromdateiso8601)) > 86400)
  | "\(.name)\t\($at)"')"
if [ -n "$missing" ]; then
  echo "error: 作成から24時間を過ぎても GitHub Release が無い tag があります（release-please workflow の再実行で作成されます）:" >&2
  printf '%s\n' "$missing" | sed 's/^/  /' >&2
  exit 1
fi
echo "ok: Release の無い vX.Y.Z tag（24時間超）はありません"
