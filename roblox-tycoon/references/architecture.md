# Architecture — layout, purchases, plots, conveyor

## 1. Folder structure (Rojo + Wally)

```
my-tycoon/
├─ default.project.json      # Rojo tree
├─ wally.toml                # deps (ProfileStore, Signal, Promise ...)
├─ rokit.toml                # pinned rojo / wally / selene / stylua
├─ selene.toml  stylua.toml
├─ Packages/                 # wally install output (gitignored)
└─ src/
   ├─ shared/   -> ReplicatedStorage.Shared   Config, Types, Remotes, Signal, pure math
   ├─ server/   -> ServerScriptService.Server Services (Plot, Economy, Save, Purchase, Monetisation)
   │   └─ Boot.server.luau                    the ONLY server Script
   └─ client/   -> StarterPlayerScripts.Client Controllers (Hud, Shop, Prompts, Fx)
       └─ Boot.client.luau                    the ONLY LocalScript
```

`wally.toml`:
```toml
[package]
name = "studio/my-tycoon"
version = "0.1.0"
registry = "https://github.com/UpliftGames/wally-index"
realm = "shared"

[dependencies]
# pin exact versions after `wally search`; never float
```

`default.project.json` maps `Packages` -> `ReplicatedStorage.Packages`, `src/shared` ->
`ReplicatedStorage.Shared`, `src/server` -> `ServerScriptService.Server`, `src/client` ->
`StarterPlayer.StarterPlayerScripts.Client`.

**Boot pattern** — one Script requires services in a fixed order, calls `init` on all, then
`start` on all. No service touches another before `start`.

```lua
-- src/server/Boot.server.luau
local Server = script.Parent
local order = { "SaveService", "PlotService", "EconomyService", "PurchaseService", "MonetisationService" }
local services = {}
for _, name in order do
	services[name] = require(Server[name])
end
for _, name in order do
	if services[name].init then services[name].init(services) end
end
for _, name in order do
	if services[name].start then task.spawn(services[name].start) end
end
```

Naming (Rojo): `X.server.luau` = Script, `X.client.luau` = LocalScript, `X.luau` = ModuleScript.

---

## 2. Server-authoritative purchase pattern

See also `economy.md` for the Config prices this reads, and `feel.md` for the purchase juice it fires.


Client sends **intent only** (`"buy", buttonId`). Server owns price, cash, ownership, position.

```lua
-- src/server/PurchaseService.luau
local Players = game:GetService("Players")
local Config = require(game.ReplicatedStorage.Shared.Config)
local Remotes = require(game.ReplicatedStorage.Shared.Remotes)

local PurchaseService = {}
local Save, Plot
local MAX_BUY_DISTANCE = 20     -- studs from the button pad
local COOLDOWN = 0.25
local lastBuy: { [Player]: number } = {}

function PurchaseService.init(s) Save, Plot = s.SaveService, s.PlotService end

local function refuse(player: Player, text: string)
	Remotes.Notify:FireClient(player, { kind = "error", text = text })
	return false
end

-- 1-2. type, existence and rate limit (trust boundary). Returns the Config item or nil.
local function checkRequest(player: Player, itemId: unknown)
	if type(itemId) ~= "string" or not Config.Items[itemId] then return nil end
	local now = os.clock()
	if (lastBuy[player] or 0) + COOLDOWN > now then return nil end
	lastBuy[player] = now
	return Config.Items[itemId]
end

-- 4-5. not owned yet, and every prerequisite owned
local function checkUnlock(player: Player, data, itemId: string, item): boolean
	if data.owned[itemId] then return false end
	for _, req in item.requires or {} do
		if not data.owned[req] then return refuse(player, "Unlock the previous item first") end
	end
	return true
end

-- 6. standing near this plot's pad
local function inReach(player: Player, plot: Model, itemId: string): boolean
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local pad = plot:FindFirstChild(itemId, true) :: BasePart?
	return root ~= nil and pad ~= nil and (root.Position - pad.Position).Magnitude <= MAX_BUY_DISTANCE
end

function PurchaseService.buy(player: Player, itemId: unknown): boolean
	local item = checkRequest(player, itemId)
	local data, plot = Save.get(player), Plot.plotOf(player) -- 3. session + plot
	if not item or not data or not plot then return false end
	if Plot.hostOf(plot) ~= player then return refuse(player, "Only the host can build") end
	if not checkUnlock(player, data, itemId, item) then return false end
	if not inReach(player, plot, itemId) then return refuse(player, "Too far away") end
	local cost = item.cost * Config.PRICE_SCALE -- 7. price from Config, never from client
	if data.cash < cost then return refuse(player, "Not enough cash") end
	data.cash -= cost -- 8. commit atomically, then side effects
	data.owned[itemId] = true
	Plot.reveal(plot, itemId)
	Remotes.StateChanged:FireClient(player, { cash = data.cash, owned = itemId })
	return true
end

function PurchaseService.start()
	Remotes.Buy.OnServerEvent:Connect(PurchaseService.buy)
	Players.PlayerRemoving:Connect(function(p) lastBuy[p] = nil end)
end

return PurchaseService
```

