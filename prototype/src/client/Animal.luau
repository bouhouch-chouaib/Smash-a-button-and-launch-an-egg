--!strict
-- L'animal du prototype : un cube de couleur, avec des yeux et des pattes pour savoir où il regarde.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)

local Animal = {}
local C = Config.Colors
Animal.SIZE = 4 -- côté, à l'échelle 1

type Piece = { part: Part, at: Vector3, size: Vector3 }
local pieces: { Piece } = {}
local PARKED = CFrame.new(0, -180, 0)
local rainbow = false

function Animal.init(parent: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "Animal"
	folder.Parent = parent
	local function add(at: Vector3, size: Vector3, color: Color3)
		local part = Instance.new("Part")
		part.Color = color
		part.Material = Enum.Material.SmoothPlastic
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CFrame = PARKED
		part.Parent = folder
		table.insert(pieces, { part = part, at = at, size = size })
	end
	-- Le corps d'abord ; l'avant est vers +Z, face au joueur
	add(Vector3.new(0, 0.58, 0), Vector3.new(0.9, 0.78, 0.95), C.White)
	for _, x in { -1, 1 } do
		add(Vector3.new(x * 0.25, 1.05, -0.1), Vector3.new(0.18, 0.24, 0.16), C.White) -- oreilles
		for _, z in { -1, 1 } do
			add(Vector3.new(x * 0.28, 0.1, z * 0.28), Vector3.new(0.24, 0.2, 0.24), C.White)
		end
	end
	for _, x in { -1, 1 } do
		add(Vector3.new(x * 0.23, 0.7, 0.48), Vector3.new(0.17, 0.24, 0.03), C.Ink)
		add(Vector3.new(x * 0.23 + 0.04, 0.76, 0.5), Vector3.new(0.06, 0.08, 0.02), Color3.new(1, 1, 1))
	end
end

function Animal.setup(rank: number, mutation: number)
	local color = if mutation > 1 then Config.Mutations[mutation].Color else Config.Ranks[rank].Color
	rainbow = mutation == 5
	for index = 1, 7 do
		local part = pieces[index].part
		part.Color = if index == 1 then color else color:Lerp(Color3.new(), 0.18)
		part.Material = if mutation == 6 then Enum.Material.Glass else Enum.Material.SmoothPlastic
		part.Reflectance = if mutation == 6 then 0.35 elseif mutation > 1 and mutation < 5 then 0.08 else 0
	end
end

function Animal.render(cf: CFrame, scale: number, squash: Vector3, clock: number)
	local unit = Animal.SIZE * scale
	for index, piece in pieces do
		local size = piece.size * unit * squash
		if (piece.part.Size - size).Magnitude > 0.02 then
			piece.part.Size = size
		end
		piece.part.CFrame = cf * CFrame.new(piece.at * unit * squash)
		if rainbow and index <= 7 then
			piece.part.Color = Color3.fromHSV((clock * 0.35 + index * 0.06) % 1, 0.6, 1)
		end
	end
end

function Animal.hide()
	for _, piece in pieces do
		piece.part.CFrame = PARKED
	end
end

return Animal
