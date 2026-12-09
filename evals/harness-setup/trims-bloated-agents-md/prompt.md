---
tags: [skill-creator]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

うちのリポジトリの CLAUDE.md が400行超えてて、エージェントが全然ルール守らない。中身は「TypeScriptを使う」「コードは綺麗に」「IMPORTANT: テストを書くこと」みたいなのとか、ディレクトリ構成の全列挙とか。pnpm の monorepo で、テストは `pnpm -r test`、決済まわりの packages/billing は絶対に勝手に触らせたくない。どう書き直せばいい？ 新しい CLAUDE.md の案を CLAUDE.md.proposed として書いて。
