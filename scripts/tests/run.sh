#!/usr/bin/env bash
# Usage: scripts/tests/run.sh [suite ...]   suites: validate-repo check-pr-title release-audit（省略時は全部）
# scripts/ 配下の検査スクリプトのテスト。CI の必須チェックと release-audit が誤判定しないことを確かめる。
set -uo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
fx="$root/scripts/tests/fixtures"
pass=0; fail=0

# expect <want-exit-code> <label> <command...>
expect() {
  local want="$1" label="$2"; shift 2
  local out code
  out="$("$@" 2>&1)"; code=$?
  if [ "$code" -eq "$want" ]; then
    pass=$((pass+1))
  else
    fail=$((fail+1))
    printf 'FAIL %s\n  command: %s\n  want exit %s, got %s\n  output: %s\n' "$label" "$*" "$want" "$code" "$out"
  fi
}

# expect_no_output <substring> <label> <command...>  出力に substring を含まないこと
expect_no_output() {
  local want="$1" label="$2"; shift 2
  local out
  out="$("$@" 2>&1)"
  if printf '%s' "$out" | grep -qF -- "$want"; then
    fail=$((fail+1))
    printf 'FAIL %s\n  command: %s\n  want output NOT containing: %s\n  output: %s\n' "$label" "$*" "$want" "$out"
  else
    pass=$((pass+1))
  fi
}

# expect_output <substring> <label> <command...>  終了コードは問わず、出力に substring を含むこと
expect_output() {
  local want="$1" label="$2"; shift 2
  local out
  out="$("$@" 2>&1)"
  if printf '%s' "$out" | grep -qF -- "$want"; then
    pass=$((pass+1))
  else
    fail=$((fail+1))
    printf 'FAIL %s\n  command: %s\n  want output containing: %s\n  output: %s\n' "$label" "$*" "$want" "$out"
  fi
}

suite_validate_repo() {
  local v="$root/scripts/validate-repo.sh" d="$fx/validate-repo"
  # 現行リポジトリは必須チェックを通らなければならない（通らないと全 PR が merge できなくなる）
  for c in manifest skill-frontmatter openai-yaml; do
    expect 0 "repo passes $c" "$v" "$c"
    expect 0 "fixture valid passes $c" "$v" "$c" --root "$d/valid"
  done
  # 壊れた配布物を merge させないこと（spec: marketplace.json を壊す PR は merge できない）
  expect 1 "broken JSON fails manifest" "$v" manifest --root "$d/broken-json"
  # plugins が無い・null のとき、jq の失敗を握りつぶして合格させない
  expect 1 "manifest without plugins fails" "$v" manifest --root "$d/no-plugins"
  expect 1 "listed but missing skill dir fails manifest" "$v" manifest --root "$d/missing-skill-dir"
  expect_output "skills/ghost" "missing dir is named in output" "$v" manifest --root "$d/missing-skill-dir"
  expect 1 "SKILL.md without name fails" "$v" skill-frontmatter --root "$d/no-name"
  expect 1 "SKILL.md without description fails" "$v" skill-frontmatter --root "$d/no-description"
  expect_output "description" "missing key is named in output" "$v" skill-frontmatter --root "$d/no-description"
  # 閉じ --- が無いと本文の name: を frontmatter と誤認しうる
  expect 1 "unclosed frontmatter fails" "$v" skill-frontmatter --root "$d/unclosed-frontmatter"
  # Windows で編集された CRLF の SKILL.md を誤って不合格にしない
  expect 0 "CRLF frontmatter passes" "$v" skill-frontmatter --root "$d/crlf"
  # 大きな SKILL.md でも、早期終了した awk の SIGPIPE で誤って不合格にしない（pipefail 下で起きた）
  local big; big="$(mktemp -d)"; cp -R "$d/valid/." "$big/"
  { printf -- '---\nname: alpha\ndescription: Alpha skill.\n---\n'; for _ in $(seq 1 20000); do echo 'filler line to exceed the pipe buffer'; done; } > "$big/skills/alpha/SKILL.md"
  expect 0 "large SKILL.md passes" "$v" skill-frontmatter --root "$big"
  mkdir -p "$big/skills/beta/agents"
  touch "$big/skills/beta/agents/openai.yaml"
  expect 1 "missing SKILL.md among valid skills fails" "$v" skill-frontmatter --root "$big"
  local value
  for value in '# TODO' '""' "''" '>' '|-' 'null' '"   "'; do
    printf -- '---\nname: beta\ndescription: %s\n---\n' "$value" > "$big/skills/beta/SKILL.md"
    expect 1 "empty description ($value) fails" "$v" skill-frontmatter --root "$big"
  done
  printf -- '---\nname: beta\ndescription: >\n  A folded description.\n---\n' > "$big/skills/beta/SKILL.md"
  expect 0 "nonempty folded description passes" "$v" skill-frontmatter --root "$big"
  cat "$d/valid/.claude-plugin/marketplace.json" >> "$big/.claude-plugin/marketplace.json"
  expect 1 "two JSON documents fail manifest" "$v" manifest --root "$big"
  rm -rf "$big"
  expect 1 "skill without agents/openai.yaml fails" "$v" openai-yaml --root "$d/no-openai-yaml"
  expect 2 "unknown subcommand is a usage error" "$v" nope
}

