# Tasks: 001-release-automation
Execution mode: single-session（既定）。T1〜T7 は合計10ファイル程度の小さな diff で、タスク間で job 名・secret 名・スクリプト名を共有するため、1セッションで続けて実装する。T8・T9 は人間（所有者）が行う。

## T1: リポジトリ構造の検査スクリプトを作る
- [x] Status
- Done when: `scripts/tests/run.sh validate-repo` が終了コード0で終わる。このテストは、現行リポジトリでは3サブコマンドがすべて成功し、次の fixture ではそれぞれ対応するサブコマンドが終了コード1で失敗することを確かめる（壊れた JSON、存在しないスキルの列挙、`name` の無い SKILL.md、`description` の無い SKILL.md、`agents/openai.yaml` の無いスキル）
- Depends on: none
- Files: `scripts/validate-repo.sh`, `scripts/tests/run.sh`, `scripts/tests/fixtures/validate-repo/**`
- Verify: `scripts/tests/run.sh validate-repo && scripts/validate-repo.sh manifest && scripts/validate-repo.sh skill-frontmatter && scripts/validate-repo.sh openai-yaml`

## T2: PR タイトルの検査スクリプトを作る
- [x] Status
- Done when: `scripts/tests/run.sh check-pr-title` が終了コード0で終わる。このテストは、`feat: x`、`fix(spec-interviewer): x`、`feat!: x`、`chore(main): release 1.1.0`、`docs: x` が成功し、`Add x`、`feature: x`、`feat:x`、`feat: ` が失敗することを確かめる
- Depends on: none
- Files: `scripts/check-pr-title.sh`, `scripts/tests/run.sh`, `scripts/tests/fixtures/check-pr-title/**`
- Verify: `scripts/tests/run.sh check-pr-title`

## T3: Release 欠落の監査スクリプトを作る
- [x] Status
- Done when: `scripts/tests/run.sh release-audit` が終了コード0で終わる。このテストは `gh` の出力を fixture に差し替え、次を確かめる：作成から20時間以上経ち、Release の無い tag があれば終了コード1になり、その tag 名を出力する。20時間未満のものと、Release のあるものは成功する
- Depends on: none
- Files: `scripts/release-audit.sh`, `scripts/tests/run.sh`, `scripts/tests/fixtures/release-audit/**`
- Verify: `scripts/tests/run.sh release-audit`

## T4: PR 検査の workflow を作る
- [x] Status
- Done when: `actionlint .github/workflows/pr-checks.yml` が警告0で終わり、job 名 `pr-title` `manifest` `skill-frontmatter` `openai-yaml` がそれぞれ T1/T2 のスクリプトを呼ぶ
- Depends on: T1, T2
- Files: `.github/workflows/pr-checks.yml`
- Verify: `actionlint .github/workflows/pr-checks.yml && grep -cE '^  (pr-title|manifest|skill-frontmatter|openai-yaml):' .github/workflows/pr-checks.yml`（出力 4）

## T5: release-please の設定と workflow を作る
- [x] Status
- Done when: `actionlint .github/workflows/release-please.yml` が警告0で終わり、`jq` で次を確かめられる：設定の `release-type` が `simple`、`bootstrap-sha` が `e3061a9889a7e243833a75c5925623d6d7362402`、`extra-files` が `.claude-plugin/marketplace.json` の `$.metadata.version` を指す。manifest の `.` は `1.0.0`
- Depends on: none
- Files: `release-please-config.json`, `.release-please-manifest.json`, `.github/workflows/release-please.yml`
- Verify: `actionlint .github/workflows/release-please.yml && jq -e '.packages["."]["release-type"]=="simple" and .["bootstrap-sha"]=="e3061a9889a7e243833a75c5925623d6d7362402"' release-please-config.json && jq -e '.["."]=="1.0.0"' .release-please-manifest.json`

## T6: 監査の定期 workflow を作る
- [x] Status
- Done when: `actionlint .github/workflows/release-audit.yml` が警告0で終わり、トリガーが `schedule`（毎時17分）と `workflow_dispatch` の2つである
- Depends on: T3
- Files: `.github/workflows/release-audit.yml`
- Verify: `actionlint .github/workflows/release-audit.yml`

## T7: README と所有者向け設定手順書を書く
- [x] Status
- Done when: README に、コントリビュート節（型の一覧と版の意味、差し戻し手順、`gh workflow disable` による停止方法）と、3経路の tag 指定の導入コマンド（`vX.Y.Z` 形式）がある。かつ `docs/release-setup.md` に、App の権限、secret 名2つ、squash のみの設定、必須チェック名4つ、v1.0.0 の作成コマンド、sandbox での検証手順（T8 の各項目）がある
- Depends on: T4, T5, T6
- Files: `README.md`, `docs/release-setup.md`
- Verify: `grep -c '@vX.Y.Z\|--ref vX.Y.Z' README.md`（3以上）、`grep -cE 'RELEASE_APP_CLIENT_ID|RELEASE_APP_PRIVATE_KEY|pr-title|skill-frontmatter|openai-yaml' docs/release-setup.md`（5以上）

## T8: sandbox で E2E 検証する（所有者。実装者はここで止まる）
- [ ] Status
- Done when: sandbox リポジトリで次をすべて確認し、結果を `implementation_notes.md` に記録している
  - `feat:` の merge から5分以内に、minor を上げたリリースPRが作られる
  - `fix:` だけなら patch、`feat!:` なら major が上がる
  - `docs:` だけならリリースPRに変化が無い
  - 2本を続けて merge しても、リリースPRは1本のままである
  - リリースPRの merge から10分以内に、tag と Release が1つずつ作られ、tag 時点の `metadata.version` が一致する
  - Release 作成ステップを失敗させてから再実行すると、重複せずに Release が作られる
  - App の secret を外すと、トークン取得失敗で workflow が止まる
  - 規約違反のタイトルと、壊れた manifest では、必須チェックが失敗する
  - リリースPRでも必須チェックが起動する
  - 作成から20時間以上経ち、Release の無い tag があると、監査が失敗する
- Depends on: T7
- Files: `specs/001-release-automation/implementation_notes.md`
- Verify: 手動（`docs/release-setup.md` の sandbox 検証手順）

## T9: 本番で設定し v1.0.0 を作る（所有者）
- [ ] Status
- Done when: `gh release view v1.0.0 --json tagName,targetCommitish` が `e3061a9` を指す Release を返す。かつ `gh api repos/53able/agentic-delivery-skills/branches/main/protection` に必須チェック4つが含まれる
- Depends on: T8
- Files: なし（リポジトリ設定、tag、Release）
- Verify: 上記の `gh` コマンド。導入後に最初の `feat:` / `fix:` が merge されたとき、リリースPRが作られ、その release notes に `e3061a9` 以前の PR が含まれないことを確認する

## Parallel streams
使わない。T1〜T3 は独立だが、それぞれ小さく、`scripts/tests/run.sh` を共有するため。
