-- Tests purs, hors de Studio : `lune run tests/run` depuis le dossier prototype
local roblox = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")

-- Config utilise Color3 et Vector3 : on les lui fournit
local function load(name)
	local source = fs.readFile("src/shared/" .. name .. ".luau")
	return luau.load(source, {
		debugName = name,
		environment = { Color3 = roblox.Color3, Vector3 = roblox.Vector3 },
		injectGlobals = true,
	})()
end

local Config, FloorMath, GaugeMath = load("Config"), load("FloorMath"), load("GaugeMath")
local RollMath, StrikeMath = load("RollMath"), load("StrikeMath")
math.randomseed(20261229)

local passed, failed = 0, 0
local function check(name, ok, detail)
	if ok then
		passed += 1
	else
		failed += 1
		print("ÉCHEC", name, detail or "")
	end
end
local function near(name, value, expected, tolerance)
	check(name, math.abs(value - expected) <= tolerance, `{value} au lieu de {expected}`)
end

-- Étages et fissures
for _, case in { { 0, 1 }, { 9.9, 1 }, { 10, 2 }, { 999, 2 }, { 1000, 3 }, { 1e9, 3 } } do
	check(`étage à {case[1]}`, FloorMath.floorFor(case[1], Config.Floors) == case[2])
end
for _, case in { { 0, 0 }, { 0.19, 0 }, { 0.2, 1 }, { 0.4, 2 }, { 0.6, 3 }, { 0.8, 4 }, { 1, 4 } } do
	check(`fissure à {case[1]}`, FloorMath.crackLevel(case[1]) == case[2])
end
check("progrès au dernier étage", FloorMath.progress(4000, Config.Floors, Config.BeyondForce) == 0.5)

-- Jauge : parts du temps dans chaque zone
local zones = { 0, 0, 0 }
for i = 0, 99999 do
	zones[GaugeMath.zoneAt(GaugeMath.positionAt(i / 100000 * 2.4, Config.Gauge), Config.Gauge)] += 1
end
near("zone basse", zones[1] / 1000, 50, 0.1)
near("zone milieu", zones[2] / 1000, 38, 0.1)
near("zone parfaite", zones[3] / 1000, 12, 0.1)

-- Un million de tirages contre les tableaux du doc 05
local draws = 1000000
local function measure(name, weights, expected)
	local counts = table.create(#weights, 0)
	for _ = 1, draws do
		counts[RollMath.pick(weights, math.random)] += 1
	end
	for index, value in expected do
		near(`{name} {index}`, counts[index] / draws * 100, value, 0.2)
	end
end
measure("œufs bas", RollMath.rarityWeights(Config.Rarities, 1, 1), { 62, 27, 9, 2, 0 })
measure("œufs milieu", RollMath.rarityWeights(Config.Rarities, 2, 1), { 55, 27, 12.5, 4.5, 1 })
measure("tailles", RollMath.bonusWeights(Config.Sizes, 1, 0.25), { 44.65, 27, 16, 8, 3, 1.1, 0.25 })
measure("mutations", RollMath.bonusWeights(Config.Mutations, 1, 0.25), { 71.5, 17, 8, 2.4, 0.9, 0.2 })
do
	local weights = RollMath.rarityWeights(Config.Rarities, 3, 2)
	local total = 0
	for _, weight in weights do
		total += weight
	end
	near("Légendaire en PARFAIT", weights[5] / total * 100, 2.7, 0.1)
end
near("cote rang 1", 0.4465 * 0.715 * RollMath.oneIn(Config, 1, 1, 1), 3.03, 0.05)
near("cote maximale (millions)", RollMath.oneIn(Config, 8, 7, 6) / 1e6, 20, 0.5)
for rank, entry in Config.Ranks do
	for _ = 1, 50 do
		local found = RollMath.pickRank(Config.Ranks, entry.Rarity, math.random)
		check("rang de la bonne rareté", Config.Ranks[found].Rarity == entry.Rarity, rank)
	end
end

-- Durées : exemples du doc 07
local S, H = Config.Strike, Config.FloorHeight
near("étage 1, Normal", StrikeMath.timeline(S, H, 1, 2, 1, false, false).Finish, 6.1, 1e-6)
near("étage 8, Normal", StrikeMath.timeline(S, H, 8, 2, 1, false, false).Finish, 7.15, 1e-6)
near("étage 12, COLOSSAL muté", StrikeMath.timeline(S, H, 12, 2, 7, true, false).Finish, 9.95, 1e-6)

-- Trajectoire : continue, plafonds dans l'ordre, tailles justes
for floor = 1, 12 do
	for zone = 1, 3 do
		for size = 1, 7 do
			for _, breaks in { false, true } do
				local line = StrikeMath.timeline(S, H, floor, zone, size, false, breaks)
				local name = `é{floor} z{zone} t{size} {breaks}`
				local last, step = 0, 1 / 240
				local smooth, rising = true, true
				for t = line.Climb, line.Reveal, step do
					local height = StrikeMath.heightAt(S, line, t)
					rising = rising and height >= last - 1e-6
					smooth = smooth and height - last <= line.Speed * step + 1e-3
					last = height
				end
				check(name .. " montée continue", smooth and rising)
				near(name .. " sommet", StrikeMath.heightAt(S, line, line.Reveal), line.Height, 1e-3)
				check(name .. " sous le plafond suivant", line.Height + S.EggSize / 2 < floor * H)
				local previous = line.Climb
				for ceiling = 1, floor - 1 do
					local at = StrikeMath.ceilingTime(S, H, line, ceiling)
					check(name .. " plafonds dans l'ordre", at > previous and at < line.Reveal)
					near(name .. " contact", StrikeMath.heightAt(S, line, at) + S.EggSize / 2, ceiling * H, 1e-3)
					previous = at
				end
				check(name .. " taille au départ", StrikeMath.sizeAt(S, line, line.Fall) == 1)
				check(name .. " taille à l'arrivée", StrikeMath.sizeAt(S, line, line.Hatch) == size)
				local side, height, forward = StrikeMath.fallAt(S, line, line.Hatch)
				check(name .. " arrivée", math.abs(side) < 1e-6 and height == 0 and forward == 1)
				local _, top = StrikeMath.fallAt(S, line, line.Fall)
				near(name .. " début de chute", top, line.Height, 1e-3)
			end
		end
	end
end

print(`{passed} vérifications réussies, {failed} échec(s)`)
if failed > 0 then
	error("tests en échec")
end
