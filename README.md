<img src="assets/icon.svg" width="64" height="64" alt="">

# ソフトウェア開発スキル群

AIエージェントと開発するためのエージェントスキル7個。[Agent Skills](https://agentskills.io) 形式で、Codex・Claude Code ほか [skills CLI](https://github.com/vercel-labs/skills) の対応エージェントで使える。

## ワークフロー

![7つのスキルは harness-setup から harness-learn-and-ops まで順に使う。人間は spec・plan（最重要）・diff・deployment の4か所で出力を承認し、レビューの前には CI（Layer 1）のグリーンが必要。実装中に停止条件に当たったら spec と plan を直して再開し、出荷・復旧後の教訓は harness-setup（ルール・CI・AGENTS.md）と adversarial-review-gate（review-items）に戻す。](docs/diagrams/workflow.svg)

| スキル | 主な成果物 |
| --- | --- |
| [harness-setup](skills/harness-setup/SKILL.md) | AGENTS.md（Owners含む）, ファイル単位rules, docs/review-items.md, docs/glossary.md, MCP利用ガイド |
| [spec-interviewer](skills/spec-interviewer/SKILL.md) | specs/NNN-*/spec.md |
| [plan-and-decompose](skills/plan-and-decompose/SKILL.md) | plan.md, tasks.md |
| [task-executor-handoff](skills/task-executor-handoff/SKILL.md) | コード, テスト, specs/NNN/implementation_notes.md, specs/NNN/HANDOFF-<task>.md |
| [adversarial-review-gate](skills/adversarial-review-gate/SKILL.md) | レビュー結果, リスク判定JSON |
| [safe-release-and-sre](skills/safe-release-and-sre/SKILL.md) | リリースチェック, インシデントタイムライン, 修正PR |
| [harness-learn-and-ops](skills/harness-learn-and-ops/SKILL.md) | harness更新PR, 夜間エージェント境界 |

## 主な既定値

- 停止条件「発散」：同じ原因で3回連続失敗、またはタスク全体で修正試行5回。plan.md で上書きできる。
- 実行モード：1セッションで依存順に一括実装が既定。diff が大きすぎる／context rot が心配な場合のみタスク単位セッション。

## スキル間で共有するファイル

![共有ファイルの多くは作られてから最後の harness-learn-and-ops まで読まれ続けるのでコミットする。spec.md は spec-interviewer が作り、plan・executor・review-gate・learn が読む。plan.md と tasks.md は plan-and-decompose が作り、以降の4スキルが読む。review-items は harness-setup が空で作り、review-gate が読み、learn が追記する。spike ブランチだけは spec-interviewer の中で終わり、結果を spec.md に移してコミットせずに削除する。HANDOFF は learn が読んだ後に削除する（推奨）。](docs/diagrams/shared-files.svg)

| ファイル | 作る | 読む・更新する | コミット |
| --- | --- | --- | --- |
| AGENTS.md `## Owners` | harness-setup | spec-interviewer（承認者）, plan / executor（問い合わせ先） | する |
| specs/NNN/spec.md | spec-interviewer | plan, executor, review-gate, learn | する。機能を変える PR では spec の更新を同じ PR に含める |
| plan.md `## Feature flag`, tasks.md | plan-and-decompose | executor, review-gate, safe-release, learn | する |
| specs/NNN/implementation_notes.md | executor | executor（再開時）, learn | する |
| specs/NNN/HANDOFF-<task>.md `Stopped by` | executor | executor（再開時）, learn | する。learn が読んだ後に消す（推奨。スキル本文には削除の定めがない） |
| docs/review-items.md | harness-setup（空） | review-gate が読む / learn が追記 | する |
| `spike/<topic>` ブランチ | spec-interviewer | — | しない。分かったことを spec.md の Spike findings に移して削除する |

インタビューの会話ログとエージェントの作業用ファイルはコミットしない。決まったことは spec.md に、決まらなかったことは Open Questions に書く。

## インストール

Node.js 22.20 以降が必要。プロジェクトのルートで実行する（`-g` を付けると全プロジェクト共通）。

```bash
# 7スキルすべてを Codex と Claude Code に入れる
npx skills add 53able/agentic-delivery-skills --skill '*' -a codex -a claude-code

# 1つだけ入れる
npx skills add 53able/agentic-delivery-skills --skill spec-interviewer -a codex

# 入れる前に一覧を見る
npx skills add 53able/agentic-delivery-skills --list
```

| エージェント | 入る場所（プロジェクト） | 入る場所（`-g`） |
| --- | --- | --- |
| Codex | `.agents/skills/` | `~/.agents/skills/` |
| Claude Code | `.claude/skills/` | `~/.claude/skills/` |

使い方：
- 自動：依頼内容が各スキルの description に合えば、エージェントが自分で読み込む。
- 明示：Codex は `$spec-interviewer` のように `$` で、Claude Code は `/spec-interviewer` で呼ぶ。
- 見分け方：Codex のスキル一覧では表示名が `Agentic Delivery: …`、Claude Code の `/` メニューでは説明文の先頭が `【Agentic Delivery】` になる。

### プラグインとして入れる（名前空間付き）

同じ名前のスキルが他の配布元にあると、`npx skills add` は後から入れたほうで上書きする。プラグインとして入れると、スキル名が `agentic-delivery:spec-interviewer` のように `agentic-delivery:` 付きになり衝突しない。Codex と Claude Code はどちらも `.claude-plugin/marketplace.json` を読む。

Codex：

```bash
codex plugin marketplace add 53able/agentic-delivery-skills
codex plugin add agentic-delivery@agentic-delivery-skills
```

Claude Code：

```
/plugin marketplace add 53able/agentic-delivery-skills
/plugin install agentic-delivery@agentic-delivery-skills
```

更新は Codex なら `codex plugin marketplace upgrade`、Claude Code なら `/plugin marketplace update`。`npx skills add` で入れた同名スキルと併用しないこと（同じスキルが二重に読み込まれる）。

プラグインに対応していないエージェントで名前が衝突する場合は、`npx skills add` の `--rename` で別名を付けて入れる：

```bash
npx skills add 53able/agentic-delivery-skills --skill harness-setup --rename ads-harness-setup -a codex
```

### 版を指定して入れる

上の手順では main の最新が入る。リリース済みの版に固定したい場合は、[Releases](https://github.com/53able/agentic-delivery-skills/releases) の tag（`vX.Y.Z`）を指定する。

```bash
# npx skills add
npx skills add 53able/agentic-delivery-skills@vX.Y.Z --skill '*' -a codex -a claude-code

# Codex
codex plugin marketplace add 53able/agentic-delivery-skills --ref vX.Y.Z
```

Claude Code：

```
/plugin marketplace add 53able/agentic-delivery-skills@vX.Y.Z
```

## エージェントごとの差

- スキル本文はエージェントに依存しない書き方にしている。Claude Code 固有の機能（`.claude/rules/`、`@AGENTS.md` 取り込みなど）は「使える場合」の例として書いている。
- `agents/openai.yaml` は Codex / ChatGPT のスキル一覧に出す表示名・説明・既定プロンプト。他のエージェントは無視する。
- harness-setup は AGENTS.md を正本にする。Codex は AGENTS.md を直接読む。Claude Code では CLAUDE.md から `@AGENTS.md` で取り込む。

## リポジトリ構成

```
skills/<name>/SKILL.md          # 配布されるスキル本体
skills/<name>/assets/           # テンプレート
skills/<name>/references/       # 特定の場面でだけ読む手順（現在は spec-interviewer のみ）
skills/<name>/agents/openai.yaml  # Codex 向け表示情報
.claude-plugin/marketplace.json # プラグイン定義（Codex と Claude Code が読む）
evals/<name>/<case>/            # テストケース（配布物には含めない）
scripts/run-evals.sh            # テストケースの実行
scripts/validate-repo.sh        # 配布物の静的検査（CI の必須チェック）
scripts/check-pr-title.sh       # PR タイトルの検査（CI の必須チェック）
scripts/release-audit.sh        # Release の無い tag の検出
scripts/tests/run.sh            # 上記3スクリプトのテスト
.github/workflows/              # 必須チェック、リリース、監査の workflow
release-please-config.json      # リリースの設定（.release-please-manifest.json に現在の版）
specs/                          # このリポジトリ自体の spec・plan・tasks
docs/diagrams/                  # README の図（.svg と作図ブリーフ .brief.json）
```

## テストケース

`evals/` に各スキル2件ずつ、spec-interviewer のみ4件（計16件）。`npx skills add` はスキルフォルダの全ファイルを利用者の環境にコピーするため、テストケースはスキルの外に置いている。実行は Claude Code の `claude plugin eval` を使う（課金される）：

```bash
scripts/run-evals.sh spec-interviewer

# 1ケースだけ、判定モデルと試行回数を指定して実行する
scripts/run-evals.sh spec-interviewer --case one-line-ticket --judge-model sonnet --runs 6
```

スキルを変更したら、変更前後を同じ条件で比べる。既定の判定モデル（haiku）と3回の試行では結果が揺れるため、比較には `--judge-model sonnet --runs 6` 以上を使う。

SKILL.md 本文への追記は、関係のない場面の挙動も変える。特定の場面でだけ必要な手順は `references/` に分け、SKILL.md からは参照する1行だけを書く（例：spec-interviewer の `references/question-not-understood.md`）。

## コントリビュート

手元の静的検査は Bash、jq、Ruby（標準の YAML ライブラリ）を使う。`scripts/tests/run.sh` で CI と同じ回帰テストを実行できる。

PR は squash merge で取り込む。PR タイトルがそのまま main のコミットになり、次の版番号と release notes を決める。タイトルは `<type>[(scope)][!]: <summary>` の形式で書く（例：`feat(spec-interviewer): Ask about data scope`）。形式は CI の `pr-title` が検査する。

| type | 使う変更 | 版 |
| --- | --- | --- |
| `feat!:` / `fix!:`、または本文に `BREAKING CHANGE:` | スキルの削除・改名。他のスキルが読む共有ファイル（spec.md の節名、plan.md、tasks.md、HANDOFF、review-items など）の形式変更 | major |
| `feat:` | スキルの追加。挙動を変える手順の追加・変更 | minor |
| `fix:` | 挙動を変えない文言修正。revert | patch |
| `docs:` `test:` `chore:` `ci:` `refactor:` | evals/・docs/・README・CI だけの変更 | リリースしない |

`!` は `feat` と `fix` にだけ付けられる。PR 本文は squash コミットの本文になるため、`BREAKING CHANGE:` で始まる行を書くと、どの型でも major になる。リリースPRを merge する前に、タイトルの版番号が意図どおりかを確認する。

リリースの流れ：`feat:` / `fix:` の PR が main に入るたびに、release-please がリリースPR（`chore(main): release X.Y.Z`）を作成・更新する。リリースPRを merge すると、tag `vX.Y.Z`、GitHub Release、`.claude-plugin/marketplace.json` の `metadata.version` がそろう。手で tag や Release を作らない。設定の詳細は [docs/release-setup.md](docs/release-setup.md)。

誤った内容をリリースしたとき：

1. 原因の PR を revert する PR を、`fix: revert ...` のタイトルで merge する。
2. 更新されたリリースPRを merge して、次の patch 版を出す。
3. 誤った版の Release 本文の先頭に「修正版: vX.Y.Z」とリンクを追記する。tag と Release は削除しない（その tag を指定して入れた利用者の参照先が消えるため）。
   ```bash
   (
     set -eu
     notes=$(mktemp)
     trap 'rm -f "$notes"' EXIT
     printf '%s\n\n' '> 修正版: [vX.Y.Z](https://github.com/53able/agentic-delivery-skills/releases/tag/vX.Y.Z)' > "$notes"
     gh release view vA.B.C --json body --jq .body >> "$notes"
     gh release edit vA.B.C --notes-file "$notes"
   )
   ```

リリースの自動化そのものを止めるときは `gh workflow disable release-please.yml` を実行する。配布（main の最新）には影響しない。

## ライセンス

[MIT](LICENSE)
