# Luau for tycoons

API facts checked against the Roblox docs on 2026-12-08 (`RobloxGlobals`, `table`, native code
generation guide). Re-check anything here that a newer Studio warns about.

## 1. Every file

- First line `--!strict`. Fix type errors; do not silence them with `:: any`.
- One `export type` per shared shape (Station, Profile, State) in `shared/Types.luau`.
- Config is data, not code: build it once, then `table.freeze(Config)` (and each nested table you
  never change) so a stray write throws instead of silently changing prices.
- No function over 15 lines. Split by job (validate, apply, notify), not by line count.
- One source of truth: a price, cooldown or multiplier appears once in Config, never as a literal.

## 2. Deprecated or risky: use the replacement

| Do not use | Use | Why |
|---|---|---|
| `wait()` | `task.wait()` | deprecated; throttled |
| `spawn(f)` | `task.spawn(f)` | deprecated |
| `delay(t, f)` | `task.delay(t, f)` | deprecated |
| `tick()` | `os.clock()` (durations), `os.time()` (saves, offline) | can be off by a second and differs by time zone |
| `Lighting.Technology` | `Lighting.LightingStyle` + `PrioritizeLightingQuality` | deprecated, not scriptable |
| `Instance.new(class, parent)` | set properties, then `Parent` last | parenting first replicates every later change |

## 3. Remotes: the trust boundary

```lua
--!strict
local function isStationId(v: unknown): boolean
	return type(v) == "string" and Config.StationsById[v :: string] ~= nil
end

Remotes.Buy.OnServerEvent:Connect(function(player: Player, stationId: unknown)
	if not isStationId(stationId) then return end -- never trust the type a client sends
	PurchaseService.buy(player, stationId :: string)
end)
```
Type every remote argument as `unknown`, check it, then cast. Never accept a price, amount,
position or multiplier from the client (`architecture.md` §2).

## 4. Hot paths (income, drops, conveyors)

- One loop for all plots: a single `RunService.Heartbeat` (or a 1 s timer) that pays every plot.
  Never one loop or `while true` per station.
- Accumulate fractional income in a number and pay whole units, so 0.4/s still pays.
- Pool drops: reuse parts instead of `Instance.new` + `Destroy` per drop; cap live drops per plot.
- Disconnect what you connect: store connections per player and disconnect on `PlayerRemoving`.
  Clear every `[Player]` table there too, or it leaks for the server's lifetime.
- Pure math modules (economy formulas, `sim.luau`-style code) can add `--!native` or mark single
  hot functions `@native`. Type annotations help native code; do not mark UI or setup code.

## 5. Module shape

```lua
--!strict
local Service = {}

function Service.init() end -- create state, no cross-service calls
function Service.start() end -- connect events; other services are ready

return Service
```
Boot calls every `init`, then every `start` (`architecture.md` §1). No module runs work at
require time.

## 6. Tests and checks

- Pure modules get a lune test or an `assert` self-check (see `economy.md`, `sim.luau`).
- Before calling Luau work done: `selene`, `stylua --check` and `luau-lsp analyze` (or Studio's
  Script Analysis) show no errors.
