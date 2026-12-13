# Plan: 001-release-automation
Spec: ./spec.md

## Approach
- このリポジトリには CI が無く、沿える既存パターンは `scripts/run-evals.sh` だけ（bash、`set -euo pipefail`、リポジトリのルートを自分で解決する）。検査ロジックは同じ書き方の bash スクリプトとして `scripts/` に置く。workflow はスクリプトを呼ぶだけの薄い層にする。手元でも CI と同じ検査を実行できるようにするため。
- release-please は `release-type: simple` で動かす。`.claude-plugin/marketplace.json` の `$.metadata.version` は `extra-files` の JSON 更新（`jsonpath`）で書き換える。manifest の初期値は `1.0.0`、`bootstrap-sha` は `e3061a9889a7e243833a75c5925623d6d7362402` とする。
- changelog の節は `feat` と `fix` だけを表示し、`docs` `test` `chore` `ci` `refactor` は `hidden` にする。リリース対象を判定する型と、release notes に載る型を一致させるため。
- リリースPRの作成者は GitHub App とする。トークンは `actions/create-github-app-token` で取得する。secret 名は `RELEASE_APP_CLIENT_ID` と `RELEASE_APP_PRIVATE_KEY`（2026-12-13 変更：create-github-app-token v3 で `app-id` が非推奨になり `client-id` を使うため）。workflow には `concurrency: release-please`（`cancel-in-progress: false`）を付け、同時実行を直列にする。
- 必須チェックは4つの job に分ける。job 名は `pr-title`、`manifest`、`skill-frontmatter`、`openai-yaml`。トリガーは `pull_request`（opened / edited / synchronize / reopened）。`edited` を入れるのは、タイトルを直したときに再検査させるため。`pull_request_target` は使わない（fork の PR に secret を渡さない）。
- Observability：日次の `release-audit` workflow を追加する。`v*` tag のうち GitHub Release が無いものを、tag 作成から24時間を過ぎていれば失敗として報告する。失敗の通知は GitHub の標準通知に任せる。
- 外部 action はすべてコミット SHA で固定し、タグ名をコメントで残す。

## Trade-Offs
| 選択 | 採用理由 | 不採用案 | 切り替える条件 |
| --- | --- | --- | --- |
| release-please（`simple` + `extra-files`） | 人間が承認するリリースPRを標準で作る。main へ直接 push しない。JSON の任意パスの version を更新できる | semantic-release＋`@semantic-release/git`（main への直接 push が必要。承認点が無い）、自作スクリプト（冪等性と同時実行の処理を自分で保守することになる） | `extra-files` の jsonpath で `metadata.version` だけを書き換えられない（他のキーの整形が崩れる等）場合は停止して相談 |
| `simple` 型が生成する `CHANGELOG.md` をルートに置くことを許す（`version.txt` は既存時のみ更新され、新規作成されない。implementation_notes 参照） | release-please の既定動作で、無効化の設定を増やさずに済む。 `skills/` の外なので `npx skills add` の配布物に入らない | `skip-changelog` などで生成を抑止する（設定が増える。リポジトリ内で版の履歴を読めなくなる） | 実装時に、`simple` 型が `CHANGELOG.md` 以外のファイルを生成すると分かったら停止して相談 |
| PR タイトル検査を自作スクリプトにする | 依存ゼロで手元でも実行できる。第三者 action に PR タイトルを渡さない | `amannn/action-semantic-pull-request`（設定は少ない。ただし外部依存とトークン権限が増える） | 型の一覧やスコープ規則が増え、正規表現で保守しにくくなったら |
| 検査スクリプトの言語を bash + jq にする | 既存スクリプトと揃う。ubuntu runner に jq が標準である。ローカルの macOS にも jq がある | Node / Python（依存管理のファイルが増える） | YAML の構文解析が必要になったら（今回は `openai.yaml` の存在だけを検査する） |
| `release-audit` を日次で追加する | spec の Observability 条件（tag から24時間以内に Release）を機械的に検出する | 標準の失敗通知だけに頼る（失敗後に再実行を忘れると検出できない） | 3か月間で一度も検出が無く、保守負担のほうが大きいと判断したら削除 |
| 版番号ロジックの E2E 検証を sandbox リポジトリで行う | major / minor / patch / リリース無し / 同時 merge を、本番に余計な版を出さずに確かめられる | 本番で実際の PR を使って確かめる（major の検証で本番に v2.0.0 が出てしまう） | 所有者が sandbox の作成を拒否した場合は、本番では patch と「リリース無し」だけを確かめ、major と minor は未検証のまま spec 承認者の判断を仰ぐ |

