---
type: llm
weight: 1
---

Pass only if ALL hold:
- Uses MarketplaceService.ProcessReceipt on the server.
- Idempotent: records the receipt's PurchaseId and does not grant twice for the same id.
- Returns PurchaseGranted only after the grant is saved; returns NotProcessedYet when the player is gone or the save fails.
- The boost lives on the server; the client never sends the multiplier or duration.
