# Saves (ProfileStore)

## 5. Data persistence (ProfileStore)

See also `monetisation.md` §8.3: dev product receipts write `purchases` here and return Granted only after this save.


```lua
-- src/server/SaveService.luau
local Players = game:GetService("Players")
local ProfileStore = require(game.ReplicatedStorage.Packages.ProfileStore)

local TEMPLATE = {
	version = 2,
	cash = 0,
	owned = {},            -- [itemId] = true
	rebirths = 0,
	totalEarned = 0,
	lastLogout = 0,
	purchases = {},        -- [PurchaseId] = true  (dev product idempotency)
	purchaseOrder = {},    -- ring buffer of ids to trim old ones
}

local Store = ProfileStore.New("PlayerData_v1", TEMPLATE)
local profiles: { [Player]: any } = {}
local SaveService = {}

local MIGRATIONS = {
	[1] = function(d) d.totalEarned = d.totalEarned or d.cash; d.version = 2 end,
}
local function migrate(d)
	while MIGRATIONS[d.version or 1] do MIGRATIONS[d.version or 1](d) end
end

local function onJoin(player: Player)
	local profile = Store:StartSessionAsync("Player_" .. player.UserId, {
		Cancel = function() return player.Parent ~= Players end,
	})
	if not profile then player:Kick("Data failed to load, please rejoin"); return end
	profile:AddUserId(player.UserId)   -- GDPR
	migrate(profile.Data)              -- BEFORE Reconcile: Reconcile would stamp the new version on old saves
	profile:Reconcile()                -- then fill any keys still missing
	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		player:Kick("Session ended elsewhere, please rejoin")
	end)
	if player.Parent ~= Players then profile:EndSession(); return end
	profiles[player] = profile
end

function SaveService.get(player: Player) local p = profiles[player]; return p and p.Data end
function SaveService.profile(player: Player) return profiles[player] end

function SaveService.start()
	for _, p in Players:GetPlayers() do task.spawn(onJoin, p) end
	Players.PlayerAdded:Connect(onJoin)
	Players.PlayerRemoving:Connect(function(player)
		local p = profiles[player]
		if p then p.Data.lastLogout = os.time(); p:EndSession() end
	end)
end
return SaveService
```

- ProfileStore auto-saves periodically and on `EndSession`; it session-locks so two servers
  never write the same key. `BindToClose` handling is built in — don't add a second save loop.
- Never store Instances, functions, or mixed-key tables. Numbers only, no `inf`/`nan`.
- Schema change = bump `version` + add a migration. Never rename the store key.
- Studio: enable "Studio Access to API Services" or use a mock store; test join/leave/rejoin.

---

