--!strict
-- Run-1 economy simulator. Edit CONFIG, then: lune run sim.luau
-- Strategy: buy the next chain station the moment it is affordable (the fastest a player can go).
-- Prints every wait, the run length, and flags any wait over TARGET_MAX_WAIT.

local CONFIG = {
	STARTING_CASH = 50,
	TARGET_MAX_WAIT = 180, -- seconds; no single wait in run 1 should exceed this
	REBIRTH_MULT = 1.8, -- income multiplier after the first rebirth
	-- price / incomePerSec per station, in chain order. Example: geometric, payback 15 s -> ~2.5 min.
	stations = (function()
		local list = {}
		for i = 1, 14 do
			local price = math.floor(50 * 1.75 ^ (i - 1))
			local payback = 15 + 10 * (i - 1) -- seconds for a station to pay for itself
			table.insert(list, { name = "Station " .. i, price = price, incomePerSec = price / payback })
		end
		return list
	end)(),
}

type Station = { name: string, price: number, incomePerSec: number }
type Step = { name: string, wait: number, at: number }

-- seconds of income needed before a station is affordable (0 if already)
local function waitFor(s: Station, cash: number, income: number): number
	if cash >= s.price then
		return 0
	end
	assert(income > 0, "cannot afford " .. s.name .. " with zero income: raise STARTING_CASH")
	return (s.price - cash) / income
end

local function run(stations: { Station }, startCash: number, mult: number): ({ Step }, number)
	local cash, income, t = startCash, 0, 0
	local steps: { Step } = {}
	for _, s in stations do
		local wait = waitFor(s, cash, income)
		cash += income * wait - s.price
		t += wait
		income += s.incomePerSec * mult
		table.insert(steps, { name = s.name, wait = wait, at = t })
	end
	return steps, t
end

local function fmt(sec: number): string
	return string.format("%d:%02d", math.floor(sec / 60), math.floor(sec % 60))
end

-- self-check: one station, 10 income/s after the first buy, second costs 100 -> 10 s wait
do
	local steps, total =
		run({ { name = "a", price = 10, incomePerSec = 10 }, { name = "b", price = 100, incomePerSec = 1 } }, 10, 1)
	assert(math.abs(steps[2].wait - 10) < 1e-9 and math.abs(total - 10) < 1e-9, "sim self-check failed")
end

local steps, total = run(CONFIG.stations, CONFIG.STARTING_CASH, 1)
local worst = 0
print("station            wait    at")
for _, s in steps do
	worst = math.max(worst, s.wait)
	local flag = s.wait > CONFIG.TARGET_MAX_WAIT and "  <-- over target" or ""
	print(string.format("%-16s %6s %6s%s", s.name, fmt(s.wait), fmt(s.at), flag))
end
local _, rebuild = run(CONFIG.stations, CONFIG.STARTING_CASH, CONFIG.REBIRTH_MULT)
print(
	string.format(
		"\nrun 1: %s   longest wait: %s   rebuild after rebirth (x%.2f): %s",
		fmt(total),
		fmt(worst),
		CONFIG.REBIRTH_MULT,
		fmt(rebuild)
	)
)

-- CI gate: a wait over target fails the run
if worst > CONFIG.TARGET_MAX_WAIT then
	require("@lune/process").exit(1)
end
