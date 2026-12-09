# Background agent boundary: <job name>

- [ ] 目的と対象（例: characterization test 補完 / 依存更新 / flaky test トリアージ）:
- [ ] 権限: 読み取り + ブランチ push + PR 作成のみ。マージ権限なし
- [ ] 本番認証情報・実顧客データにアクセスできない
- [ ] 支出上限: <金額/トークン/実行回数>
- [ ] 反復上限と完了シグナル:
- [ ] 全行動ログの保存先:
- [ ] 失敗時: ログ付きドラフト PR にして停止
- [ ] 仕様バグ発見時: 修正せず spec として起票
- [ ] 提案 PR は adversarial-review-gate を通る
- [ ] 翌朝のレビュー担当者:
