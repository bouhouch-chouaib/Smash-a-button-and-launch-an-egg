--!strict
-- L'œuf en briques : une coquille par étage, des ornements par rareté, des fissures. Rien n'est créé pendant la frappe :
-- les pièces existent toutes, celles qui ne servent pas attendent sous le sol.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)

type Piece = { part: BasePart, at: CFrame, size: Vector3, parked: boolean }
export type Egg = {
	core: Part,
	light: PointLight,
	trail: Trail,
	shell: number,
	rarity: number,
	cracks: number,
	shells: { [number]: { Piece } },
	ornaments: { { Piece } },
	crackPieces: { Piece },
}

local Egg = {}
local PARKED = CFrame.new(0, -150, 0)
local C = Config.Colors

local function piece(parent: Instance, size: Vector3, at: CFrame, color: Color3, neon: boolean?): Piece
	local part = Instance.new("Part")
	part.Size = size
	part.Color = color
	part.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = not neon
	part.CFrame = PARKED
	part.Parent = parent
	return { part = part, at = at, size = size, parked = true }
end

-- Silhouette d'œuf en tranches : hauteur et largeur, pour un œuf de diamètre 1
local SLICES = { { -0.42, 0.62 }, { -0.22, 0.92 }, { 0, 1 }, { 0.22, 0.84 }, { 0.42, 0.5 } }

local function slices(parent: Instance, first: Color3, second: Color3): { Piece }
	local pieces = {}
	for index, slice in SLICES do
		local color = if index % 2 == 0 then second else first
		table.insert(pieces, piece(parent, Vector3.new(slice[2], 0.23, slice[2]), CFrame.new(0, slice[1], 0), color))
	end
	return pieces
end

-- 0 : œuf blanc. 1 : paille. 2 : bois doré. 3 : lianes.
local function buildShell(parent: Instance, floor: number): { Piece }
	if floor == 0 then
		return slices(parent, C.White, Color3.fromHex("F1E9DA"))
	elseif floor == 1 then
		local pieces = slices(parent, Color3.fromHex("F2D16B"), Color3.fromHex("D9AE45"))
		-- Botte de paille : une collerette qui dépasse, et trois fleurs
		for turn = 0, 3 do
			local at = CFrame.Angles(0, math.rad(turn * 45), 0) * CFrame.new(0, -0.1, 0)
			table.insert(pieces, piece(parent, Vector3.new(1.32, 0.1, 0.22), at, Color3.fromHex("E8C355")))
		end
		for turn, color in { C.White, Color3.fromHex("FF9EC4"), Color3.fromHex("8FD3FF") } do
			local at = CFrame.Angles(0, math.rad(turn * 120 - 90), 0) * CFrame.new(0, 0.16, 0.5)
			table.insert(pieces, piece(parent, Vector3.new(0.2, 0.2, 0.12), at, color))
		end
		return pieces
	elseif floor == 2 then
		-- Tonneau carré : silhouette droite, deux cercles dorés
		local pieces = {
			piece(parent, Vector3.new(0.86, 1, 0.86), CFrame.new(), C.Wood),
			piece(parent, Vector3.new(0.6, 1.14, 0.6), CFrame.new(), C.WoodDark),
		}
		for _, height in { -0.3, 0.3 } do
			table.insert(pieces, piece(parent, Vector3.new(0.98, 0.14, 0.98), CFrame.new(0, height, 0), C.Signature))
		end
		for turn = 0, 3 do
			local at = CFrame.Angles(0, math.rad(turn * 90), 0) * CFrame.new(0, 0, 0.45)
			table.insert(pieces, piece(parent, Vector3.new(0.3, 0.9, 0.12), at, Color3.fromHex("D99A52")))
		end
		return pieces
	end
	-- Lianes : hérissé de feuilles
	local pieces = slices(parent, Color3.fromHex("3FBF4A"), Color3.fromHex("1F7A2E"))
	for turn = 0, 7 do
		local lift = if turn % 2 == 0 then 0.22 else -0.18
		local at = CFrame.Angles(0, math.rad(turn * 45), 0)
			* CFrame.new(0, lift, 0.55)
			* CFrame.Angles(math.rad(-40), 0, 0)
		table.insert(pieces, piece(parent, Vector3.new(0.24, 0.07, 0.5), at, Color3.fromHex("7BE04A")))
	end
	return pieces
end

-- La rareté se lit par la forme : cerclage, cornes, couronne, anneau
local function buildOrnament(parent: Instance, rarity: number): { Piece }
	-- Le néon éclaircit les couleurs : on part plus foncé pour garder la teinte
	local color = Config.Rarities[rarity].Color:Lerp(Color3.new(), 0.38)
	local pieces = {}
	if rarity >= 2 then
		table.insert(pieces, piece(parent, Vector3.new(1.12, 0.12, 1.12), CFrame.new(0, 0.02, 0), color, true))
	end
	if rarity == 3 then
		for _, side in { -1, 1 } do
			local at = CFrame.new(side * 0.42, 0.55, 0) * CFrame.Angles(0, 0, math.rad(side * -28))
			table.insert(pieces, piece(parent, Vector3.new(0.16, 0.5, 0.16), at, color, true))
		end
	elseif rarity >= 4 then
		for turn = 0, 4 do
			local at = CFrame.Angles(0, math.rad(turn * 72), 0)
				* CFrame.new(0, 0.62, 0.3)
				* CFrame.Angles(math.rad(18), 0, math.rad(45))
			table.insert(pieces, piece(parent, Vector3.new(0.2, 0.2, 0.2), at, color, true))
			table.insert(
				pieces,
				piece(parent, Vector3.new(0.12, 0.42, 0.12), at * CFrame.new(0.08, 0.08, 0), color, true)
			)
		end
	end
	if rarity == 5 then
		for turn = 0, 7 do
			local at = CFrame.Angles(math.rad(18), math.rad(turn * 45), 0) * CFrame.new(0, 0, 0.95)
			table.insert(pieces, piece(parent, Vector3.new(0.42, 0.1, 0.1), at, color, true))
		end
	end
	return pieces
