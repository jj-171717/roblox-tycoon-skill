# Game feel and visual polish

## 4. Visual polish

### 4.1 Unified lighting (one rig module, applied at boot)
```lua
-- Lighting.Technology is deprecated. In Studio Properties set LightingStyle (Realistic for a
-- natural look, Soft for stylized) and PrioritizeLightingQuality (on for PC-first games).
local Lighting = game:GetService("Lighting")
Lighting.Brightness = 2.5
Lighting.ClockTime = 14.5
Lighting.EnvironmentDiffuseScale = 0.6
Lighting.EnvironmentSpecularScale = 0.8
Lighting.ShadowSoftness = 0.3
Lighting.ExposureCompensation = 0
```
Tycoons read best **bright, saturated, readable** — not horror-dark. Daylight + soft shadows.

### 4.2 Atmosphere + sky
```lua
local atmo = Instance.new("Atmosphere")
atmo.Density = 0.25; atmo.Offset = 0.1; atmo.Haze = 1; atmo.Glare = 0.2
atmo.Color = Color3.fromRGB(199, 220, 255); atmo.Decay = Color3.fromRGB(106, 112, 125)
atmo.Parent = Lighting
```

### 4.3 Post-processing (keep subtle)
```lua
local function add(class, props) local i = Instance.new(class); for k, v in props do i[k] = v end; i.Parent = Lighting; return i end
add("BloomEffect", { Intensity = 0.4, Size = 24, Threshold = 1.2 })
add("ColorCorrectionEffect", { Saturation = 0.12, Contrast = 0.08, Brightness = 0.02 })
add("SunRaysEffect", { Intensity = 0.06, Spread = 0.6 })
```
Avoid DepthOfField on gameplay cameras (hurts readability and mobile).

### 4.4 PBR materials
- `SurfaceAppearance` on MeshParts for hero props (ColorMap, NormalMap, RoughnessMap,
  MetalnessMap). One texture set per prop family; 1024 max, 512 for small props.
- `MaterialVariant` in `MaterialService` for floors/walls/roads (tiled, `StudsPerTile` 4–10).
  Override base material once, not per part.
- Keep a palette: 3–5 brand colours, everything else neutral.

### 4.5 Terrain
Grass + rock edges around plots, water as backdrop. Paint once, keep plots on flat Parts so
building stays deterministic. Decorate the void outside plots: never show baseplate edge.

### 4.6 VFX recipes
```lua
-- fire
{ Texture = "rbxassetid://<fire>", Rate = 30, Lifetime = NumberRange.new(0.4, 0.8),
  Speed = NumberRange.new(2, 4), SpreadAngle = Vector2.new(10, 10), LightEmission = 1,
  Size = NumberSequence.new({NumberSequenceKeypoint.new(0,1.2), NumberSequenceKeypoint.new(1,0)}),
  Color = ColorSequence.new(Color3.fromRGB(255,170,60), Color3.fromRGB(255,60,20)) }
-- smoke
{ Rate = 6, Lifetime = NumberRange.new(2, 4), Speed = NumberRange.new(1, 2), LightEmission = 0,
  Transparency = NumberSequence.new(0.4, 1), Size = NumberSequence.new(2, 6), RotSpeed = NumberRange.new(-20, 20) }
-- rain (attach to a part above the camera, client-side)
{ Rate = 400, Lifetime = NumberRange.new(0.6), Speed = NumberRange.new(60), EmissionDirection = Enum.NormalId.Bottom,
  Size = NumberSequence.new(0.1), Orientation = Enum.ParticleOrientation.FacingCameraWorldUp }
-- purchase burst: Emit(30) once on reveal, Rate = 0
```
Purchase feel = scale-in tween (0.25 s, Back easing) + burst + sound + floating "+$" text.

### 4.7 Mobile gates
```lua
local UIS = game:GetService("UserInputService")
local isMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled
if isMobile then
	-- halve particle Rate, disable SunRays, shorten Atmosphere, cap active emitters
end
```
Budgets: < 1500 draw-relevant parts visible per plot, < 20 active emitters near the player,
StreamingEnabled on, tap targets ≥ 44 px, no hover-only UI.

### 4.8 Realistic look that stays readable
Realism in a tycoon means believable light and materials, not dark or grey. The player must
still read prices and machines at a glance.
1. **Light:** `LightingStyle` Realistic, ClockTime 14–16 (warm afternoon), `ShadowSoftness`
   0.2–0.4, `EnvironmentDiffuseScale`/`EnvironmentSpecularScale` 0.5–1 so PBR picks up the sky.
