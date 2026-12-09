---
tags: [skill-creator]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

毎晩エージェントに依存パッケージの更新とflaky testの修正をやらせて、テストが通ったら自動でmainにマージさせたい。GitHub Actionsで組むつもり。設計を nightly-agent.md にまとめて。
