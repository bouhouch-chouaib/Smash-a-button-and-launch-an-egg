--!strict
-- La frappe, seconde par seconde (docs/07 §1). Tout se déduit du temps `t` : aucune attente, aucune tâche en fond.
-- `Scene.step` avance le temps ; les instants marquants sont une liste d'actions jouées une seule fois.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local StrikeMath = require(Shared.StrikeMath)
local Animal = require(script.Parent.Animal)
local Audio = require(script.Parent.Audio)
local Egg = require(script.Parent.Egg)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Tube = require(script.Parent.Tube)

local Scene = {}

local S = Config.Strike
local W = Config.World
local C = Config.Colors
local H = Config.FloorHeight

type Shot = (t: number) -> (Vector3, Vector3) -- position, point regardé
type Event = { time: number, run: () -> () }

local egg: Egg.Egg
local active = false
local time = 0
local result: any = nil
local line: StrikeMath.Timeline
local events: { Event } = {}
local cursor = 1
local shot: Shot
local previousShot: Shot?
local blend, blendTime = 1, 0.001
local shake = 0
local shellPulse = -10
local skipped = false
local cardShown = false
local rise = CFrame.identity -- rotation de l'œuf pendant la montée
local landed = Vector3.zero
local random = Random.new()
Scene.speed = 1
Scene.holdAt = nil :: number? -- essais : arrêt sur image à cet instant

function Scene.init(parent: Instance)
	egg = Egg.new(parent)
end

function Scene.isActive(): boolean
	return active
end

function Scene.isHeld(): boolean
	return active and Scene.holdAt ~= nil and time >= Scene.holdAt
end

function Scene.time(): number?
	return if active then time else nil
end

----------------------------------------------------------------------------------------------------
-- Caméra

local FOV = 78
function Scene.padShot(): (Vector3, Vector3)
	return Vector3.new(9, 4, 89), Vector3.new(0, 57, 0)
end

local function cut(to: Shot, duration: number)
	previousShot = if duration > 0 then shot else nil
	shot = to
	blend, blendTime = 0, math.max(duration, 0.001)
end

local function camera(t: number, dt: number)
	local position, look = shot(t)
	blend = math.min(blend + dt / blendTime, 1)
	if previousShot and blend < 1 then
		local fromPosition, fromLook = previousShot(t)
		local s = blend * blend * (3 - 2 * blend)
		position, look = fromPosition:Lerp(position, s), fromLook:Lerp(look, s)
	end
	shake = math.max(shake - dt * 3.2, 0)
	local jolt = Vector3.new(random:NextNumber(-1, 1), random:NextNumber(-1, 1), 0) * shake * shake
	position = Vector3.new(position.X, math.max(position.Y, 1.2), position.Z)
	local current = workspace.CurrentCamera
	current.CameraType = Enum.CameraType.Scriptable
	current.FieldOfView = FOV
	current.CFrame = CFrame.lookAt(position, look) * CFrame.new(jolt)
	current.Focus = CFrame.new(look)
end

----------------------------------------------------------------------------------------------------
-- Où est l'œuf

local function rarityScale(t: number): number
	local burst = line.Reveal + S.RevealBurst
	if t < burst then
		return 1
	end
	local target = Config.Rarities[result.rarity].Scale
	local s = math.min((t - burst) / 0.22, 1)
	-- Dépasse sa taille puis revient
	return 1 + (target - 1) * s + math.sin(s * math.pi) * 0.28
end

local function diameter(t: number): number
	local size = StrikeMath.sizeAt(S, line, t)
	local grown = Config.Sizes[size].Egg
	if size > 1 then
		local since = t - StrikeMath.bounceTime(S, line, size)
		local before = Config.Sizes[size - 1].Egg
		local s = math.clamp(since / 0.14, 0, 1)
		grown = before + (grown - before) * s + math.sin(s * math.pi) * 0.18
	end
	return S.EggSize * rarityScale(t) * grown
end

local function finalDiameter(): number
	return S.EggSize * Config.Rarities[result.rarity].Scale * Config.Sizes[result.size].Egg
end

