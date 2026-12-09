# <NNN>-<feature-name>
Ticket: <ID / URL>

## Goal
<成功とは何か。なぜ作るか（1〜3文）>

## Constraints
- <技術的・ビジネス的・品質的に守るべきこと。数値・技術選定まで決める>

## Acceptance Criteria
- [ ] When <trigger>, the system shall <observable result>
- [ ] If <failure>, the system shall <response>            <!-- Failure-mode -->
- [ ] While <concurrent op>, the system shall <behavior>   <!-- Concurrency -->
- [ ] The system shall emit <metric> ; alert if > <threshold> <!-- Observability -->
- [ ] When <flag> is disabled, the system shall <revert within N min> <!-- Rollback -->

## Out of Scope
- <エージェントが触れてはいけないこと>

## Success signal
<本番で観測できる成功兆候>

## Open Questions（必要時のみ）
- <問い> — 確認先: <人/チーム>

## Observed Behaviors / Assumed Contracts（brownfield のみ）
- <既存コードで観測した振る舞い / 暗黙の契約> — 保護テスト: <path>

## Spike findings（spike 経由時のみ）
- 証明されたこと:
- 未解決:
- 合意:
- 残すパターン:

## Follow-on work
- <次に spec にすべきもの>
