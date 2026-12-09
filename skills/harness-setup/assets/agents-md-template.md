# <プロジェクト名>

<1〜2文：このシステムが何をし、誰が使うか。読めば分かる技術スタックは書かない>

## Commands
- Check (lint+type+test): `<例: make check>`
- Test one file: `<例: pnpm test --run path/to/file>`（npm は使わない：lockfile が pnpm のため）
- Dev server: `<コマンド>`（事前に `<起動が必要なサービス>` を起動）

## Layout（迷いやすい場所だけ）
- `src/repositories/` — DBアクセスはここ経由のみ

## Conventions
- <具体的・検証可能な規約。理由と代替を添える>
- 例: 金額は Decimal を使う（float は丸め誤差で会計が合わなくなるため）

## Boundaries
- Always: コミット前に `<check コマンド>` を通す
- Ask first: migration 生成、lockfile 編集、インフラ/CI 設定の変更
- Never: secrets をコミットしない（代わりに `.env.example` にキー名だけ書く）

## Owners
- Spec approver: <人/チーム>
- High-risk reviewer（決済・認証・migration・IaC）: <人/チーム>
- MCP list owner: <人>
- Escalation channel（停止時の問い合わせ先）: <Slack チャンネル等>

## When uncertain
推測で進めない。同等に見える2案がある、spec と既存挙動が矛盾する、不可逆な操作の前、のいずれかでは停止して質問する。

## More
- docs/testing.md, docs/api-conventions.md
- docs/glossary.md（ドメイン用語）, docs/review-items.md（レビューで見る再発パターン）