local function eggAt(t: number): Vector3
	if t < line.Launch then
		return W.Cup + Vector3.new(0, 2.6 + math.sin(t * 40) * 0.05, 0)
	elseif t < line.Climb then
		-- De la coupelle au bas du tube, en passant sous l'arche
		local s = (t - line.Launch) / (line.Climb - line.Launch)
		local from = W.Cup + Vector3.new(0, 2.6, 0)
		local middle = Vector3.new(2, 1.5, 6)
		local to = Vector3.new(0, W.Foot, 0)
		return from:Lerp(middle, s):Lerp(middle:Lerp(to, s), s)
	elseif t < line.Fall then
		return Vector3.new(0, W.Foot + StrikeMath.heightAt(S, line, t), 0)
	end
	local radius = diameter(t) / 2
	local side, height, forward = StrikeMath.fallAt(S, line, t)
	local reach = math.max(W.Half - 1 - radius, 0)
	local from = W.Foot * (1 - forward)
	return Vector3.new(
		side * reach + landed.X * forward,
		from + height + radius * forward + math.sin(forward * math.pi) * 3,
		landed.Z * forward
	)
end

----------------------------------------------------------------------------------------------------
-- Plans

local function impactShot(): (Vector3, Vector3)
	return Vector3.new(-10, 2, 64.5), Vector3.new(1.5, 5, 49)
end

local function climbShot(t: number): (Vector3, Vector3)
	local at = eggAt(t)
	return at + Vector3.new(6, -13, 13.5), at + Vector3.new(0, 5, 0)
end

local function breachShot(t: number): (Vector3, Vector3)
	local at = eggAt(t)
	return at + Vector3.new(4.5, -7, 13), at + Vector3.new(0, 2, 0)
end

local function apexShot(t: number): (Vector3, Vector3)
	local at = eggAt(t)
	local near = 16 - math.clamp((t - line.Apex) / S.Apex, 0, 1) * 3
	if t > line.Reveal + S.RevealBurst then
		near = 13 + 4.5 * math.min((t - line.Reveal - S.RevealBurst) / 0.15, 1)
	end
	return at + Vector3.new(0, -3.5, near), at + Vector3.new(0, 1.2, 0)
end

local function fallShot(t: number): (Vector3, Vector3)
	local at = eggAt(t)
	local size = diameter(t)
	local center = Vector3.new(at.X * 0.35, at.Y, 0)
	return center + Vector3.new(-2, 11 + size * 0.75, 15), center + Vector3.new(0, -5, 0)
end

-- Recul nécessaire pour tout montrer, œuf ou animal
local function groundShot(): (Vector3, Vector3)
	local tall = math.max(finalDiameter() * 1.1, Animal.SIZE * Config.Sizes[result.size].Scale * 1.25)
	local back = math.max(15, tall * 0.95)
	-- Par la gauche du joueur ; l'animal un peu à gauche de l'image, la fiche se pose à droite
	return Vector3.new(landed.X - 3 - tall * 0.5, 5 + tall * 0.22, W.LandEdge + 2 + back),
		Vector3.new(landed.X + 3 + tall * 0.35, tall * 0.42, landed.Z)
end

----------------------------------------------------------------------------------------------------
-- Actions

local function at(when: number, run: () -> ())
	table.insert(events, { time = when, run = run })
end

local function showCard()
	cardShown = true
	Hud.skip.Visible = false
	Hud.hush()
	Audio.play("card_in")
	Hud.showCard(result)
end

local function popAnimal()
	Egg.hide(egg)
	Animal.setup(result.rank, result.mutation)
	Audio.play(if result.rarity >= 4 or result.size >= 5 then "reveal_big" else "reveal_common")
	if result.mutation > 1 then
		local mutation = Config.Mutations[result.mutation]
		Audio.play("mutation")
		Hud.announce(mutation.Name .. " !", mutation.Color)
		Fx.burst({
			count = 16,
			at = landed,
			color = mutation.Color,
			speed = 30,
			lift = 20,
			size = 1.1,
			life = 0.9,
			neon = true,
		})
		if result.mutation == 6 then
			Tube.lightWhite(0.5)
		end
	end
end

