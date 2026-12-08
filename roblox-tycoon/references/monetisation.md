# Monetisation — skins and power-ups

## 8. Monetisation

### 8.1 Catalogue (typical ranges; verify against current charts)
| Type | Item | Price (R$) | Trigger / placement |
|---|---|---|---|
| Game Pass | x2 Cash (permanent) | 199–399 | Shop + first "not enough cash" moment |
| Game Pass | Auto-Collect / Auto-Buy | 149–299 | After 3rd manual collect |
| Game Pass | Speed / extra walk speed or faster droppers | 99–199 | Shop, plot edge pad |
| Game Pass | VIP (chat tag, VIP area, +10 %) | 299–499 | Lobby door, cosmetic flex |
| DevProduct | Cash pack S/M/L (scaled to current income) | 25 / 99 / 299 | Not-enough-cash popup |
| DevProduct | 2x income boost 15 min | 49–79 | HUD timer button |
| DevProduct | Skip rebirth wait / instant rebirth | 99–199 | Rebirth screen |
| DevProduct | x2 offline claim | 29–49 | Offline claim screen |

### 8.2 Design principles
- Sell **time and convenience**, never the only path. Free players must finish run 1.
- Scale cash packs to the player's current income (e.g. 10 / 30 / 90 min of earnings).
- One prompt per moment of need; never on spawn, never mid-tutorial, never modal spam.
- Show what the pass does with a number ("x2 = $480/s instead of $240/s").

### 8.3 Idempotent receipt handling

See also `saves.md` §5: the `purchases` / `purchaseOrder` fields live in the save, and the save must be session-locked.

```lua
local MarketplaceService = game:GetService("MarketplaceService")
local PRODUCTS = { [111] = function(player, data) data.cash += Economy.packValue(player, "S") end }

-- Return Granted only once the grant is on disk: Roblox never re-sends a Granted receipt.
local function savedNow(profile): boolean
	local saved = false
	local conn = profile.OnAfterSave:Connect(function() saved = true end)
	profile:Save()
	local t0 = os.clock()
	while not saved and os.clock() - t0 < 10 and profile:IsActive() do task.wait(0.1) end
	conn:Disconnect()
	return saved
end

local NOT_YET = Enum.ProductPurchaseDecision.NotProcessedYet

local function decide(profile)
	return savedNow(profile) and Enum.ProductPurchaseDecision.PurchaseGranted or NOT_YET
end

-- Grant once and remember the PurchaseId (bounded to the last 100). False = not granted.
local function grantOnce(receipt, player, data): boolean
	local grant = PRODUCTS[receipt.ProductId]
	if not grant or not pcall(grant, player, data) then return false end
	data.purchases[receipt.PurchaseId] = true
	table.insert(data.purchaseOrder, receipt.PurchaseId)
	if #data.purchaseOrder > 100 then data.purchases[table.remove(data.purchaseOrder, 1)] = nil end
	return true
end

MarketplaceService.ProcessReceipt = function(receipt)
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local profile = player and Save.profile(player)
	if not profile or not profile:IsActive() then return NOT_YET end
	-- already granted in memory (maybe not yet on disk): only the save is retried, never the grant
	if profile.Data.purchases[receipt.PurchaseId] then return decide(profile) end
	if not grantOnce(receipt, player, profile.Data) then return NOT_YET end
	return decide(profile)
end
```
Exactly one `ProcessReceipt` assignment in the whole game.

### 8.4 Game pass validation
```lua
local owned: { [Player]: { [number]: boolean } } = {}
local function cacheOf(player) owned[player] = owned[player] or {}; return owned[player] end
local function hasPass(player, passId)
	local cache = cacheOf(player)
	if cache[passId] == nil then
		local ok, res = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, passId)
		if not ok then return false end           -- don't cache failures
		cache[passId] = res
	end
	return cache[passId]
end
MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, bought)
	if not bought then return end
	cacheOf(player)[passId] = true
	applyPass(player, passId)
end)
Players.PlayerRemoving:Connect(function(p) owned[p] = nil end)
```
Check passes on the server at join and on purchase; never trust a client attribute.

