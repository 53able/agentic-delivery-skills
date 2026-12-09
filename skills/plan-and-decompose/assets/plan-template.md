# Plan: <NNN>-<feature-name>
Spec: ./spec.md

## Approach
<アプローチ。沿う既存パターン（ファイル/モジュール名）>

## Trade-Offs
| 選択 | 採用理由 | 不採用案 | 切り替える条件 |
| --- | --- | --- | --- |

## Files Affected
- `path/to/file` — <変更内容>

## Feature flag
<flag 名> | 不要（理由: ）

## Sequencing
1. <step>（理由: <依存>）

## Stop conditions / Escalation（問い合わせ先: <人/チャンネル>、待機中は変更を進めない）
- 同等の2案で判断できない → <誰> に質問し待機
- 同じ原因でテスト3連続失敗 / 修正試行が計5回 → 停止して報告
- spec と矛盾する既存挙動 → 停止して報告
- テスト外環境でのデータ削除・移行の前 → 承認を待つ
- <決済/認証/migration 固有の条件>

## Ship order（複数リポジトリの場合）
1. <repo>: <変更>（前提: ）
