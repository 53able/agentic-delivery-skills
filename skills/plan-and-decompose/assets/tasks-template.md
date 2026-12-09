# Tasks: <NNN>-<feature-name>
Execution mode: single-session（既定） | per-task sessions（理由: diff が大きい / context rot）

## T1: <動詞で始まる短い名前>
- [ ] Status
- Done when: <二値で判定できる条件。and は1回まで>
- Depends on: none
- Files: `path/a`, `path/a.test`
- Verify: `<実行コマンド>`

## T2: ...
- [ ] Status
- Done when:
- Depends on: T1
- Files:
- Verify:

## Story stops（Epic-sized の場合）
- Story A: before | after | none

## Parallel streams（並列実行する場合）
- Stream A (worktree feat-a): T1, T3
- Stream B (worktree feat-b): T2
