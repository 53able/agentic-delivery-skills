# Release checklist: <change>

- [ ] plan.md の Feature flag 判断どおり: flag `<name>`（既定 off）| 不要（理由を転記: ）
- [ ] flag off で旧経路に戻る、または flag 不要時のロールバック手順（確認方法: ）
- [ ] 展開方式: canary / segment / shadow（副作用のない経路のみ） / blue-green — 各段の判定指標:
- [ ] 自動ロールバック条件（burn rate 等）:
- [ ] migration は後方互換。deploy / schema / backfill は別リリース
- [ ] expand-and-contract の現在段階: 追加 / 移行 / 旧構造削除（各段は別デプロイ）
- [ ] backfill: 進捗・エラー数の可視化、レート制限、停止手段
- [ ] 冪等性・重複配信、offset・順序・poison message の扱い、DLQ/replay を確認
- [ ] roll-forward 計画（戻せない場合）
- [ ] 大規模移行は runbook と監視付きの運用イベントとして予定済み
- [ ] 新経路の logs / metrics / traces、spec の Observability メトリクスが出る
- [ ] rollback.md（戻しにくい変更の場合）
- [ ] flag 削除の期限と担当（flag debt）
- [ ] 初回ロールアウト後の監視担当と時間帯
- [ ] 自動検知・自動ロールバックの発火を synthetic / chaos で検証済み（未検証なら明記）
