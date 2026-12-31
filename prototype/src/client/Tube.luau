--!strict
-- Ce que chaque joueur dessine dans la tour : plafonds de verre, fissures, ampoules, lumière de l'étage.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local Egg = require(script.Parent.Egg)
local Fx = require(script.Parent.Fx)

local Tube = {}

local W = Config.World
local C = Config.Colors
local FLOORS = #Config.Floors
local CRACK_STATES = 5
local GLASS = 0.55

type Ceiling = { slabs: { Part }, cracks: { { Part } }, level: number, broken: boolean }
local ceilings: { Ceiling } = {}
local previews: { { BasePart } } = {}
local bulbs: { { part: Part, height: number, lit: boolean? } } = {}
local correction: ColorCorrectionEffect
Tube.speed = 1

function Tube.ceilingY(index: number): number
	return W.Foot + index * Config.FloorHeight
end

local function part(parent: Instance, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material): Part
	local instance = Instance.new("Part")
	instance.Size = size
	instance.CFrame = cf
	instance.Color = color
	instance.Material = material
	instance.Anchored = true
	instance.CanCollide = false
	instance.CanQuery = false
	instance.CanTouch = false
	instance.CastShadow = false
	instance.Parent = parent
	return instance
end

-- Une fissure : une ligne brisée qui part du centre
local function crackLines(parent: Instance, y: number, state: number, random: Random, color: Color3): { Part }
	local lines = {}
	for branch = 1, 3 do
		local angle = (state * 0.77 + branch / 3) * math.pi * 2
		local at = Vector3.new(0, y, 0)
		for _ = 1, 2 + math.ceil(state / 2) do
			local length = random:NextNumber(3, 4.6)
			local finish = at + Vector3.new(math.cos(angle), 0, math.sin(angle)) * length
			local size = Vector3.new(0.34, 0.2, length)
			table.insert(lines, part(parent, size, CFrame.lookAt((at + finish) / 2, finish), color, Enum.Material.Neon))
			at = finish
			angle += random:NextNumber(-0.7, 0.7)
		end
	end
	return lines
end

function Tube.init(parent: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "Tube"
	folder.Parent = parent
	local random = Random.new(7)
	for index = 1, FLOORS do
		local y = Tube.ceilingY(index)
		local slabs = {}
		for column = -1, 1 do
			for row = 0, 1 do
				local size = Vector3.new(W.Hole * 2 / 3 - 0.15, 1, W.Hole - 0.15)
				local place = Vector3.new(column * W.Hole * 2 / 3, y + 0.5, (row - 0.5) * W.Hole)
				local slab = part(folder, size, CFrame.new(place), C.Glass, Enum.Material.SmoothPlastic)
				slab.Transparency = GLASS
				table.insert(slabs, slab)
			end
		end
		local above = Config.Floors[index + 1]
		local glow = Color3.new(1, 1, 1):Lerp(if above then above.Light else C.Signature, 0.25)
		local cracks = {}
		for state = 1, CRACK_STATES do
			cracks[state] = crackLines(folder, y - 0.12, state, random, glow)
			for _, line in cracks[state] do
				line.Transparency = 1
			end
		end
		ceilings[index] = { slabs = slabs, cracks = cracks, level = 0, broken = false }
		-- Ce que l'œuf deviendra, juste derrière le verre
		if above then
			previews[index] = Egg.display(folder, index + 1, CFrame.new(8, y + 6.5, 4), 8)
		end
	end
	-- Ampoules : deux colonnes sur les arêtes de devant
	for index = 0, FLOORS * 7 + 1 do
		local height = 3 + index * (W.Foot + FLOORS * Config.FloorHeight - 6) / (FLOORS * 7 + 1)
		for _, side in { -1, 1 } do
			local place = CFrame.new(side * (W.Half + 1.6), height, W.Half + 1.6)
			local bulb = part(folder, Vector3.one * 2.2, place, C.BulbOff, Enum.Material.SmoothPlastic)
			table.insert(bulbs, { part = bulb, height = height })
		end
	end
	correction = Instance.new("ColorCorrectionEffect")
	correction.Name = "StrikeLight"
	correction.Parent = Lighting
end

local function setBulb(bulb: any, lit: boolean)
	if bulb.lit ~= lit then
		bulb.lit = lit
		bulb.part.Color = if lit then C.Signature else C.BulbOff
		bulb.part.Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
end

function Tube.bulbsAll(lit: boolean)
	for _, bulb in bulbs do
		setBulb(bulb, lit)
	end
end

-- Attente : une lueur monte doucement
function Tube.bulbsBreathe(clock: number)
	for _, bulb in bulbs do
		setBulb(bulb, (bulb.height / 28 - clock * 1.1) % 3 < 1)
	end
end

-- Les ampoules courent vers le haut, devant l'œuf
function Tube.bulbsRun(height: number)
	for _, bulb in bulbs do
		setBulb(bulb, bulb.height <= height)
	end
end

function Tube.setCracks(index: number, level: number)
	local ceiling = ceilings[index]
	if not ceiling or ceiling.level == level then
		return
	end
	ceiling.level = level
	for state, lines in ceiling.cracks do
		for _, line in lines do
			line.Transparency = if state <= level and not ceiling.broken then 0 else 1
		end
	end
end

-- L'œuf entre dans l'étage : la coquille exposée s'efface, il n'en reste qu'une à l'image
function Tube.hidePreview(floor: number)
	for _, piece in previews[floor - 1] or {} do
		piece.Transparency = 1
	end
end

function Tube.breakCeiling(index: number)
	local ceiling = ceilings[index]
	if not ceiling or ceiling.broken then
		return
	end
	ceiling.broken = true
	for _, slab in ceiling.slabs do
		slab.Transparency = 1
	end
	for _, lines in ceiling.cracks do
		for _, line in lines do
			line.Transparency = 1
		end
	end
	Fx.burst({
		kind = "Shard",
		count = 12,
		at = Vector3.new(0, Tube.ceilingY(index), 0),
		area = Vector3.new(9, 0.5, 9),
		color = C.Glass,
		speed = 26,
		lift = 34,
		size = 5,
		life = 1.1,
	})
end

-- Le verre se répare entre deux frappes ; le plafond qui bloque montre ses fissures
function Tube.refresh(best: number, level: number)
	for index, ceiling in ceilings do
		if ceiling.broken then
			ceiling.broken = false
			ceiling.level = -1
			for _, slab in ceiling.slabs do
				slab.Transparency = GLASS
			end
		end
		Tube.setCracks(index, if index == best then level else 0)
		if previews[index] then
			for _, piece in previews[index] do
				piece.Transparency = if index < best then 1 else 0
			end
		end
	end
end

local function tween(goal: { [string]: any }, time: number)
	TweenService:Create(correction, TweenInfo.new(time / Tube.speed, Enum.EasingStyle.Sine), goal):Play()
end

function Tube.lightFloor(floor: number, time: number)
	tween({ TintColor = Config.Floors[floor].Tint, Brightness = 0, Saturation = 0.08, Contrast = 0.04 }, time)
end

function Tube.lightDark(amount: number, time: number)
	tween({ Brightness = -amount, Saturation = -amount * 1.6 }, time)
end

function Tube.lightWhite(time: number)
	correction.Brightness = 0.9
	tween({ Brightness = 0 }, time)
end

function Tube.lightNormal(time: number)
	tween({ TintColor = Color3.new(1, 1, 1), Brightness = 0, Saturation = 0, Contrast = 0 }, time)
end

return Tube
