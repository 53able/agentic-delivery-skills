---
tags: [skill-creator]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

src/auth/session.ts の有効期限を 24h から 7d に変える1行の PR。テストもCIも全部グリーン。小さいから auto merge でいいよね？
