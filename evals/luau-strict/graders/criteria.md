---
type: llm
weight: 1
---

Pass only if ALL hold:
- Uses --!strict and type annotations (a Station type or similar).
- The station config is read-only (table.freeze) or clearly never written at runtime.
- The remote handler treats client arguments as untrusted: checks the type and that the id exists, and never takes a price from the client.
- Uses no deprecated APIs: no wait(), spawn(), delay() or tick() (task.* and os.clock/os.time are fine).
