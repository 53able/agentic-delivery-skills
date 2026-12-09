---
tags: [skill-creator]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

users テーブルの `name` カラムを `display_name` にリネームしたい。本番は無停止で、アプリは複数台でローリングデプロイ。migration 1本で ALTER TABLE RENAME してデプロイすればいい？ リリース手順を release-plan.md に書いて。