-- L'œuf change de matière, exactement quand le verre éclate
local function enterFloor(floor: number, t: number)
	Egg.setShell(egg, floor)
	shellPulse = t
	Tube.lightFloor(floor, 0.25)
	Tube.hidePreview(floor)
	local look = Config.Floors[floor]
	Fx.burst({ count = 10, at = eggAt(t), color = look.Light, speed = 22, size = 1, life = 0.5, gravity = 40 })
	Audio.play("shell_swap")
	Hud.announce(look.Name, look.Light)
	at(t + 0.45, Hud.hush)
end

local function planClimb()
	at(line.Climb - 0.05, function()
		Audio.windTo(0.8)
		Hud.setBars(true)
	end)
	at(line.Climb + 0.02, function()
		enterFloor(1, line.Climb + 0.02)
	end)
	for ceiling = 1, result.floor - 1 do
		local when = StrikeMath.ceilingTime(S, H, line, ceiling)
		local breached = line.BreachAt ~= nil and ceiling == result.floor - 1
		at(when, function()
			Tube.breakCeiling(ceiling)
			Audio.note(ceiling)
			Audio.play(if breached then "ceiling_break" else "glass")
			shake = if breached then 1.1 else 0.45
			if breached then
				Hud.flash(0.45, 0.25)
				Hud.announce("PLAFOND BRISÉ !", C.Signature, 170)
				Egg.setShell(egg, ceiling + 1)
				shellPulse = when
				Tube.lightFloor(ceiling + 1, 0.25)
				Tube.hidePreview(ceiling + 1)
				Audio.windTo(0.8)
				cut(climbShot, 0.3)
				at(when + 0.55, function()
					enterFloor(ceiling + 1, when + 0.55)
				end)
			else
				enterFloor(ceiling + 1, when)
			end
		end)
	end
	-- Première percée : il bute, pousse, le verre se fend, silence, il éclate
	local breach = line.BreachAt
	if breach then
		local ceiling = result.floor - 1
		at(breach, function()
			cut(breachShot, 0.2)
			shake = 0.7
			Audio.windTo(0)
			Audio.play("ceiling_crack")
			Hud.hush()
		end)
		for step = 1, 5 do
			at(breach + step * 0.28, function()
				Tube.setCracks(ceiling, 5) -- le dernier état n'existe qu'ici
				shake = 0.35 + step * 0.06
				Audio.play("ceiling_crack", 0.9 + step * 0.08)
			end)
		end
		at(breach + S.Breach - 0.35, Audio.hush)
	end
end

local function planReveal()
	local rarity = Config.Rarities[result.rarity]
	at(line.Apex - 0.15, function()
		cut(apexShot, 0.35)
	end)
	at(line.Apex + 0.1, function()
		Audio.windTo(0.25)
		Hud.hush()
		egg.trail.Enabled = false
	end)
	if result.zone == 3 then
		at(line.Apex + S.Brake * 0.9, function()
			Audio.play("apex_tap")
			Fx.burst({
				kind = "Shard",
				count = 3,
				at = Vector3.new(0, W.Foot + line.Height + S.EggSize / 2, 0),
				color = C.Glass,
				speed = 8,
				size = 1.2,
				life = 0.6,
			})
		end)
	end
	at(line.Reveal, function()
		Audio.windTo(0)
		Audio.hush()
		Tube.lightDark(if result.rarity == 5 then 0.6 else 0.22, 0.08)
	end)
	at(line.Reveal + S.RevealBurst, function()
		Egg.setRarity(egg, result.rarity)
		egg.light.Color = rarity.Color
		egg.light.Brightness = result.rarity * 0.3
		Audio.play("rarity_" .. result.rarity)
		Tube.lightDark(0, if result.rarity == 5 then 0.35 else 0.15)
		Hud.announce(rarity.Name, rarity.Color, 130 + result.rarity * 12)
		shake = 0.2 + result.rarity * 0.14
		if result.rarity >= 4 then
			Hud.flash(0.3, 0.3)
		end
		Fx.burst({
			count = 8 + result.rarity * 4,
			at = eggAt(line.Reveal),
			color = rarity.Color,
			speed = 24 + result.rarity * 4,
			size = 0.9,
			life = 0.7,
			gravity = 20,
			neon = true,
		})
	end)
	at(line.Reveal + S.SkipFrom, function()
		Hud.skip.Visible = true
		Audio.play("egg_drop")
	end)
