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
  expect 1 "listed but missing skill dir fails manifest" "$v" manifest --root "$d/missing-skill-dir"
  expect_output "skills/ghost" "missing dir is named in output" "$v" manifest --root "$d/missing-skill-dir"
  expect 1 "SKILL.md without name fails" "$v" skill-frontmatter --root "$d/no-name"
  expect 1 "SKILL.md without description fails" "$v" skill-frontmatter --root "$d/no-description"
  expect_output "description" "missing key is named in output" "$v" skill-frontmatter --root "$d/no-description"
  expect 1 "skill without agents/openai.yaml fails" "$v" openai-yaml --root "$d/no-openai-yaml"
  expect 2 "unknown subcommand is a usage error" "$v" nope
}

suite_check_pr_title() {
  local c="$root/scripts/check-pr-title.sh"
  # 版番号は PR タイトルの型で決まるため、規約外のタイトルを通すとリリースから漏れる
  for t in 'feat: x' 'fix(spec-interviewer): x' 'feat!: x' 'chore(main): release 1.1.0' 'docs: x' 'test: x' 'ci: x' 'refactor: x' 'fix!: drop old section'; do
    expect 0 "accepts '$t'" "$c" "$t"
  done
  for t in 'Add x' 'feature: x' 'feat:x' 'feat: ' 'feat(): x' 'build: x' 'Feat: x' ''; do
    expect 1 "rejects '$t'" "$c" "$t"
  done
  expect_output "feat" "rejection lists allowed types" "$c" 'Add x'
}

suite_release_audit() {
  local a="$root/scripts/release-audit.sh" d="$fx/release-audit" now=2026-12-13T12:00:00Z
  # spec Observability: tag から24時間以内に Release が無ければ検出する
  expect 1 "old tag without Release fails" "$a" --input "$d/missing-old.json" --now "$now"
  expect_output "v1.1.0" "missing tag is named" "$a" --input "$d/missing-old.json" --now "$now"
  # 24時間以内（v1.2.0, 6時間前）はまだ作成途中とみなし失敗させない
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
