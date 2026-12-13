# HANDOFF — T8 sandbox E2E 検証 / 001-release-automation (2026-12-13)

Branch/worktree: t3/automate-release-work（PR #2、draft）
Last verify: `scripts/tests/run.sh && actionlint` → green（passed: 48, failed: 0。actionlint は警告0）
Stopped by: 外部に公開される操作の前（plan.md Stop conditions）。GitHub App、secret、sandbox リポジトリの作成は所有者だけが行える

## Goal
T8：sandbox で版番号の決定、冪等性、同時実行、必須チェック、監査を確かめる。T9：本番の設定と v1.0.0 の作成。

## Decisions
- secret 名を `RELEASE_APP_CLIENT_ID` にした — 理由：create-github-app-token v3 で `app-id` が非推奨になったため
- ラベル `autorelease: *` を所有者が先に作る — 理由：App に Issues 権限を付けない（spec の Constraints）
- v1.0.0 は実装PRとは別に、`gh release create` で作る — 理由：`e3061a9` を指す必要があるため

## Done
- T1〜T7（PR #2）。スクリプト3本とテスト、workflow 3本、release-please の設定、README、docs/release-setup.md
- adversarial review（別セッション・別モデル）の blocker 1件、warning 4件、nit 6件を修正し、再レビューで APPROVE（risk: medium → one_human）。残る warning は T8・T9 が未実施である点だけ

## Next（順序付き）
1. 所有者が docs/release-setup.md の手順1〜3を行い、結果を implementation_notes.md の「sandbox 検証結果」に書く
2. 所有者が手順4〜6を行う。実装PR を merge し、v1.0.0 を作る（T9）

## Open questions / Risks
- release-please が、contents / pull-requests 権限だけでラベルを付けられるか未確認。sandbox で権限エラーになったら止め、spec 承認者に相談する
- 手順3-9の「Release 作成前にキャンセル」は、タイミングを合わせにくい。再現できなければ、release-please の冪等性（ラベルで状態を管理する）に頼ると記録する

## Key files & commands（実行・テスト方法）
- `docs/release-setup.md` — 所有者の手順と、sandbox の検証表
- `.github/workflows/{pr-checks,release-please,release-audit}.yml`
- `release-please-config.json`、`.release-please-manifest.json`
- Verify: `scripts/tests/run.sh && actionlint`

## Notes for the next agent
- この HANDOFF は harness-learn-and-ops が読んだ後に削除する（README の共有ファイル表）
- 本番の main には現在 branch protection が無く、merge 方式は3種類とも有効
- 実装の判断と調べた事実は implementation_notes.md にある

> 再開する側へ: 不明点や誤りに見える箇所は、変更する前に質問すること。
