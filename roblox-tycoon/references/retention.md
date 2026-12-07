# Retention — come back tomorrow

## 11. Game design & retention

**Core loop:** earn (droppers/customers) -> buy (next station) -> see it appear (reveal) ->
earn faster -> rebirth for a multiplier -> rebuild faster.

**First 60 s:** spawn on/next to own plot, glowing first button costs ≤ starting cash, first
buy within 10 s, income visible in < 5 s, an arrow to the next button. No text walls.

**First 10 min:** 15–25 purchases, one "wow" reveal (big machine, building floor), first
upgrade tier, a visible goal (rebirth bar or the top floor silhouette).

**Three horizons:**
| Horizon | Length | Goal |
|---|---|---|
| Short | 10–60 s | next button |
| Mid | 10–30 min | finish the plot / first rebirth |
| Long | days | rebirth tiers, collection, building variants, leaderboard |

**Retention systems:** daily login reward (7-day streak, escalating), offline earnings claim,
timed boosts, group-join reward (in-game benefit for joining the group), weekly event,
leaderboards (total earned, rebirths), "your plot remembers" — rejoin to an intact build.

**LiveOps pipeline:** weekly update cadence (new station/decoration or event), every update
= one data change in Config + thumbnail refresh + update log in-game. Plan 4 weeks ahead.

**Analytics funnel:** join -> first buy -> 10 buys -> 10 min -> first rebirth -> D1 return.
Find the biggest drop and fix only that each week.

**Visual identity:** one silhouette players recognise in a thumbnail, one colour signature,
one sound for "purchase". Theme readable in 1 s.

**Social:** co-op building, visiting plots, gifting passes, server-wide events (everyone's
income x2 when someone buys a boost — drives social proof).


**2-week vertical slice:**
- Days 1–3: plot, 5 stations, purchase pattern, save.
- Days 4–6: 14 stations, conveyor/income, HUD, reveal fx.
- Days 7–8: rebirth + offline + daily reward.
- Days 9–10: 2 passes + 2 products, analytics events.
- Days 11–12: lighting/polish/mobile pass.
- Days 13–14: playtests, fix top 5, thumbnail, soft launch.

---

## A. Return hooks — a reason to come back tomorrow

Use at least four of these. Each must be visible in the last minute of a session, so the player
leaves knowing what will be waiting.

| Hook | How | Numbers to start with |
|---|---|---|
| Offline earnings | claim screen on join: "While you were away: +$X" (formula in `economy.md`) | 5–25 % of income, cap 8 h |
| Daily streak | 7 days, escalating, a big day-7 reward (skin or x2 for 1 h); missing a day drops back 1 step, not to day 1 | day 1 small, day 7 ≈ 10x day 1 |
| Overnight timer | something that takes 8–20 h: a mega machine, a rare crate, a building upgrade | ready "tomorrow" |
| End-of-session teaser | on leave or idle: "Tomorrow: Candy Factory unlocks, 2 h of offline cash waiting" | always show one |
| Weekly event | a themed build or goal with a limited-time cosmetic reward (free) | 1 per week |
| Group reward | in-game bonus for joining the group (announce updates there) | +10 % or a free skin |
| Leaderboard reset | weekly top earners board | resets Monday |

```lua
-- server: daily streak (data lives in the profile: lastClaimDay, streak)
local DAY = 86400
local REWARDS = { 100, 200, 400, 700, 1000, 1500, 5000 } -- scale by current income in a real game

local function claimDaily(data): number?
	local today = math.floor(os.time() / DAY) -- server UTC day, never the client clock
	if data.lastClaimDay == today then return nil end -- already claimed today
	if data.lastClaimDay == today - 1 then
		data.streak = data.streak % #REWARDS + 1 -- next step, wrap after day 7
	else
		data.streak = math.max(1, (data.streak or 1) - 1) -- missed: drop one step, not to zero
	end
	data.lastClaimDay = today
	local reward = REWARDS[data.streak]
	data.cash += reward
	return reward
end
-- self-check
do
	local d = { cash = 0, streak = 0, lastClaimDay = math.floor(os.time() / DAY) - 1 }
	assert(claimDaily(d) == 100 and claimDaily(d) == nil, "streak self-check failed")
end
```

## B. Rebirth that changes the world

Leaders resell the building, not only a number ("Villa -> Mega Villa -> Royal Palace"). On every
rebirth:
- Swap the plot to a bigger or better-looking tier (palette, materials, a new floor or zone).
- Keep the multiplier visible on the HUD ("x1.8 income forever").
- The first rebuild should take 2–3x less time than run 1 (`sim.luau` prints it).

## C. Collection and completion

- A badge per milestone (first buy, 10 buys, first rebirth, 100 % plot, every rebirth tier).
- An index of every station, skin and rare event seen, with greyed-out entries still to find.
- A "100 % plot" reward (a cosmetic, not power).

## D. Social

- Co-op: a host plus a guest on one plot. Give the guest a *felt* reward (for example +10 % to the
  shared plot, shown as "Partner +10%"). Every live co-op tycoon in `benchmarks.md` pays the guest.
- Visit other plots; show off skins there (the best ad for skins).
- Server-wide moments: "Alex bought x2 for everyone, 10 min!"
- Leaderboards: total earned and rebirths.

## E. Discovery (half of success happens before anyone joins)

- Thumbnail: one big readable object, bright colours, the theme readable in 1 s. If it's co-op,
  show two players and put "2 PLAYER" in the title.
- Icon: the same hero object, no small text.
- Title: theme + "Tycoon" (+ "2 Player"), with an update tag like `[🎄 XMAS]` during events.
- Refresh the thumbnail with every update. Track the click-through rate per thumbnail.
