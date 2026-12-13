# 001-release-automation
Ticket: なし（参考：https://zenn.dev/53able/articles/dc2c0172d9c49b）

## Goal
このリポジトリのリリース作業を自動化する。リリース作業とは、版番号の決定、変更点の記述、Git tag の作成、GitHub Release の作成、`marketplace.json` の version 更新を指す。人間が行うのはリリースPRの merge だけにする。各版の変更点を記録して利用者に知らせ、tag を指定した導入もできるようにする。

## Constraints
- ツールは release-please を使う。main への merge のたびにリリースPRを1本作成または更新し、人間がそれを merge したときに tag と GitHub Release を作る。semantic-release は使わない。main への直接 push が必要になり、人間の承認点を挟めないため。
- 版番号は SemVer（`vMAJOR.MINOR.PATCH`）にする。tag 名は `v` 付き（例：`v1.1.0`）とする。
- 版番号は PR タイトルの Conventional Commits 型で決める。merge は squash のみとし、1 PR を1コミットにする。
  - major：`feat!:` / `fix!:`、または本文に `BREAKING CHANGE:` を書いたもの。対象は、スキルの削除・改名と、他スキルが読む共有ファイル（spec.md の節名、plan.md、tasks.md、HANDOFF、review-items 等）の形式変更。
  - minor：`feat:`。対象は、スキルの追加と、挙動を変える手順の追加・変更。
  - patch：`fix:`。対象は、挙動を変えない文言修正と、revert。
  - リリースしない型：`docs:` `test:` `chore:` `ci:` `refactor:`。evals/・docs/・README・CI だけの変更に使う。
- リリース時は `.claude-plugin/marketplace.json` の `metadata.version` を新しい版番号に更新する。plugin エントリには `version` を追加しない。
- 配布経路（`npx skills add`、plugin marketplace）は main の HEAD のまま変えない。
- 起点：導入時に、現行 main のコミット `e3061a9` に tag `v1.0.0` と GitHub Release を一度だけ作る。release notes の対象は、それより後に merge した PR だけとする。
- release notes は英語で書き、PR タイトルから生成する。
- リリースPRの作成には、このリポジトリ専用の GitHub App の短命トークンを使う。App の権限は contents と pull-requests の read/write だけにする。個人の PAT と GITHUB_TOKEN は使わない。GITHUB_TOKEN で作った PR では必須チェックが起動しないため。
- merge の必須チェックは、全 PR（リリースPRを含む）で次の4つとする。いずれも課金のない静的検査とし、eval は CI で実行しない。
  1. PR タイトルが Conventional Commits 形式で、型が上記の一覧にある
  2. `marketplace.json` が JSON として解析でき、`plugins[].skills` に列挙したディレクトリがすべて存在する
  3. `skills/*/SKILL.md` のすべてに、frontmatter の `name` と `description` がある
  4. `skills/*/` のすべてに `agents/openai.yaml` がある
- PR タイトルの規約と版の意味は、README に「コントリビュート」節を新設して書く。
- リポジトリ設定（GitHub App の作成とこのリポジトリへのインストール、App ID と秘密鍵の secret 登録、squash merge のみへの変更、main の branch protection：PR 必須と4つの必須チェック）はリポジトリ所有者（53able）が行う。実装側は所有者向けの設定手順書を用意する。
- tag を指定した導入方法を README に載せる。書式は各ツールの一次情報で確認済み（2026-12-13）：
  - `npx skills add 53able/agentic-delivery-skills@vX.Y.Z`（vercel-labs/skills docs/commands.md）
  - Claude Code：`/plugin marketplace add 53able/agentic-delivery-skills@vX.Y.Z`（marketplace-reference。tag を指定した場合、その ref の最新コミットに追従する）
  - Codex：`codex plugin marketplace add 53able/agentic-delivery-skills --ref vX.Y.Z`（codex-cli 0.177.4 の `--help`）

