--!strict
-- Le marteau géant et les bras qui le tiennent (IKControl). Dessiné chez le joueur seulement.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)

local Hammer = {}
local C = Config.Colors

type Piece = { part: Part, at: CFrame }
local pieces: { Piece } = {}
local grips: { Attachment } = {}
local controls: { IKControl } = {}

-- Poses : position de la main par rapport au corps, angle du manche (0 = debout, positif = vers l'arrière)
local REST = { hand = Vector3.new(1.1, 0.1, -0.9), angle = 38, roll = -48 }
local HIGH = { hand = Vector3.new(0.5, 2.1, -0.5), angle = 100, roll = 0 }
local LOW = { hand = Vector3.new(0.2, -0.3, -1.5), angle = -101, roll = 0 }

function Hammer.init(parent: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "Hammer"
	folder.Parent = parent
	local function add(size: Vector3, at: Vector3, color: Color3)
		local part = Instance.new("Part")
		part.Size = size
		part.Color = color
		part.Material = Enum.Material.SmoothPlastic
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CFrame = CFrame.new(0, -170, 0)
		part.Parent = folder
		table.insert(pieces, { part = part, at = CFrame.new(at) })
		return part
	end
	local handle = add(Vector3.new(0.5, 6, 0.5), Vector3.new(0, 1.8, 0), C.WoodDark)
	add(Vector3.new(2.8, 2.8, 4.2), Vector3.new(0, 5.2, 0), C.Wood)
	add(Vector3.new(3.1, 3.1, 0.7), Vector3.new(0, 5.2, -1.9), C.Brass)
	add(Vector3.new(3.1, 3.1, 0.7), Vector3.new(0, 5.2, 1.9), C.Brass)
	for index, height in { -1.9, -1.1 } do
		local grip = Instance.new("Attachment")
		grip.Position = Vector3.new(0, height, 0)
		grip.Parent = handle
		grips[index] = grip
	end
end

function Hammer.attach(character: Model)
	for _, control in controls do
		control:Destroy()
	end
	table.clear(controls)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	for index, side in { "Right", "Left" } do
		local hand = character:FindFirstChild(side .. "Hand")
		local arm = character:FindFirstChild(side .. "UpperArm")
		if hand and arm then
			local control = Instance.new("IKControl")
			control.Name = "Hold" .. side
			control.Type = Enum.IKControlType.Position
			control.EndEffector = hand
			control.ChainRoot = arm
			control.Target = grips[index]
			control.SmoothTime = 0
			control.Priority = 10
			control.Enabled = index == 1
			control.Parent = humanoid
			controls[index] = control
		end
	end
end

local function mix(from: any, to: any, s: number): any
	return {
		hand = from.hand:Lerp(to.hand, s),
		angle = from.angle + (to.angle - from.angle) * s,
		roll = from.roll + (to.roll - from.roll) * s,
	}
end

-- Temps de la frappe → pose. nil : marteau sur l'épaule.
local function pose(t: number?, clock: number): any
	local S = Config.Strike
	if not t then
		return { hand = REST.hand, angle = REST.angle + math.sin(clock * 5) * 1.5, roll = REST.roll }
	elseif t < S.Hush then
		local s = t / S.Hush
		return mix(REST, HIGH, 1 - (1 - s) ^ 3)
	elseif t < S.Drop then
		return HIGH
	elseif t < S.Impact then
		local s = (t - S.Drop) / (S.Impact - S.Drop)
		return mix(HIGH, LOW, s * s)
	end
	-- Il reste posé sur le bouton jusqu'à la fin : relevé, il cacherait l'animal
	return LOW
end

-- `tap` : coup d'enclume, 0 à 1 dans le mouvement
function Hammer.render(root: BasePart, t: number?, clock: number, tap: number?)
	local current = pose(t, clock)
	if tap then
		-- Petit coup : monte puis tombe
		local s = if tap < 0.6 then 1 - (1 - tap / 0.6) ^ 2 else 1 - ((tap - 0.6) / 0.4) ^ 2
		current = mix(
			{ hand = Vector3.new(0.3, 0, -1.4), angle = -78, roll = 0 },
			{ hand = Vector3.new(0.6, 1.4, -0.8), angle = 40, roll = 0 },
			s
		)
	end
	-- Le manche se prend par le bas : la main est à 1,9 sous le centre du modèle
	local cf = root.CFrame
		* CFrame.new(current.hand)
		* CFrame.Angles(0, 0, math.rad(current.roll))
		* CFrame.Angles(math.rad(current.angle), 0, 0)
		* CFrame.new(0, 1.9, 0)
	for _, piece in pieces do
		piece.part.CFrame = cf * piece.at
	end
	if controls[2] then
		controls[2].Enabled = t ~= nil or tap ~= nil
	end
end

function Hammer.hide()
	for _, piece in pieces do
		piece.part.CFrame = CFrame.new(0, -170, 0)
	end
end

return Hammer
