--!strict
-- Construit la tour, le socle et l'enclume en blocs unis. Rien n'est définitif : c'est le prototype.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)

local World = {}

local W = Config.World
local C = Config.Colors

local function block(parent: Instance, name: string, size: Vector3, position: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Anchored = true
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function decor(part: Part): Part
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	return part
end

local function folder(parent: Instance, name: string): Folder
	local instance = Instance.new("Folder")
	instance.Name = name
	instance.Parent = parent
	return instance
end

-- Panneau écrit, visible de loin
local function sign(part: BasePart, text: string, color: Color3, face: Enum.NormalId)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 24
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Text = text
	label.TextColor3 = color
	label.Parent = gui
	local stroke = Instance.new("UIStroke")
	stroke.Color = C.Ink
	stroke.Thickness = 4
	stroke.Parent = label
	gui.Parent = part
end

-- Repère de chaque étage, contre le fond : quelques blocs suffisent
local function landmark(parent: Instance, floor: number, base: number)
	local z = -W.Half + 5
	if floor == 1 then
		block(parent, "Mill", Vector3.new(7, 18, 5), Vector3.new(-10, base + 11, z), C.Cream)
		for angle = 0, 90, 90 do
			local wing = block(parent, "Wing", Vector3.new(20, 2, 0.6), Vector3.new(-10, base + 20, z + 3), C.WoodDark)
			wing.CFrame *= CFrame.Angles(0, 0, math.rad(angle + 20))
		end
		block(parent, "Bush", Vector3.new(6, 5, 5), Vector3.new(11, base + 4, z), Color3.fromHex("3FA83A"))
	elseif floor == 2 then
		block(parent, "Trunk", Vector3.new(7, 20, 5), Vector3.new(9, base + 12, z), C.Wood)
		block(parent, "Crown", Vector3.new(20, 5, 6), Vector3.new(8, base + 24, z), Color3.fromHex("8FA83A"))
		block(parent, "Rock", Vector3.new(8, 6, 5), Vector3.new(-12, base + 5, z), C.BrassDark)
	else
		block(parent, "Cliff", Vector3.new(16, 34, 4), Vector3.new(-8, base + 19, z), Color3.fromHex("4C6B4A"))
		block(parent, "Water", Vector3.new(6, 34, 1), Vector3.new(-8, base + 19, z + 2.5), Color3.fromHex("8FE3FF"))
		block(parent, "Vines", Vector3.new(3, 26, 3), Vector3.new(13, base + 40, z), Color3.fromHex("1F7A2E"))
	end
end

local function tower(parent: Instance)
	local half, hole = W.Half, W.Hole
	-- Pied : quatre piliers et un fond, l'avant reste ouvert pour laisser passer l'œuf
	local foot = folder(parent, "Foot")
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			local place = Vector3.new(x * (half - 1), W.Foot / 2, z * (half - 1))
			block(foot, "Pillar", Vector3.new(4, W.Foot, 4), place, C.Structure)
		end
	end
	block(foot, "Back", Vector3.new(half * 2, W.Foot, 2), Vector3.new(0, W.Foot / 2, -half), C.StructureDark)

	for index, floor in Config.Floors do
		local model = folder(parent, "Floor" .. index)
		local base = W.Foot + (index - 1) * Config.FloorHeight
		local middle = base + Config.FloorHeight / 2
		-- Sol en anneau, deux tons
		local ring = half - hole
		for _, side in { -1, 1 } do
			local offset = side * (hole + ring / 2)
			block(model, "Ground", Vector3.new(half * 2, 2, ring), Vector3.new(0, base + 1, offset), floor.Light)
			block(model, "Ground", Vector3.new(ring, 2, hole * 2), Vector3.new(offset, base + 1, 0), floor.Dark)
		end
		-- Fond plein, trois côtés en verre
		block(
			model,
			"Back",
			Vector3.new(half * 2, Config.FloorHeight, 1),
			Vector3.new(0, middle, -half),
			floor.Light:Lerp(Color3.new(1, 1, 1), 0.45)
		)
		for _, wall in { "Left", "Right", "Front" } do
			local along = wall == "Front"
			local size = if along
				then Vector3.new(half * 2, Config.FloorHeight, 0.4)
				else Vector3.new(0.4, Config.FloorHeight, half * 2)
			local position = if along
				then Vector3.new(0, middle, half)
				else Vector3.new(if wall == "Left" then -half else half, middle, 0)
			local glass = decor(block(model, "Glass" .. wall, size, position, C.Glass))
			glass.Transparency = 0.82
			glass.CastShadow = false
		end
		-- Cerclage de laiton
		for _, side in { -1, 1 } do
			local hoop = half + 0.5
			block(model, "Hoop", Vector3.new(half * 2 + 3, 2.4, 1.6), Vector3.new(0, base, side * hoop), C.Brass)
			block(model, "Hoop", Vector3.new(1.6, 2.4, half * 2), Vector3.new(side * hoop, base, 0), C.Brass)
		end
		local plate =
			block(model, "Name", Vector3.new(26, 6, 0.6), Vector3.new(0, base + 4.6, half + 1.4), C.StructureDark)
		sign(plate, floor.Name, floor.Light, Enum.NormalId.Back)
		landmark(model, index, base)
	end

	-- La suite, dans les nuages
	local top = W.Foot + #Config.Floors * Config.FloorHeight
	block(parent, "Beyond", Vector3.new(half * 2, 30, half * 2), Vector3.new(0, top + 19, 0), Color3.fromHex("EBC976"))
	for i = 1, 9 do
		local angle = i * 2.4
		local place = Vector3.new(math.cos(angle) * 24, top + 14 + (i % 3) * 8, math.sin(angle) * 24)
		block(parent, "Cloud", Vector3.new(26, 12, 22), place, Color3.new(1, 1, 1))
	end
end

local function pad(parent: Instance)
	local disc = block(parent, "Pad", Vector3.new(16, 0.6, 14), Vector3.new(0, 0.3, 55), C.Brass)
	disc.Material = Enum.Material.SmoothPlastic
	local label = decor(block(parent, "PadSign", Vector3.new(12, 0.1, 4), Vector3.new(0, 0.7, 60), C.Brass))
	label.Transparency = 1
	label.Size = Vector3.new(4, 0.1, 12)
	label.CFrame = CFrame.new(0, 0.7, 60) * CFrame.Angles(0, math.rad(-90), 0)
	sign(label, "FRAPPE !", C.White, Enum.NormalId.Top)
	block(parent, "ButtonBase", Vector3.new(6.4, 0.7, 6.4), W.Button + Vector3.new(0, 0.9, 0), C.White)
	block(parent, "CupArm", Vector3.new(1, 2.4, 1), W.Cup - Vector3.new(0, 1.7, 0), C.BrassDark)
	block(parent, "Cup", Vector3.new(4.4, 0.7, 4.4), W.Cup - Vector3.new(0, 0.2, 0), C.Brass)
end

local function anvil(parent: Instance)
	local at = W.Anvil
	local ring = decor(block(parent, "AnvilZone", Vector3.new(0.4, 18, 18), at + Vector3.new(0, 0.1, 0), C.Force))
	ring.Shape = Enum.PartType.Cylinder
	ring.CFrame = CFrame.new(at + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.rad(90))
	ring.Transparency = 0.45
	block(parent, "AnvilFoot", Vector3.new(3, 2, 2.4), at + Vector3.new(0, 1, 0), C.GreyDark)
	block(parent, "Anvil", Vector3.new(6, 1.6, 3.2), at + Vector3.new(0, 2.8, 0), C.Grey)
	local post = block(parent, "AnvilSign", Vector3.new(11, 4, 0.6), at + Vector3.new(0, 10, -7), C.StructureDark)
	sign(post, "FORCE", C.Force, Enum.NormalId.Back)
	for _, x in { -4.5, 4.5 } do
		block(parent, "Post", Vector3.new(0.8, 8, 0.8), at + Vector3.new(x, 4, -7), C.WoodDark)
	end
end

function World.build()
	local root = folder(workspace, "World")
	local ground = block(root, "Ground", Vector3.new(400, 4, 400), Vector3.new(0, -2, 0), Color3.fromHex("8E95A3"))
	ground.CastShadow = false
	-- Damier autour de la machine : on lit mieux les distances
	for x = -3, 3 do
		for z = 0, 6 do
			if (x + z) % 2 == 0 then
				local tile = decor(
					block(
						root,
						"Tile",
						Vector3.new(14, 0.1, 14),
						Vector3.new(x * 14, 0.03, 14 + z * 14),
						Color3.fromHex("A7AEBB")
					)
				)
				tile.CastShadow = false
			end
		end
	end
	tower(folder(root, "Tower"))
	pad(root)
	anvil(root)

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.CFrame = CFrame.new(W.Spawn) -- regarde vers −Z, donc vers la machine
	spawn.Anchored = true
	spawn.Color = C.GreyDark
	spawn.Material = Enum.Material.SmoothPlastic
	spawn.Duration = 0
	spawn.Parent = root
end

return World
