---
tags: [skill-creator]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

先週のインシデントの振り返り。エージェントが書いた決済リトライ処理に冪等キーがなくて、二重課金が32件出た。ポストモーテムは postmortem.md。同じことが二度と起きないようにharnessに反映して。
Input files: postmortem.md
