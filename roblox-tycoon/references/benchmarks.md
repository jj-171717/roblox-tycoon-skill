# Benchmarks and reference repos

## What leading tycoons do (public data, 2026-12-06)

Source: Roblox public APIs (`games.roblox.com/v1/games`, `apis.roblox.com/game-passes/v1`,
`badges.roblox.com/v1/universes/{id}/badges`) and DevForum posts, read on 2026-12-06. Not
playtested; numbers change daily.

| Game | Visits | Shape | What to learn |
|---|---|---|---|
| Restaurant Tycoon 3 | 400.6M | open build tree, staff levels capped (Lv.5), milestones | sells offline earnings; co-owner co-op |
| House Tycoon 2 | 349.4M | open build tree | long-lived plot tycoon |
| My Cookie Factory | 16.2M | conveyors -> expand factory; `REBIRTH MASTER` pass | sells rebirth rate |
| 2 Player Army Tycoon | 3.9M in 22 days | co-op base, rebirths | "+10% income" for teaming up; 20 % of joiners rebirth once |
| Clean a Junkyard | 2.8M | the only finite run | 4.4 % finish one yard; 2 players reached 25: a cliff at the end of the run |
| 2 Player Christmas Tycoon | 1.7M | co-op, "earn cash together" | seasonal theme + co-op |
| Millionaire Island 2 Player | 886k | rebirth upgrades the building: Villa -> Mega Villa -> Royal Palace | rebirth must look different; VIP +20 % shared with the partner |
| Wash a Car | — | sells `Offline Pro` 6 h -> 12 h | the offline cap is a sellable pass |

Patterns:
1. No leader ships infinite per-station levels; they use finite tiers with a visible cap.
2. Rebirth resets content into a **bigger** version; nobody resets into the same-looking plot.
3. Every live co-op tycoon pays the guest something; none gives the guest a separate saved wallet.
4. Offline earnings are common, and several sell a longer cap.
5. Open build trees with rebirths beat finite scripted runs.

## Reference repos

| Repo | Why |
|---|---|
| `github.com/rojo-rbx/rojo` | file sync, project format |
| `github.com/UpliftGames/wally` | package manager |
| `github.com/MadStudioRoblox/ProfileStore` | session-locked saves (API in `saves.md`) |
| `github.com/Sleitnick/RbxUtil` | Signal, Trove, Comm and other small utilities |

Clone into a scratch folder and read; never vendor whole repos into the game.

## Your own research

Keep your project's research and decisions next to your game (for example `DECISIONS.md` and
`RESEARCH-*.md`), and link them from `PROJECT.local.md`. Read each finding's source line before
you treat it as fact.