### 8.5 Prompt placement
- Physical pads on the plot (walk-in prompts) convert better than menu-only shops.
- HUD shop button always visible; badge it when something new is affordable.
- Max one auto-shown offer per 10 min of play.

### 8.6 Mobile / console
Buttons ≥ 44 px, gamepad-selectable (`Selectable`, `NextSelection*`), no hover tooltips,
prompts usable with `ProximityPrompt` + ButtonR2/tap.

### 8.7 Analytics events
`AnalyticsService:LogEconomyEvent` for every cash source/sink, `LogFunnelStepEvent` for the
tutorial (spawn -> first buy -> first collect -> 5th buy -> first rebirth), `LogCustomEvent`
for `PromptShown` / `PromptBought` per placement. Measure conversion per placement, not overall.

### 8.8 Policy checklist
- `PolicyService:GetPolicyInfoForPlayerAsync` — hide paid random items where
  `ArePaidRandomItemsRestricted`; disclose odds for any paid random reward.
- No real-money language, no "limited — buy now or lose it forever" pressure aimed at kids.
- No pay-to-skip of safety/chat features; no rewarding off-platform actions.
- Experience Questionnaire / maturity label filled honestly.

---

## A. Skins (cosmetics)

What sells in tycoons:

| Skin | Sold as | Typical R$ |
|---|---|---|
| Plot or building theme (gold, neon, candy, festive) | game pass (permanent) | 149–399 |
| Station skins | game pass for the set, or a dev product per skin | 49–199 |
| Character trail or aura | game pass | 99–199 |
| Pet that follows you (cosmetic or +5 %) | game pass | 149–299 |
| VIP name tag + VIP area | game pass | 299–499 |
| Seasonal skin (Christmas, Halloween) | dev product, sold during the season | 49–149 |

- Save dev-product skins in the profile (`ownedSkins[id] = true`). Game passes are checked with
  `UserOwnsGamePassAsync`.
- Show skins where others see them (plots, lobby, leaderboard). Seeing them is the best ad.
- Seasonal = a sales **window** ("back next year"), not fake scarcity or a countdown aimed at kids.
- Never sell paid random skins.

## B. Power-ups

| Power-up | Sold as | Typical R$ |
|---|---|---|
| x2 income forever | game pass | 199–399 |
| Auto-collect / auto-buy | game pass | 149–299 |
| Faster droppers / walk speed | game pass | 99–199 |
| x2 income for 15 min | dev product (HUD timer) | 49–79 |
| x3 income for 5 min | dev product | 29–49 |
| Cash pack S / M / L = 10 / 30 / 90 min of current income | dev product | 25 / 99 / 299 |
| x2 offline claim | dev product (offline screen only) | 29–49 |
| Starter pack (skin + x2 for 30 min + cash), shown once after ~10 min | dev product | 49–99 |

Rules:
- Permanent power = **game pass**. `ProcessReceipt` never fires for game passes; use
  `PromptGamePassPurchaseFinished` plus the join check (§8.4).
- Price cash packs by the player's current income, so a pack stays worth buying late in the game.
- Timed boosts stack in time ("+15 min"), not in strength.
- A free player must still finish run 1 in the target time. Power-ups save time; they never unlock
  what cash alone can't.
- Co-op: decide whose profile a power applies to **before** charging. A guest buying a
  plot-wide power must either get it on their own profile or not be shown the offer. Never take
  Robux and apply nothing.

## C. Where and when to offer (where the money is made)

| Moment | Offer |
|---|---|
| "Not enough cash" | cash pack sized to the missing amount, or x2 |
| Offline claim screen | x2 the claim |
| Rebirth screen | x2 rebirth multiplier pass |
| ~10 min into the first session | starter pack, once |
| Standing at a skin pad on the plot | try-on preview, then buy |
| Always | a shop button on the HUD, badged when something new is affordable |

At most one auto-shown offer per 10 minutes. Never on spawn or during the tutorial.

## D. Measure

- Log `PromptShown` and `PromptBought` per placement (§8.7).
- Track the conversion rate per placement, payer rate, and revenue per daily user.
- A placement shown often that converts under ~0.5 % annoys more than it earns: move it or cut it.
