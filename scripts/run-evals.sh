#!/usr/bin/env bash
# Usage: scripts/run-evals.sh <skill-name> [extra args for `claude plugin eval`]
# evals/ は配布物に含めないため、一時ディレクトリでスキルとテストケースを組み合わせて実行する。
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
name="${1:?skill name required}"; shift || true
[ -d "$root/skills/$name" ] || { echo "no such skill: $name" >&2; exit 1; }
work="$(mktemp -d)"
cp -R "$root/skills/$name/." "$work/"
cp -R "$root/evals/$name" "$work/evals"
cd "$work"
echo "running in $work"
claude plugin eval . --allow-tools Write,Edit,Bash --scaffold "$@"