## Acceptance Criteria
- [ ] `feat:` の PR を main に merge すると、5分以内にリリースPRが作成または更新される。そのリリースPRは minor を上げた版番号を示し、`metadata.version` の変更を含む。
- [ ] リリースPRに `fix:` の PR だけが含まれるとき、版番号は patch だけ上がる。`feat!:` または `BREAKING CHANGE:` を含むときは major が上がる。
- [ ] `docs:` `test:` `chore:` `ci:` `refactor:` の PR だけを merge したときは、リリースPRを作成も更新もしない。
- [ ] リリースPRを merge すると、10分以内に tag `vX.Y.Z` と同名の GitHub Release が1つずつ作られる。Release の本文には、前回の版以降に merge した `feat:` / `fix:` の PR タイトルが PR 番号付きで載る。
- [ ] tag `vX.Y.Z` が指すコミットの `marketplace.json` で、`metadata.version` が `X.Y.Z` である。
- [ ] 導入完了時点で、tag `v1.0.0` が `e3061a9` を指し、GitHub Release `v1.0.0` が存在する。
- [ ] 規約に合わないタイトルの PR では、PR タイトル検査が失敗して merge できない。
- [ ] README に、上記3経路それぞれの tag 指定の導入コマンドが `vX.Y.Z` の形で載っている。
- [ ] `marketplace.json` を壊す PR は、静的検査が失敗して merge できない。壊れた状態には、JSON の構文誤り、存在しないスキルの列挙、`name`/`description` のない SKILL.md、`agents/openai.yaml` のないスキルを含む。
- [ ] リリースPRでも上記4つの必須チェックが自動で起動する。
- [ ] If リリース workflow が tag 作成後・Release 作成前に失敗した場合、同じ workflow を再実行すれば Release が作られる。tag も Release も重複しない。 <!-- Failure-mode -->
- [ ] If GitHub App のトークンが取得できない場合、workflow は失敗で終わる。リリースPRも tag も作らず、ログに失敗原因（トークン取得失敗）を出す。 <!-- Failure-mode -->
- [ ] While リリース workflow の実行中に別の PR が main に merge された場合でも、未 merge のリリースPRは常に1本で、最後に merge した PR まで含む。 <!-- Concurrency -->
- [ ] リリース workflow が失敗すると、GitHub の標準通知がリポジトリ所有者に届く。tag を作ってから24時間以内に、対応する GitHub Release が作られている。 <!-- Observability -->
- [ ] When 誤った内容をリリースしたら、原因 PR を revert する `fix:` PR とリリースPRを merge して、次の patch 版を出す。既存の tag と Release は削除しない。誤った版の Release 本文の先頭に、修正版へのリンクを追記する。この手順を README に書く。 <!-- Rollback -->
- [ ] When リリース自動化そのものを止める必要があれば、リリース workflow を無効化するだけで、以後はリリースPRも tag も作られない。配布経路（main HEAD）は影響を受けない。 <!-- Rollback -->

## Out of Scope
- npm など、新しい配布経路の追加
- plugin エントリへの `version` 追加と、配布をリリース時点に限ること（main HEAD 配布を変える場合は別 spec にする）
- CI での eval 実行
- 過去のコミット（`e3061a9` 以前）の release notes 化と、過去コミットメッセージの書き換え
- 個々のスキル（SKILL.md・assets）の内容変更

## Success signal
導入後最初の `feat:` / `fix:` の merge から、人間の操作がリリースPRの merge 1回だけで、tag・GitHub Release・`metadata.version` が揃う。導入後3か月の間、手作業で作った tag と Release が0件である。

## Open Questions
- なし（2026-12-13：所有者作業は Constraints に移した。tag 指定の導入は一次情報で確認して Constraints に移した）

## Follow-on work
- 配布をリリース時点に限る（plugin エントリの `version`、または配布用 ref）かどうかの判断
- リリースPRでの、変更スキルの eval 実行（費用と合格基準の決定が前提）
