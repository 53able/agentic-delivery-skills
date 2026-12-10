# 014-notification-prefs
## Goal
ユーザーが自分のメール/Slack通知を個別にon/offできる。
## Acceptance Criteria
- [ ] When ユーザーがチャネルをoffにする, the system shall 次に生成される通知からそのチャネルに送らない
- [ ] While 通知がキュー済み, the system shall 設定変更の影響を受けずに送信する
## Out of Scope
- 管理者による他人の設定変更
