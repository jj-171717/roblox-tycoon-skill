# Economy

## 3. Economy formulas

| Thing | Formula | Start value |
|---|---|---|
| Item cost (geometric) | `cost(n) = base * r^n` | `r = 1.15–1.35` per tier |
| Income per item | `inc(n) = baseInc * g^n`, `g < r` | payback grows slowly |
| Payback time | `cost(n) / inc(n)` | 30–90 s early, 2–4 min late |
| Upgrade level | `cost(L) = c0 * k^L` | `k = 1.5–2.0`, cap levels per tier |
| Rebirth multiplier | `mult = 1 + a * rebirths` or `1 + a * sqrt(totalEarned / R0)` | `a = 0.25–1.0` |
| Rebirth gate | `earned >= R0 * (b ^ rebirths)` | `b = 2–5` |
| Offline earnings | `min(elapsed, cap) * incomePerSec * rate` | 5–25 %, cap 2–8 h |

Payback targets (time between "can afford next thing"):
- 0–60 s: every 5–15 s (instant gratification).
- 1–10 min: every 20–60 s.
- 10–30 min: 1–3 min; longest single wait < 3 min in run 1.
- Post-rebirth: first rebuild 2–3x faster than the original run.

```lua
-- shared/EconomyMath.luau  (pure, testable with lune)
local M = {}
function M.cost(base: number, r: number, n: number) return math.floor(base * r ^ n + 0.5) end
function M.payback(cost: number, incomePerSec: number) return cost / math.max(incomePerSec, 1e-9) end
function M.offline(elapsed: number, capSec: number, perSec: number, rate: number)
	return math.floor(math.min(math.max(elapsed, 0), capSec) * perSec * rate)
end
function M.rebirthMult(rebirths: number, a: number) return 1 + a * rebirths end
-- self-check
assert(M.offline(-50, 3600, 10, 0.1) == 0, "negative elapsed must pay 0")
assert(M.offline(99999, 3600, 10, 0.1) == 3600, "cap applies")
return M
```

Offline config: compute from **server** `os.time()` saved at logout; clamp negative elapsed
(clock skew) to 0; show a claim screen (optionally "x2 with pass/product").

Tune with a spreadsheet or lune script that simulates the whole run (buy cheapest affordable,
log every wait). Ship only when the sim shows no wait over target.

---

## Simulator

`sim.luau` (next to this file) plays run 1 the fastest way a player can: it buys the next station
as soon as it is affordable. It prints every wait, the run length, the longest wait and the rebuild
time after one rebirth.

```
lune run sim.luau
```

Edit the `CONFIG` table at the top (starting cash, target max wait, rebirth multiplier, station
prices and income). Copy your game's Config values in before trusting any timing. The built-in
example gives a 10:28 run, a longest wait of 1:28, and a 5:49 rebuild at x1.8.

Tuning rules:
- A wait is over target -> lower that station's price, or raise the income of the station before it.
- The run is too short -> add stations, not bigger prices (more reveals = more fun).
- The rebuild after a rebirth should be 2–3x faster than run 1. Otherwise raise the multiplier.
- Change one lever, re-run, and write down the before and after.
