# リリース自動化の設定手順（リポジトリ所有者向け）

リリース自動化（[specs/001-release-automation](../specs/001-release-automation/spec.md)）を動かすには、リポジトリ所有者が設定を行う必要があります。この手順書は、sandbox での検証（1〜3）と、本番での設定（4〜6）の順に書いています。

使う名前の一覧：

| 種類 | 名前 |
| --- | --- |
| secret | `RELEASE_APP_CLIENT_ID`、`RELEASE_APP_PRIVATE_KEY` |
| 必須チェック（job 名） | `pr-title`、`manifest`、`skill-frontmatter`、`openai-yaml` |
| workflow | `pr-checks.yml`、`release-please.yml`、`release-audit.yml` |
| release-please が使うラベル | `autorelease: pending`、`autorelease: tagged` |

## 1. GitHub App を作る

1. Settings → Developer settings → GitHub Apps → New GitHub App を開く。
2. 名前は任意（例：`agentic-delivery-release`）。Webhook は Active を外す。
3. Repository permissions は次の2つだけを付け、ほかは No access のままにする。
   - Contents: Read and write
   - Pull requests: Read and write
4. 「Where can this GitHub App be installed?」は Only on this account にする。
5. 作成後、Client ID を控え、Private key を生成して `.pem` を保存する。
6. Install App から、対象リポジトリ（sandbox と本番）だけにインストールする。

## 2. sandbox リポジトリで設定する

1. 本番を fork せずに、private の空リポジトリを作る。このブランチの内容を push し、既定ブランチを `main` にする。
2. `.release-please-manifest.json` の値と、`release-please-config.json` の `bootstrap-sha` を、sandbox の先頭コミットに合わせる。
3. secret を登録する。
   ```bash
   gh secret set RELEASE_APP_CLIENT_ID --repo <owner>/<sandbox> --body '<Client ID>'
   gh secret set RELEASE_APP_PRIVATE_KEY --repo <owner>/<sandbox> < path/to/key.pem
   ```
4. ラベルを先に作る（App に Issues 権限を付けないため）。
   ```bash
   gh label create 'autorelease: pending' --repo <owner>/<sandbox>
   gh label create 'autorelease: tagged' --repo <owner>/<sandbox>
   ```
5. merge 方式と branch protection を、本番と同じにする（手順5と同じコマンドの `--repo` を sandbox に替える）。

## 3. sandbox で E2E 検証する

次を順に確認し、結果を `specs/001-release-automation/implementation_notes.md` の「sandbox 検証結果」に書く。

| # | 操作 | 期待する結果 |
| --- | --- | --- |
| 1 | `feat: ...` の PR を merge する | 5分以内にリリースPRができ、minor が上がり、`.claude-plugin/marketplace.json` の `metadata.version` も変わっている |
| 2 | `docs: ...` の PR だけを merge する | リリースPRの版番号と release notes が変わらない |
| 3 | `fix: ...` の PR を2本続けて merge する | 未 merge のリリースPRは1本のままで、2本とも含む |
| 4 | リリースPRのチェック欄を見る | 4つの必須チェックが自動で走っている |
| 5 | リリースPRを merge する | 10分以内に tag `vX.Y.Z` と Release が1つずつでき、tag 時点の `metadata.version` が `X.Y.Z` である |
| 6 | `docs: ...` の PR だけを merge する | リリースPRが作られない |
| 7 | `fix: ...` の PR だけを merge する | patch だけ上がったリリースPRができる。確認後に merge する |
| 8 | `feat!: ...` の PR を merge する | major が上がったリリースPRができる |
| 9 | リリースPRを merge した直後に、release-please の実行を Release 作成前にキャンセルする。その後に再実行する | Release が1つだけ作られる。tag も Release も重複しない |
| 10 | `RELEASE_APP_PRIVATE_KEY` を一時的に削除し、release-please を手動実行する | 「secret が未設定です」で失敗し、リリースPRも tag も作られない |
| 11 | タイトル `Add x` の PR と、`marketplace.json` を壊す PR を作る | それぞれ `pr-title` と `manifest` が失敗し、merge できない |
| 12 | コミット日付が24時間より前のコミットに、Release の無い tag `v0.0.1` を作り、`release-audit` を手動実行する | 失敗し、`v0.0.1` が出力される |

ラベルの付与で権限エラーになった場合は止め、spec 承認者に相談する。App の権限を広げるかどうかは spec の Constraints の変更にあたる。

## 4. 本番で GitHub App を設定する

手順2の3〜4を、`--repo 53able/agentic-delivery-skills` で行う。

## 5. 本番の merge 方式と branch protection を設定する

```bash
# squash merge のみにし、squash コミットのタイトルを PR タイトルにする
gh api -X PATCH repos/53able/agentic-delivery-skills \
  -F allow_squash_merge=true -F allow_merge_commit=false -F allow_rebase_merge=false \
  -f squash_merge_commit_title=PR_TITLE -f squash_merge_commit_message=PR_BODY

# main を PR 必須にし、4つのチェックを必須にする
gh api -X PUT repos/53able/agentic-delivery-skills/branches/main/protection --input - <<'JSON'
{
  "required_status_checks": { "strict": false, "contexts": ["pr-title", "manifest", "skill-frontmatter", "openai-yaml"] },
  "enforce_admins": true,
  "required_pull_request_reviews": { "required_approving_review_count": 0 },
  "restrictions": null
}
JSON
```

`squash_merge_commit_title=PR_TITLE` が必要な理由：版番号は main 上のコミットタイトル（＝PR タイトル）から決まるため。

`enforce_admins: true` にする理由：所有者（admin）も必須チェックを迂回できないようにするため（spec：規約に合わない PR は merge できない）。緊急時に一時的に外す場合は `gh api -X DELETE repos/53able/agentic-delivery-skills/branches/main/protection/enforce_admins` を実行し、作業後に `-X POST` で戻す。

## 6. v1.0.0 を作る

この実装PRを merge する前でも後でもよい。ただし `release-audit` が初回に走る前に作る。

```bash
gh release create v1.0.0 --repo 53able/agentic-delivery-skills \
  --target e3061a9889a7e243833a75c5925623d6d7362402 \
  --title v1.0.0 --notes 'Initial release before release automation.'
gh release view v1.0.0 --repo 53able/agentic-delivery-skills --json tagName,targetCommitish
```

## 停止と再開

- 停止：`gh workflow disable release-please.yml --repo 53able/agentic-delivery-skills`。以後はリリースPRも tag も作られない。配布（main の HEAD）には影響しない。
- 再開：`gh workflow enable release-please.yml --repo 53able/agentic-delivery-skills`
- 公開リポジトリの schedule workflow は、60日間リポジトリに活動が無いと GitHub が自動で無効にする。`release-audit` が止まっていないかは Actions 画面で確認する。