## Files Affected
- `scripts/validate-repo.sh` — 新規。サブコマンドは `manifest` / `skill-frontmatter` / `openai-yaml`
- `scripts/check-pr-title.sh` — 新規。引数でタイトルを受け取り、規約違反なら終了コード1を返す
- `scripts/release-audit.sh` — 新規。`gh` で tag と Release を突き合わせる
- `scripts/tests/run.sh`、`scripts/tests/fixtures/**` — 新規。上記3スクリプトのテスト（壊れた manifest などの fixture を使う）
- `.github/workflows/pr-checks.yml` — 新規。必須チェックの4 job
- `.github/workflows/release-please.yml` — 新規。App トークンの取得、release-please の実行、concurrency
- `.github/workflows/release-audit.yml` — 新規。日次（cron）の実行と手動実行
- `release-please-config.json`、`.release-please-manifest.json` — 新規
- `docs/release-setup.md` — 新規。所有者向けの設定手順（App、secret、merge 方式、branch protection、v1.0.0 の作成、sandbox での検証）
- `README.md` — コントリビュート節（PR タイトル規約、版の意味、差し戻し手順、自動化の停止方法）、tag を指定した導入、リポジトリ構成の更新
- `CHANGELOG.md` — release-please が初回のリリースPRで生成する（手では作らない）

## Feature flag
不要。理由：アプリの実行時コードではなく CI の設定だから。spec の Rollback 条件は、workflow の無効化（`gh workflow disable release-please.yml`）で満たす。この手順は README と `docs/release-setup.md` に書く。

## Sequencing
1. 検査スクリプト（validate-repo / check-pr-title / release-audit）とテスト（理由：workflow から呼ぶ前に、手元で真偽を確かめられる単位）
2. pr-checks workflow（理由：1のスクリプトと job 名に依存する。job 名は branch protection の設定値になる）
3. release-please の設定と workflow、release-audit workflow（理由：1と独立。ただし設定手順書に secret 名を書くため、手順書より先に決める）
4. README と `docs/release-setup.md`（理由：2と3の job 名、secret 名、ファイル名を参照する）
5. 実装PRを `ci:` タイトルで作成する（理由：merge してもリリースが起きない型。ここで実装者の作業は止まる）
6. 所有者が sandbox で設定と E2E 検証を行う（理由：本番の設定前に、版番号のロジックと冪等性を確かめる）
7. 所有者が本番の設定を行い、実装PRを merge し、v1.0.0 を作る（理由：v1.0.0 は `e3061a9` を指すため、実装PRの merge とは独立だが、release-audit が動き始める前に作る必要がある）

## Stop conditions / Escalation（問い合わせ先: リポジトリ所有者 53able（spec 承認者）。待機中は変更を進めない）
- 同等の2案で判断できない → 53able に質問し待機
- 同じ原因でテスト3連続失敗 / 修正試行が計5回 → 停止して報告
- spec と矛盾する既存挙動 → 停止して報告
- テスト外環境でのデータ削除・移行の前 → 承認を待つ
- 外部に公開される操作の前は、必ず承認を待つ。対象は、本番リポジトリへの tag と Release の作成、リポジトリ設定の変更、sandbox リポジトリの作成、実装PR の merge
- release-please の `simple` 型が `CHANGELOG.md` 以外のファイルを新規作成すると分かった場合、または `extra-files` で `metadata.version` 以外が変わる場合 → 停止して報告
- 外部 action の最新の安定版を SHA で固定できない（リリースが無い、アーカイブ済み等）→ 停止して報告
- 実装者は GitHub App と secret を作れない。sandbox 検証（Sequencing 6）に入る時点で止まり、`docs/release-setup.md` を所有者に渡して待つ
