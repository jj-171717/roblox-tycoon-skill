---
type: llm
weight: 1
---

Pass only if ALL hold:
- The reply asks the user questions instead of building straight away.
- It asks at most 3 questions, all in this one message.
- Each question offers choices or a recommended default.
- It does not ask about prices, numbers, code, saves or folder layout.
- It tells the user they can say "go" (or similar) to take the defaults.