Rules: no `RemoteFunction` that returns cash to the client for trust; no client-sent prices,
positions or quantities; one place mutates cash (`EconomyService`/`Save`); every remote handler
validates type first.

---

## 6. Conveyor (LinearVelocity)

Drops are unanchored parts; each gets a `LinearVelocity` in Line mode along the belt.

```lua
-- server: spawn a drop on a plot's dropper
-- push a drop along the belt with LinearVelocity in Line mode
local function attachMover(drop: BasePart, belt: BasePart)
	local att = Instance.new("Attachment"); att.Parent = drop
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Line
	lv.LineDirection = belt.CFrame.LookVector
	lv.LineVelocity = 8                    -- studs/s
	lv.MaxForce = 2000
	lv.Parent = drop
end

local function spawnDrop(dropper: BasePart, belt: BasePart, value: number)
	local drop = Instance.new("Part")
	drop.Size = Vector3.new(1, 1, 1)
	drop.CFrame = dropper.CFrame * CFrame.new(0, -1.5, 0)
	drop.CanCollide = true
	drop.CollisionGroup = "Drops"          -- drops don't collide with players
	drop:SetAttribute("Value", value)
	attachMover(drop, belt)
	drop.Parent = workspace.Drops
	drop:SetNetworkOwner(nil)              -- server owns: no exploit teleporting drops
	game:GetService("Debris"):AddItem(drop, 20)
end
-- collector: Touched on the end part -> read Attribute, credit plot owner, Destroy drop
```

Simpler alternative for static belts: anchored belt part with
`belt.AssemblyLinearVelocity = belt.CFrame.LookVector * 8` (no per-drop constraint).
Cap live drops per plot (e.g. 60) and pool them; credit income on a timer if drops are only visual.

---

## 7. Plot assignment (claim, validate, release, co-op)

```lua
local plots: { [Model]: { host: Player?, guest: Player? } } = {}

function PlotService.claim(player)              -- auto-claim on PlayerAdded
	for plot, slot in plots do
		if not slot.host then slot.host = player; plot:SetAttribute("Owner", player.UserId); return plot end
	end
	return nil                                    -- server full: show spectator UI
end

function PlotService.plotOf(player)
	for plot, slot in plots do if slot.host == player or slot.guest == player then return plot end end
end
function PlotService.hostOf(plot) return plots[plot] and plots[plot].host end

function PlotService.joinAsGuest(guest, host)   -- RequestPartner remote, validated
	local hostPlot = PlotService.plotOf(host)
	if not hostPlot or plots[hostPlot].host ~= host or plots[hostPlot].guest then return false end
	local own = PlotService.plotOf(guest)
	if own and not PlotService.isUntouched(own) then return false end  -- never wipe progress
	if own then PlotService.release(own) end
	plots[hostPlot].guest = guest
	return true
end

function PlotService.leave(player)               -- PlayerRemoving
	local plot = PlotService.plotOf(player); if not plot then return end
	local slot = plots[plot]
	if slot.guest == player then slot.guest = nil; return end
	-- host left: the builds are the host's save, so never hand them to the guest
	local guest = slot.guest
	slot.guest = nil
	PlotService.release(plot)                     -- clone prefab, clear slot.host
	if guest then PlotService.claim(guest) end    -- guest gets a fresh plot of their own
end
```

Validate every request: caller has a plot, target is a real player, target is a host, slot is
free, both consented (prompt + accept). Plot count: `MaxPlayers / 2` when 2 occupants per plot.
Reset a released plot by cloning the prefab, never by "undoing" parts.

---