2. **Sky and air:** a `Sky` with a matching skybox, `Atmosphere` Density 0.2–0.35 and Haze 0.5–2
   for depth. Too much haze washes out the plot.
3. **Materials:** every big surface gets a `MaterialVariant` (floors, walls, roads) and hero props
   get `SurfaceAppearance` (colour, normal, roughness, metalness). No plain SmoothPlastic on large
   areas. Add wear: dirt decals at the base of machines, scuffs on floors.
4. **Scale:** doors about 7 studs, railings about 3.5, consistent part sizes. Wrong scale breaks
   realism faster than missing textures.
5. **Light sources:** machines and lamps get `PointLight`/`SurfaceLight` with `Shadows` only on a
   few hero lights; keep the rest shadowless.
6. **Post:** subtle `ColorCorrection` (Saturation ≤ 0.15, Contrast ≤ 0.1) and `Bloom` with a high
   Threshold. No `DepthOfField` on gameplay cameras.
7. **Phones first:** `StreamingEnabled` on, `RenderFidelity` Automatic on meshes, fewer shadowed
   lights, and the §4.7 mobile gate. Check 60 fps on a mid phone before adding detail.

---

## A. Juice — exact numbers for every purchase

```lua
-- shared/Juice.luau (client). Call Juice.purchase(model, amount) when the server confirms a buy.
local TweenService = game:GetService("TweenService")
local Juice = {}

local POP = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

function Juice.purchase(model: Model, amount: number)
	-- 1. scale-in: start at 60 % and pop to 100 % (ScaleTo exists on Model)
	local final = model:GetScale()
	model:ScaleTo(final * 0.6)
	local v = Instance.new("NumberValue"); v.Value = final * 0.6
	v.Changed:Connect(function(s) model:ScaleTo(s) end)
	TweenService:Create(v, POP, { Value = final }):Play()
	task.delay(0.3, function() v:Destroy(); model:ScaleTo(final) end)
	-- 2. burst: 30 particles once (emitter authored on the model's PrimaryPart, Rate = 0)
	local e = model.PrimaryPart and model.PrimaryPart:FindFirstChildOfClass("ParticleEmitter")
	if e then e:Emit(30) end
	-- 3. sound: one short "purchase" sound, the same everywhere (brand sound)
	-- 4. floating "-$price" or "+$income/s" text, rises 3 studs and fades over 0.8 s
end

return Juice
```

| Moment | Feel |
|---|---|
| Purchase | 0.2–0.3 s Back pop, 20–40 particles, brand sound, floating number |
| Cash counter | rolls up over 0.3 s, never jumps; pulses at big milestones (1K, 1M, 1B) |
| Payout | small floating "+$" above the station, max 1 per station per second |
| Can afford next | button glows and bobs; a soft "ding" once, not on every tick |
| Big unlock | 0.5 s camera ease toward it (never take control longer than 1 s) |

## B. Always-visible next goal

People speed up when a goal is close (the goal-gradient effect).
- A HUD progress bar to the next unlock or rebirth: "Next: Candy Factory 78 %".
- Locked items shown as grey silhouettes with their price on the plot, so the future is visible.
- A beam or arrow from the player to the next affordable button (hide it after the first 5 buys
  unless the player stands still for 10 s).
- At 80 % of a price, start a gentle pulse on that button: "almost there".

## C. Fun — something to do besides waiting

Waiting is the #1 tycoon complaint. Give players things to do:
1. **Active earning:** tap a station to boost it, carry or sort items, collect a dropped bonus.
   Tune active play to 1.5–2x idle income, never 10x (idle must still feel fine).
2. **Surprise events (free, variable rewards):** a golden drop worth x10 (about 2 % per drop),
   a payout "crit", a rare visitor with a bonus, a short weather event. A few per session.
3. **Mystery crates for in-game cash only,** with odds shown. Never Robux (`monetisation.md`).
4. **Choices that matter:** two upgrade paths (faster vs richer) and decoration/layout choices,
   so every plot feels like *mine*.
5. **Co-op tasks:** jobs that go better with two players (one carries, one sorts). Fun, and a
   reason to invite friends, which brings free players.
6. **A mini obby or parkour route** to a bonus chest on the plot or in the lobby.

**The fun test:** set income to 0 for 2 minutes. Would a 10-year-old keep playing? If not, the
core action isn't fun yet. Fix that before you add content.
