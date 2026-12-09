# EARS パターン

基本4型（Ubiquitous〜Unwanted behavior）は rules 向け。Optional feature 型は機能フラグに有効。

| 型 | 書式 | 例 |
| --- | --- | --- |
| Ubiquitous | The system shall <action> | The system shall store amounts as Decimal. |
| Event-driven | When <trigger>, the system shall <action> | When a payment webhook arrives, the system shall verify its signature before parsing. |
| State-driven | While <condition>, the system shall <action> | While maintenance mode is on, the system shall reject writes with 503. |
| Unwanted behavior | If <situation>, the system shall <response> | If the upstream API times out, the system shall retry at most 3 times with backoff. |
| Optional feature | Where <feature> is enabled, the system shall <action> | Where `new_billing` is enabled, the system shall route invoices to BillingV2. |

ルール1件 = 1制約 + 理由 + 代替。
