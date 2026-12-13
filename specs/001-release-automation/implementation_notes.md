# Implementation notes: 001-release-automation

- release-please の `simple` 型は `CHANGELOG.md` を作る。`version.txt` は既存ファイルがある場合だけ更新し、新しくは作らない（v17.12.0 の `src/strategies/simple.ts`、`createIfMissing: false`）。そのため、ルートに増えるファイルは `CHANGELOG.md` だけになる。
- `extra-files` の JSON 更新（GenericJson）は、JSON を解析して書き戻す。インデントは元のファイルから引き継ぐ（`jsonStringify(data, content)`）。書き換えるのは jsonpath に一致した値の版番号部分だけ。
- secret 名を plan の `RELEASE_APP_ID` から `RELEASE_APP_CLIENT_ID` に変えた。create-github-app-token v3.4.0 では `app-id` が非推奨になり、`client-id` を使うため。plan.md と tasks.md も合わせて直した。
- release-please は、リリースPRに `autorelease: pending` / `autorelease: tagged` のラベルを付ける。ラベルが無ければ作ろうとする。リポジトリのラベル作成に Issues 権限が要るかは確認できていない。App の権限は spec どおり contents / pull-requests だけにし、ラベルは所有者が先に作る手順にした（docs/release-setup.md 手順2-4）。sandbox で権限エラーが出たら止め、spec 承認者に相談する。
- 外部 action は、2026-12-13 時点の最新リリースのコミット SHA で固定した：checkout v7.0.1、create-github-app-token v3.4.0、release-please-action v5.0.2。
- release-audit は、軽量 tag の作成時刻を、指しているコミットの committedDate で近似する。release-please は merge コミットに tag を打つので、差はほとんど出ない。ただし古いコミットに後から手で tag を打つと、作成直後でも欠落として検出される（v1.0.0 は Release と同時に作るので問題にならない）。
- release-audit は tag と Release をそれぞれ100件まで取得する。100件を超えたら黙って見逃さず、終了コード2で失敗する。
- release-please-config.json は、release-please v17.12.0 のスキーマで ajv の検査に合格した。ただし、このスキーマは packages 配下の未知のキーを拒否しない。そのため、キー名はスキーマのキー一覧と一つずつ照合した。
- 本番の main は現在、branch protection が無い。merge は merge commit / squash / rebase のすべてが有効になっている（2026-12-13 に `gh api` で確認）。

## sandbox 検証結果
（T8 で所有者が記入）
