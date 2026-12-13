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
2026-12-13、非公開の検証用リポジトリで実施。以下の番号は設定手順書の検証表に対応する。PR 番号はすべて sandbox 内のもの。検証対象は effacaf で、sandbox の起点だけを同コミットに変更した。

| # | 結果 | 証跡 |
| --- | --- | --- |
| 1 | 合格 | feat #1 の push から18秒以内に #2 が 1.1.0 を提示。metadata.version も一致（run 49086855513） |
| 2 | 合格 | docs #3 後も 1.1.0 のまま。CHANGELOG の内容も同一（49086955622） |
| 3 | 合格 | #4 と #5 を9秒差でマージ。#2 に両方の修正が載った（49086997507、49087011902） |
| 4 | 合格 | App が作った #2 で4件成功。事前にラベルを作り、Contents と Pull requests の書き込み権限で運用できた |
| 5 | 合格 | #2 の push から7秒で v1.1.0 を公開。タグの metadata.version は 1.1.0。本文に #1、#4、#5 を確認（49087066751） |
| 6 | 合格 | docs #8 だけではリリース対象なしと判定（49087126203） |
| 7 | 合格 | fix #9 で #10 が 1.1.1 を提示し、マージ後に v1.1.1 を公開。タグの版番号も一致（49087221101） |
| 8 | 合格 | feat! #11 で #12 が 2.0.0 を提示。タグでも版番号が一致（49087245354） |
| 9 | 合格（障害を模擬） | #12 は公開後にキャンセルされ、再実行後も v2.0.0 は1件（49087307239）。#14 は鍵を外して停止し、マージ先 8e42308 に v2.0.1 のタグだけを作成。鍵を戻して同じ run 49087486350 を再実行し、既存タグの SHA が変わらず Release が1件だけ作成された |
| 10 | 合格 | 秘密鍵を外して手動実行すると、未設定の secret 名を示して失敗（49087450689）。タグの追加なし。検証後に鍵を復元 |
| 11 | 合格 | #6 は pr-title、#7 は manifest だけ失敗。両方とも main の必須チェックで、管理者にも適用。両 PR は未マージで閉じた |
| 12 | 合格 | 監査がテスト用の軽量タグ v0.0.1 を名指しして失敗（49087359009）。検証後にこの一時タグだけを除去し、再実行成功（49087406481） |
