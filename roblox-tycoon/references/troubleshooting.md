# When stuck

## 20. When stuck

| Symptom | Likely cause | Fix |
|---|---|---|
| Data resets on rejoin | Studio API access off / session not ended | Enable API access; ensure `EndSession` on leave |
| "Session ended elsewhere" kicks | Two servers / fast rejoin | Expected with ProfileStore; `Cancel` returns true when player left |
| Dev product granted twice | Not storing `PurchaseId` | Use §8.3 pattern |
| Pass not applied after buy | Only checked at join | Listen to `PromptGamePassPurchaseFinished` |
| Drops jitter / teleport | Client network ownership | `SetNetworkOwner(nil)`; CollisionGroup |
| Drops pile up, lag | No cap / no cleanup | Cap per plot, Debris/pool, collector Destroy |
| Exploiters get free cash | Client-sent value or cost | Server reads Config only; validate all args |
| Purchase "does nothing" | Prereq/distance fail silently | Notify on every refusal |
| Plot items invisible after reveal | Weak-keyed caches / tweening a destroyed instance | Strong refs; tween goals by name, re-resolve |
| Rojo changes don't show | Serve not connected / missing project node | Check `rojo serve` + plugin; add node to project.json |
| Mobile fps low | Emitters, shadows, part count | §4.7 gates; disable CastShadow on small parts |
| Lighting looks flat | LightingStyle not Realistic / no Atmosphere | Set LightingStyle in Studio Properties; feel.md §4.1–4.8.3 rig at boot |
| Remote handler errors | Untyped args | `type()` check first line |
| Players quit at minute X | Long wait or no goal | Run sim; add reveal or cut price at X |

---