suite_check_pr_title() {
  local c="$root/scripts/check-pr-title.sh"
  # 版番号は PR タイトルの型で決まるため、規約外のタイトルを通すとリリースから漏れる
  for t in 'feat: x' 'fix(spec-interviewer): x' 'feat!: x' 'chore(main): release 1.1.0' 'docs: x' 'test: x' 'ci: x' 'refactor: x' 'fix!: drop old section'; do
    expect 0 "accepts '$t'" "$c" "$t"
  done
  # ! は major を意味する。リリースしない型に付くと意図しない major になるので拒否する
  for t in 'Add x' 'feature: x' 'feat:x' 'feat: ' 'feat(): x' 'build: x' 'Feat: x' '' 'docs!: x' 'ci!: x' 'chore(main)!: x'; do
    expect 1 "rejects '$t'" "$c" "$t"
  done
  expect_output "feat" "rejection lists allowed types" "$c" 'Add x'
}

suite_release_audit() {
  local a="$root/scripts/release-audit.sh" d="$fx/release-audit" now=2026-12-13T12:00:00Z
  # spec Observability: tag から24時間以内に Release が無ければ検出する
  expect 1 "old tag without Release fails" "$a" --input "$d/missing-old.json" --now "$now"
  expect_output "v1.1.0" "missing tag is named" "$a" --input "$d/missing-old.json" --now "$now"
  expect_no_output "v1.2.0" "tag younger than 20h is not reported" "$a" --input "$d/missing-old.json" --now "$now"
  expect_no_output "v1.0.0" "released tag is not reported" "$a" --input "$d/missing-old.json" --now "$now"
  # 注釈付き tag の日時は UTC に正規化されず offset 付きで返る。異常終了せず UTC に直して比較する
  # v2.0.0 = 2026-12-12T11:00Z（25時間前）→ 報告。v2.1.0 = 2026-12-13T07:00Z（5時間前）→ 報告しない
  expect 1 "offset dates are compared in UTC" "$a" --input "$d/offset-dates.json" --now "$now"
  expect_output "v2.0.0" "old offset-dated tag is reported" "$a" --input "$d/offset-dates.json" --now "$now"
  expect_no_output "v2.1.0" "recent offset-dated tag is not reported" "$a" --input "$d/offset-dates.json" --now "$now"
  expect 0 "just before 20h passes" "$a" --input "$d/all-ok.json" --now 2026-12-14T01:59:59Z
  expect 1 "warn at 20h before the 24h deadline" "$a" --input "$d/all-ok.json" --now 2026-12-14T02:00:00Z
  # 20時間未満（v1.2.0, 6時間前）はまだ作成途中とみなし失敗させない
  expect 0 "recent tag and released tag pass" "$a" --input "$d/all-ok.json" --now "$now"
  # 100件を超えると1回の問い合わせで取り切れない。黙って見逃さず失敗させる
  expect 2 "more than 100 tags is an explicit error" "$a" --input "$d/too-many.json" --now "$now"
}

suites=("$@"); [ ${#suites[@]} -eq 0 ] && suites=(validate-repo check-pr-title release-audit)
for s in "${suites[@]}"; do
  case "$s" in
    validate-repo) suite_validate_repo ;;
    check-pr-title) suite_check_pr_title ;;
    release-audit) suite_release_audit ;;
    *) echo "unknown suite: $s" >&2; exit 2 ;;
  esac
done
echo "passed: $pass, failed: $fail"
[ "$fail" -eq 0 ]