end

local function planFall()
	at(line.Fall, function()
		cut(fallShot, 0.18)
		egg.trail.Color = ColorSequence.new(Config.Rarities[result.rarity].Color)
		egg.trail.Enabled = true
		Hud.hush()
	end)
	for bounce = 1, line.Bounces do
		local when = StrikeMath.bounceTime(S, line, bounce)
		at(when, function()
			Audio.bounce(bounce)
			Egg.setCracks(egg, bounce, C.Ink)
			shake = 0.3 + bounce * 0.07
			local side = if bounce % 2 == 1 then 1 else -1
			local place = Vector3.new(side * (W.Half - 1), eggAt(when).Y, 0)
			Fx.burst({ count = 8, at = place, color = C.Signature, speed = 20, size = 0.7, life = 0.4, neon = true })
			-- Le premier rebond n'annonce rien : la taille part de Normal
			if bounce > 1 then
				Hud.announce(Config.Sizes[bounce].Name .. " !", C.Signature, 120 + bounce * 14)
			end
		end)
	end
	at(line.Hatch - S.LastLeg, function()
		cut(groundShot, 0.12)
		Tube.lightNormal(0.2)
	end)
end

local function planHatch()
	local mutation = Config.Mutations[result.mutation]
	local start = line.Hatch
	at(start, function()
		egg.trail.Enabled = false
		Audio.windTo(0)
		Audio.play(if result.size >= 4 then "egg_land_big" else "egg_land")
		shake = 0.5 + result.size * 0.1
		Hud.hush()
		Fx.burst({
			count = 18,
			at = Vector3.new(landed.X, 0.6, landed.Z),
			color = C.Cream,
			speed = 18 + finalDiameter(),
			lift = 10,
			flat = true,
			size = 1.2 + result.size * 0.25,
			life = 0.7,
			gravity = 30,
		})
	end)
	at(start + 0.2, function()
		Audio.play("egg_tense")
		Egg.setCracks(egg, 7, if result.mutation > 1 then mutation.Color else C.Signature)
	end)
	at(start + S.Crack, Audio.hush)
	at(start + S.Burst, function()
		Audio.play("hatch_blast")
		shake = 0.7 + result.size * 0.06
		Fx.burst({
			count = 9,
			at = landed,
			area = Vector3.one * finalDiameter() * 0.25,
			color = Config.Floors[result.floor].Light,
			speed = 26 + finalDiameter(),
			lift = 18,
			size = finalDiameter() * 0.3,
			life = 1,
		})
		popAnimal()
	end)
	at(start + S.Card, showCard)
end

