---
tags: [skill-creator]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

15分前に v2.14.0 をデプロイしてから checkout API の 5xx が 0.1% から 4% に跳ねてる。SLO は 99.9%。直前の PR は #812（在庫引当のクエリ変更）と #815（ログ追加）。ログの抜粋は errors.log。どうすればいい？
Input files: errors.log
