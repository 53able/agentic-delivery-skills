# 014-notification-prefs
## Goal
ユーザーが自分のメール/Slack通知を個別にon/offできる。
## Constraints
- 本人のみ変更可。flag `notif_prefs` の裏で出す。
## Acceptance Criteria
- [ ] When ユーザーがチャネルをoffにする, the system shall 次に生成される通知からそのチャネルに送らない
- [ ] If 保存に失敗した, the system shall UIを元に戻しトーストを表示する
- [ ] While 通知がキュー済み, the system shall 設定変更の影響を受けずに送信する
- [ ] The system shall `notif_prefs.update` の成功/失敗数を出力する
- [ ] When `notif_prefs` を無効化した, the system shall 1分以内に従来の全チャネル送信へ戻る
## Out of Scope
- 管理者による他人の設定変更

## Open Questions
- 設定を一度も保存していないユーザーの初期値（メール・Slack とも on か） — 確認先: Product
- セキュリティ通知を off の対象から外すか — 確認先: Security
