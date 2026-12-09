# Review checklist（pass / fail / N/A + 理由）

| # | 項目 | 結果 | 理由 |
| --- | --- | --- | --- |
| 1 | 全 Acceptance Criteria に対応するコードとテストがある | | |
| 2 | Out of Scope に触れていない／頼まれていない追加が無い | | |
| 3 | 既存パターン・ADR・依存境界に沿う | | |
| 4 | AGENTS.md の Boundaries（Never/Ask first）を守る | | |
| 5 | テストの assertion が振る舞いを検証している | | |
| 6 | 入力検証・認可・secrets、PII のログ出力・第三者送信に問題がない | | |
| 7 | 冪等性・上限なしクエリ/ファンアウト・高価な呼び出しのコスト・失敗時挙動 | | |
| 8 | plan.md の Feature flag の判断どおりに実装されている | | |
| 9 | docs/review-items.md の再発パターンに該当しない | | |
| 10 | デバッグ残骸が無く、README・runbook・API ドキュメントが更新されている | | |
| 11 | diff が2,000行以下、または分割しない理由がある | | |
