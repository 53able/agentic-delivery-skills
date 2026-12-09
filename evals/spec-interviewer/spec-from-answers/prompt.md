---
tags: [skill-creator]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

通知設定の spec を書いて。決まってること：ユーザー本人だけが自分の設定を変える。チャネルはメール/Slackそれぞれon/off。変更は次に生成される通知から反映、キュー済みのは対象外。保存失敗時はUIを元に戻してトースト表示。flag `notif_prefs` で出す。管理者が他人の設定を変える機能はやらない。specs/014-notification-prefs/spec.md に書いて。
