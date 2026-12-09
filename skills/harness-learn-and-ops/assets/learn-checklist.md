# Learn: <NNN>-<feature> / <incident id>（マージ/復旧後10分）

| 問い | 答え | 反映先（コミット/PR） |
| --- | --- | --- |
| spec に漏れていた要件は？ | | spec.md（マージ前: 同じ PR / マージ後: spec のみの PR を元PRにリンク） |
| plan のアプローチは変わったか？理由は？ | | plan.md |
| Done when は緩すぎ/厳しすぎたか？ | | tasks.md |
| rules / skill にすべきパターンは？ | | rules/*.md, skills/, CI |
| 次に spec にすべきものは？ | | spec.md の Follow-on work |
| （インシデント）どの1行・どのチェックで防げたか？ | | docs/review-items.md + CI lint + 再現テスト |

削除したルール（統合・機械化で不要になったもの）:
-