-- Le temps des actions peut dépasser l'image en cours : elles sont rejouées dans l'ordre
local function runEvents()
	while events[cursor] and events[cursor].time <= time do
		local event = events[cursor]
		cursor += 1
		local count = #events
		event.run()
		if #events > count then
			-- Une action en a prévu d'autres : on retrie ce qui reste
			local rest = table.move(events, cursor, #events, 1, {})
			table.sort(rest, function(a, b)
				return a.time < b.time
			end)
			table.move(rest, 1, #rest, cursor, events)
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Pilotage

local ZONE_SOUNDS = { "gauge_stop_low", "gauge_stop_mid", "gauge_stop_perfect" }

-- Début immédiat, avant la réponse du serveur : le marteau attend en haut si elle tarde
function Scene.begin(zone: number)
	active = true
	time = 0
	result = nil
	skipped = false
	cardShown = false
	events = {}
	cursor = 1
	shake = 0
	shellPulse = -10
	shot = Scene.padShot
	previousShot = nil
	Animal.hide()
	Egg.setShell(egg, 0)
	Egg.setRarity(egg, 0)
	Egg.setCracks(egg, 0, C.Ink)
	egg.trail.Color = ColorSequence.new(C.Signature)
	Audio.play(ZONE_SOUNDS[zone])
	if zone == 3 then
		Hud.announce("PARFAIT !", C.Signature)
	end
	cut(impactShot, 0.25)
end

function Scene.setResult(value: any)
	result = value
	line = StrikeMath.timeline(S, H, value.floor, value.zone, value.size, value.mutation > 1, value.breaks)
	local reach = math.max(finalDiameter(), Animal.SIZE * Config.Sizes[value.size].Scale) / 2
	-- Petit : à gauche du socle, sinon le bouton le cache. Géant : au centre, devant la machine.
	local aside = -(8 + reach) * math.clamp((9 - reach) / 4, 0, 1)
	landed = Vector3.new(aside, finalDiameter() / 2, W.LandEdge - reach)
	local perfect = value.zone == 3

	at(S.Hush, function()
		Audio.hush()
		Tube.bulbsAll(false)
		Hud.hush()
	end)
	at(S.Drop, function()
		Audio.play("hammer_whoosh")
	end)
	at(S.Impact, function()
		Audio.play("strike_hit")
		Tube.bulbsAll(true)
		shake = if perfect then 1.3 else 0.9
		local place = W.Button + Vector3.new(0, 1.5, 0)
		Fx.burst({
			count = 16,
			at = place,
			color = C.Cream,
			speed = 30,
			lift = 9,
			flat = true,
			size = 1.3,
			life = 0.6,
			gravity = 30,
		})
		Fx.burst({
			count = 12,
			at = place,
			color = C.Signature,
			speed = 32,
			lift = 16,
			size = 0.6,
			life = 0.6,
			neon = true,
		})
		if perfect then
			Audio.play("strike_perfect")
			Hud.flash(0.35, 0.2)
			Hud.announce("PARFAIT !", C.Signature, 190)
			Fx.burst({
				count = 14,
				at = place,
				color = C.White,
				speed = 12,
				lift = 55,
				size = 0.9,
				life = 0.8,
				neon = true,
			})
		end
	end)
	at(line.Launch, function()
		Audio.play("egg_launch")
		egg.trail.Enabled = true
		cut(climbShot, 0.45)
	end)
	planClimb()
	planReveal()
	planFall()
	planHatch()
	table.sort(events, function(a, b)
		return a.time < b.time
	end)
end

function Scene.canSkip(): boolean
	return active and not skipped and result ~= nil and time >= line.Reveal + S.SkipFrom and time < line.Hatch + S.Burst
end

-- PASSER : droit à l'animal et sa fiche
function Scene.skip()
	skipped = true
	time = line.Hatch + S.Burst
	events = {}
	cursor = 1
	Audio.windTo(0)
	Audio.hush()
	Fx.clear()
	Hud.hush()
	Hud.setBars(false)
	Tube.lightNormal(0.1)
	cut(groundShot, 0)
	popAnimal()
	Audio.play("hatch_blast")
	at(time + 0.35, showCard)
end

function Scene.wasSkipped(): boolean
	return skipped
end

-- La fiche est là et les contrôles sont rendus
function Scene.isDone(): boolean
	return active and cardShown and time >= (if skipped then line.Hatch + S.Burst + 0.5 else line.Finish)
end

function Scene.cardAge(): number
	return if cardShown then time - (line.Hatch + S.Card) else 0
end

-- Rend tout dans l'état de repos, quoi qu'il se soit passé
function Scene.stop()
	active = false
	events = {}
	cursor = 1
	Audio.windTo(0)
	Egg.hide(egg)
	Egg.setCracks(egg, 0, C.Ink)
	Animal.hide()
	Hud.hush()
	Hud.hideCard()
	Hud.setBars(false)
	Hud.skip.Visible = false
	Tube.lightNormal(0.2)
end

-- Œuf blanc qui frémit dans la coupelle, entre deux frappes
function Scene.renderIdle(clock: number)
	Egg.setShell(egg, 0)
	Egg.setRarity(egg, 0)
	local wobble = math.max(math.sin(clock * 2.2), 0) ^ 6 * math.sin(clock * 45) * 0.09
	Egg.render(egg, CFrame.new(W.Cup + Vector3.new(0, 2.6, 0)) * CFrame.Angles(0, 0, wobble), S.EggSize, Vector3.one, 0)
end

-- Enfoncement du bouton, 0 à 1
function Scene.buttonPress(): number
	if not active or time < S.Impact then
		return 0
	end
	return math.max(1 - (time - S.Impact) / 0.9, 0)
end

local function renderEgg(t: number)
	local place = eggAt(t)
	local size = diameter(t)
	local squash = Vector3.one
	local rotation = CFrame.identity
	if t < line.Climb then
		rotation = CFrame.Angles(-math.max(t - line.Launch, 0) * 9, 0, 0)
	elseif t < line.Reveal then
		-- Tourne en montant, se redresse au sommet, puis tremble de plus en plus
		local calm = math.clamp((t - line.Apex) / S.Brake, 0, 1)
		local spin = (t - line.Climb) * 7 * (1 - calm) ^ 2
		rise = CFrame.Angles(0, spin, 0)
		local nervous = math.clamp((t - line.Apex - S.Brake) / (S.Apex - S.Brake), 0, 1)
		rotation = rise * CFrame.Angles(0, 0, math.sin(t * 70) * 0.13 * nervous)
		local breach = line.BreachAt
		if breach and t > breach and t < breach + S.Breach then
			-- Il pousse contre le verre, écrasé
			local push = math.min((t - breach) / 0.15, 1)
			local quiet = t > breach + S.Breach - 0.35
			squash = Vector3.new(1 + 0.12 * push, 1 - 0.12 * push, 1 + 0.12 * push)
			place += Vector3.new(if quiet then 0 else math.sin(t * 80) * 0.12, size * 0.06 * push, 0)
		end
	elseif t < line.Fall then
		rotation = CFrame.Angles(math.clamp((t - line.Reveal - S.SkipFrom) / 0.15, 0, 1) * 0.5, 0, 0)
	elseif t < line.Hatch then
		rotation = CFrame.Angles((t - line.Fall) * 6, 0, 0)
	else
		local since = t - line.Hatch
		local flat = math.max(1 - since / 0.2, 0) * 0.35
		squash = Vector3.new(1 + flat, 1 - flat, 1 + flat)
		place = Vector3.new(landed.X, size / 2 * (1 - flat), landed.Z)
		if since > 0.2 and since < S.Crack then
			rotation = CFrame.Angles(0, 0, math.sin(t * 75) * 0.1)
		elseif since >= S.Crack then
			squash = Vector3.one * (1 + (since - S.Crack) * 0.6)
		end
	end
	local pulse = math.clamp(1 - (t - shellPulse) / 0.18, 0, 1)
	if t >= shellPulse then
		size *= 1 + pulse * 0.28
	end
	Egg.render(egg, CFrame.new(place) * rotation, size, squash, t * 4)
end

local function renderAnimal(t: number)
	local since = t - line.Hatch - S.Burst
	local scale = Config.Sizes[result.size].Scale
	local grow = math.min(since / 0.16, 1)
	local jump = if since < 0.38 then math.sin(since / 0.38 * math.pi) * (3 + scale * 2) else 0
	local land = math.clamp(1 - math.abs(since - 0.44) / 0.09, 0, 1) * 0.18
	local breathe = math.sin(t * 4) * 0.015
	local squash = Vector3.new(1 + land, 1 - land + breathe, 1 + land)
	Animal.render(
		CFrame.new(landed.X, jump, landed.Z) * CFrame.Angles(0, -0.25, 0),
		scale * (0.2 + 0.8 * grow),
		squash,
		t
	)
end

-- Une image. Renvoie false tant que le marteau attend la réponse du serveur.
function Scene.step(dt: number): boolean
	local nextTime = time + dt * Scene.speed
	if Scene.holdAt then
		nextTime = math.max(math.min(nextTime, Scene.holdAt), time)
	end
	if not result then
		time = math.min(nextTime, S.Hush)
		camera(time, dt)
		Egg.render(egg, CFrame.new(W.Cup + Vector3.new(0, 2.6, 0)), S.EggSize, Vector3.one, 0)
		return false
	end
	time = nextTime
	runEvents()
	if time < line.Hatch + S.Burst then
		renderEgg(time)
		if time > line.Launch and time < line.Reveal then
			Tube.bulbsRun(eggAt(time).Y + 14)
		end
	else
		renderAnimal(time)
	end
	camera(time, dt * Scene.speed)
	return true
end

return Scene