end

local function park(pieces: { Piece })
	for _, entry in pieces do
		if not entry.parked then
			entry.parked = true
			entry.part.CFrame = PARKED
		end
	end
end

local function place(pieces: { Piece }, cf: CFrame, diameter: number, squash: Vector3)
	for _, entry in pieces do
		local size = entry.size * diameter * squash
		if (entry.part.Size - size).Magnitude > 0.02 then
			entry.part.Size = size
		end
		entry.part.CFrame = cf * CFrame.new(entry.at.Position * diameter * squash) * entry.at.Rotation
		entry.parked = false
	end
end

function Egg.new(parent: Instance): Egg
	local model = Instance.new("Folder")
	model.Name = "Egg"
	model.Parent = parent

	local core = Instance.new("Part")
	core.Name = "Core"
	core.Size = Vector3.one
	core.Transparency = 1
	core.Anchored = true
	core.CanCollide = false
	core.CanQuery = false
	core.CanTouch = false
	core.CFrame = PARKED
	core.Parent = model

	local light = Instance.new("PointLight")
	light.Brightness = 0
	light.Range = 26
	light.Parent = core

	local top = Instance.new("Attachment")
	top.Position = Vector3.new(-1.4, 0, 0)
	top.Parent = core
	local bottom = Instance.new("Attachment")
	bottom.Position = Vector3.new(1.4, 0, 0)
	bottom.Parent = core
	local trail = Instance.new("Trail")
	trail.Attachment0 = top
	trail.Attachment1 = bottom
	trail.Lifetime = 0.35
	trail.FaceCamera = true
	trail.Color = ColorSequence.new(C.Signature)
	trail.Transparency = NumberSequence.new(0.25, 1)
	trail.WidthScale = NumberSequence.new(1, 0.2)
	trail.LightInfluence = 0
	trail.Enabled = false
	trail.Parent = core

	local shells = {}
	for floor = 0, #Config.Floors do
		shells[floor] = buildShell(model, floor)
	end
	local ornaments = {}
	for rarity = 1, #Config.Rarities do
		ornaments[rarity] = buildOrnament(model, rarity)
	end
	-- Une fissure par rebond, réparties sur la face visible
	local crackPieces = {}
	for index = 1, 7 do
		local side = (index % 3 - 1) * 0.26
		local lift = (index * 0.37 % 0.8) - 0.4
		local at = CFrame.new(side, lift, 0.5) * CFrame.Angles(0, 0, math.rad(index * 67))
		table.insert(crackPieces, piece(model, Vector3.new(0.05, 0.34, 0.06), at, C.Ink))
	end

	return {
		core = core,
		light = light,
		trail = trail,
		shell = 0,
		rarity = 0,
		cracks = 0,
		shells = shells,
		ornaments = ornaments,
		crackPieces = crackPieces,
	}
end

function Egg.setShell(self: Egg, floor: number)
	if self.shell ~= floor then
		park(self.shells[self.shell])
		self.shell = floor
	end
end

function Egg.setRarity(self: Egg, rarity: number)
	if self.rarity ~= rarity then
		if self.rarity > 0 then
			park(self.ornaments[self.rarity])
		end
		self.rarity = rarity
	end
end

function Egg.setCracks(self: Egg, count: number, color: Color3)
	if count == 0 then
		park(self.crackPieces)
	end
	self.cracks = count
	for _, entry in self.crackPieces do
		entry.part.Color = color
		entry.part.Material = if color == C.Ink then Enum.Material.SmoothPlastic else Enum.Material.Neon
	end
end

-- `spin` fait tourner l'anneau du Légendaire
function Egg.render(self: Egg, cf: CFrame, diameter: number, squash: Vector3, spin: number)
	self.core.CFrame = CFrame.new(cf.Position)
	place(self.shells[self.shell], cf, diameter, squash)
	if self.rarity > 0 then
		local turn = if self.rarity == 5 then CFrame.Angles(0, spin, 0) else CFrame.identity
		place(self.ornaments[self.rarity], cf * turn, diameter, squash)
	end
	for index = 1, self.cracks do
		local entry = self.crackPieces[index]
		if entry then
			place({ entry }, cf, diameter, squash)
		end
	end
end

function Egg.hide(self: Egg)
	self.trail.Enabled = false
	self.light.Brightness = 0
	self.core.CFrame = PARKED
	park(self.shells[self.shell])
	if self.rarity > 0 then
		park(self.ornaments[self.rarity])
	end
	park(self.crackPieces)
end

-- Coquille vide exposée derrière un plafond
function Egg.display(parent: Instance, floor: number, cf: CFrame, diameter: number): { BasePart }
	local parts = {}
	local pieces = buildShell(parent, floor)
	place(pieces, cf, diameter, Vector3.one)
	for _, entry in pieces do
		table.insert(parts, entry.part)
	end
	return parts
end

return Egg
