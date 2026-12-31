--!strict
-- La machine (docs/03 §3) : socle partagé, pied forain, tube de trois étages, sommet perdu dans les nuages.
-- Noms lus par les prochains services : Pad/Platform, Pad/Button, Pad/Cup, Pad/Spot_i, Floor_i.

local CollectionService = game:GetService("CollectionService")

local Floors = require(script.Parent.Floors)
local Kit = require(script.Parent.Kit)

local Machine = {}

local GLASS = {
	Material = Enum.Material.SmoothPlastic,
	CanCollide = false,
	CanQuery = false,
	CanTouch = false,
	CastShadow = false,
}
local SMOOTH = { Material = Enum.Material.SmoothPlastic }

-- Engrenage qui tourne : `at` regarde vers le joueur (+Z)
local function gear(parent: Instance, at: CFrame, radius: number, speed: number, C: any)
	local model = Kit.model(parent, "Gear")
	local flat = at * CFrame.Angles(math.pi / 2, 0, 0)
	Kit.disc(model, "Wheel", radius, 1, flat * CFrame.new(0, -0.5, 0), C.Brass, Kit.SOFT)
	Kit.disc(model, "Hub", radius * 0.35, 1.5, flat * CFrame.new(0, -0.5, 0), C.BrassDark, Kit.SOFT)
	local teeth = math.round(radius * 2)
	for i = 1, teeth do
		local turn = at * CFrame.Angles(0, 0, i / teeth * math.pi * 2)
		Kit.box(model, "Tooth", Vector3.new(1.1, 1.6, 0.9), turn * CFrame.new(0, radius + 0.4, 0), C.Brass, Kit.SOFT)
	end
	for i = 1, 3 do
		local turn = at * CFrame.Angles(0, 0, i / 3 * math.pi)
		local size = Vector3.new(0.9, radius * 1.7, 0.3)
		Kit.box(model, "Spoke", size, turn * CFrame.new(0, 0, 0.6), C.BrassDark, Kit.DECOR)
	end
	model.WorldPivot = at
	model:SetAttribute("SpinSpeed", speed)
	CollectionService:AddTag(model, Kit.Tags.Spin)
end

local function foot(parent: Instance, ctx: any)
	local cfg, C = ctx.World.Machine, ctx.Theme.Colors
	local half, H, open = cfg.Half, cfg.Foot, cfg.OpeningHeight
	local model = Kit.model(parent, "Foot")
	local list = {
		{ 0, 0, -half + 1, half * 2, H, 2, C.TealDark, "Back" },
	}
	for _, side in { -1, 1 } do
		local x = side * (half - 2)
		-- Piliers bleu canard cerclés de laiton
		for _, z in { -half + 2, half - 2 } do
			table.insert(list, { x, 0, z, 5, H, 5, C.Teal, "Pillar" })
			table.insert(list, { x, 0, z, 6.2, 1.6, 6.2, C.Brass, "Ring" })
			table.insert(list, { x, H - 1.4, z, 6.2, 1.4, 6.2, C.Brass, "Ring" })
		end
		-- Flancs en planches de bois peint
		for i = 0, 5 do
			local z = -half + 7 + i * 6
			local color = Kit.shade(C.Wood, if i % 2 == 0 then 0.06 else -0.06)
			table.insert(list, { side * (half - 0.8), 0, z, 1.6, H - 1, 6, color, "Plank" })
		end
		-- Caisson d'engrenages, de chaque côté du pied
		local box = side * (half + 6)
		table.insert(list, { box, 0, 8, 11, 13, 14, C.Wood, "Gearbox" })
		table.insert(list, { box, 13, 8, 12.4, 1.2, 15.4, C.BrassDark, "Lid" })
		table.insert(list, { box, 0, 15.1, 9.4, 11.8, 0.4, C.TealDark, "Window" })
		for _, edge in { -5, 5 } do
			table.insert(list, { box + edge, 0, 15.2, 1.2, 13, 0.8, C.Brass, "Trim" })
		end
		gear(model, CFrame.new(box - side * 1.2, 8, 16), 3.2, side * 34, C)
		gear(model, CFrame.new(box + side * 2.2, 3.4, 16.1), 2, side * -54, C)
	end
	Kit.blocks(model, CFrame.identity, list)

	-- Enseigne au-dessus de l'ouverture, encadrée d'ampoules
	local y, h, w, z = open, H - open + 1, half * 2 + 6, half + 2
	local board = Kit.box(model, "Title", Vector3.new(w, h, 2.4), CFrame.new(0, y + h / 2, z), C.TealDark, SMOOTH)
	Kit.sign(board, Enum.NormalId.Back, "Machine.Title", C.Signature)
	Kit.blocks(model, CFrame.new(0, 0, z), {
		{ 0, y - 0.7, 0, w + 1.6, 1.4, 3.6, C.Brass },
		{ 0, y + h - 0.7, 0, w + 1.6, 1.4, 3.6, C.Brass },
		{ -w / 2, y, 0, 1.6, h, 3.6, C.Brass },
		{ w / 2, y, 0, 1.6, h, 3.6, C.Brass },
	})
	local across = 16
	for i = 0, across do
		local x = (i / across - 0.5) * w
		Kit.bulb(model, Vector3.new(x, y, z + 2), 1.3, i)
		Kit.bulb(model, Vector3.new(x, y + h, z + 2), 1.3, across - i)
	end
end

local function tube(parent: Instance, ctx: any)
	local cfg, C = ctx.World.Machine, ctx.Theme.Colors
	local half, hole = cfg.Half, cfg.Hole
	local ring = half - hole

	local function level(floor: any, name: string, base: number, height: number): Model
		local model = Kit.model(parent, name)
		local list = {}
		for _, side in { -1, 1 } do
			local offset = side * (hole + ring / 2)
			table.insert(list, { 0, base, offset, half * 2, 2, ring, floor.Light, "Ground" })
			table.insert(list, { offset, base, 0, ring, 2, hole * 2, floor.Dark, "Ground" })
			-- Cerclage de laiton
			table.insert(list, { 0, base - 1.2, side * (half + 0.6), half * 2 + 3, 2.6, 1.8, C.Brass, "Hoop" })
			table.insert(list, { side * (half + 0.6), base - 1.2, 0, 1.8, 2.6, half * 2, C.Brass, "Hoop" })
			-- Montants, à l'avant et à l'arrière
			for _, z in { -half, half } do
				table.insert(list, { side * half, base, z, 1.6, height, 1.6, C.BrassDark, "Post" })
			end
		end
		Kit.blocks(model, CFrame.identity, list)
		local middle = CFrame.new(0, base + height / 2, 0)
		local back = Vector3.new(half * 2, height, 1)
		Kit.box(model, "Back", back, middle * CFrame.new(0, 0, -half), Kit.shade(floor.Light, 0.22), SMOOTH)
		for _, wall in { { 0, half, half * 2, 0.4 }, { -half, 0, 0.4, half * 2 }, { half, 0, 0.4, half * 2 } } do
			local size = Vector3.new(wall[3], height, wall[4])
			local glass = Kit.box(model, "Glass", size, middle * CFrame.new(wall[1], 0, wall[2]), C.Glass, GLASS)
			glass.Transparency = cfg.GlassTransparency
		end
		local count = math.floor(cfg.BulbsPerFloor * height / cfg.FloorHeight)
		for i = 1, count do
			local y = base + (i - 0.5) * height / count
			for _, side in { -1, 1 } do
				Kit.bulb(model, Vector3.new(side * half, y, half + 1.4), 1.7, i)
			end
		end
		return model
	end

	for index, floor in ctx.Floors.List do
		local base = ctx.Layout.floorBase(index, cfg)
		local model = level(floor, `Floor_{index}`, base, cfg.FloorHeight)
		model:SetAttribute("Floor", index)
		-- Plaque du nom, en haut de l'étage : le bas montre le décor
		local plate = CFrame.new(0, base + cfg.FloorHeight - 5, half + 1.6)
		Kit.box(model, "PlateFrame", Vector3.new(25, 6.6, 0.8), plate, C.Brass, Kit.SOFT)
		local board = Kit.box(model, "Plate", Vector3.new(23.6, 5.4, 1.2), plate, C.TealDark, SMOOTH)
		Kit.sign(board, Enum.NormalId.Back, "Floor." .. floor.Id, floor.Light)
		Floors.build(model, floor.Id, CFrame.new(0, base + 2, -half + 0.5), C)
	end

	-- L'étage suivant disparaît dans les nuages
	local top = ctx.Layout.floorBase(#ctx.Floors.List + 1, cfg)
	level(ctx.Floors.Next, "NextFloor", top, cfg.NextHeight)
	local clouds = Kit.model(parent, "Clouds")
	local rng = Random.new(ctx.World.Lobby.Seed)
	local function cloud(at: Vector3, k: number)
		for i = 1, 5 do
			local size = Vector3.new(rng:NextNumber(12, 20), rng:NextNumber(6, 10), rng:NextNumber(10, 16)) * k
			local offset = Vector3.new((i - 3) * 7, rng:NextNumber(-2.5, 2.5), rng:NextNumber(-4, 4)) * k
			local color = Kit.shade(C.Cloud, -rng:NextNumber(0, 0.05))
			local part = Kit.box(clouds, "Cloud", size, CFrame.new(at + offset), color, Kit.DECOR)
			part.Material = Enum.Material.SmoothPlastic
		end
	end
	for i = 1, 8 do
		local angle = i / 8 * math.pi * 2
		cloud(Vector3.new(math.cos(angle) * 27, top + cfg.NextHeight - 4 + (i % 3) * 4, math.sin(angle) * 27), 1.3)
	end
	cloud(Vector3.new(0, top + cfg.NextHeight + 6, 0), 2.2)
	cloud(Vector3.new(-78, 128, -20), 1.5)
	cloud(Vector3.new(84, 172, -34), 1.8)
	cloud(Vector3.new(70, 96, -52), 1.2)
	cloud(Vector3.new(-104, 188, 30), 1.6)
end

local function pad(parent: Instance, ctx: any)
	local cfg, C, count = ctx.World.Pad, ctx.Theme.Colors, ctx.World.Plots.Count
	local model = Kit.model(parent, "Pad")
	local center = CFrame.new(0, 0, cfg.Z)
	local top = cfg.Height
	Kit.disc(model, "Rim", cfg.Radius + 1.6, top * 0.55, center, C.TealDark)
	Kit.disc(model, "Platform", cfg.Radius, top, center, C.Brass)
	Kit.disc(model, "Inlay", cfg.Radius - 1.4, 0.06, center * CFrame.new(0, top, 0), C.Cream, Kit.DECOR)
	Kit.disc(model, "Inlay", cfg.Radius - 2.2, 0.1, center * CFrame.new(0, top, 0), C.Brass, Kit.DECOR)
	for i = 1, 16 do
		local angle = i / 16 * math.pi * 2
		local at = Vector3.new(math.sin(angle), 0, math.cos(angle)) * (cfg.Radius + 0.8)
		Kit.bulb(model, Vector3.new(at.X, top * 0.55 + 0.3, cfg.Z + at.Z), 1, i)
	end

	-- Le gros bouton rouge et blanc
	Kit.disc(model, "ButtonBase", cfg.ButtonRadius + 0.9, 0.9, center * CFrame.new(0, top, 0), C.White)
	Kit.disc(model, "ButtonRing", cfg.ButtonRadius + 0.3, 0.3, center * CFrame.new(0, top + 0.9, 0), C.BrassDark)
	Kit.disc(model, "Button", cfg.ButtonRadius, 1.5, center * CFrame.new(0, top + 0.9, 0), C.Red)
	Kit.disc(
		model,
		"ButtonShine",
		cfg.ButtonRadius * 0.62,
		0.08,
		center * CFrame.new(0, top + 2.4, 0),
		Kit.shade(C.Red, 0.22),
		Kit.DECOR
	)

	-- Six marques : où se placent les joueurs
	for i = 1, count do
		local x, z, angle = ctx.Layout.spot(i, count, cfg)
		local at = CFrame.new(x, top, z) * CFrame.Angles(0, math.rad(angle), 0)
		Kit.disc(model, "Mark", 1.6, 0.14, at, C.TealDark, Kit.DECOR)
		Kit.disc(model, "Mark", 1.25, 0.18, at, C.Cream, Kit.DECOR)
		local spot = Kit.box(model, `Spot_{i}`, Vector3.one, at * CFrame.new(0, 0.5, 0), C.Cream, Kit.DECOR)
		spot.Transparency = 1
	end

	-- Levier et coupelle, du bouton vers l'ouverture de la machine
	local cup = Vector3.new(0, cfg.CupHeight, cfg.CupZ)
	local from = cfg.Z - cfg.ButtonRadius
	Kit.blocks(model, CFrame.identity, {
		{ 0, top, cfg.CupZ + 4, 2.6, 1.3, 2.6, C.TealDark, "Pivot" },
		{ 0, top + 1.2, (from + cfg.CupZ) / 2, 1.5, 0.8, from - cfg.CupZ + 1, C.BrassDark, "Lever" },
	})
	Kit.disc(model, "Cup", 2.9, 0.8, CFrame.new(cup), C.Brass)
	Kit.disc(model, "CupInside", 2.3, 0.9, CFrame.new(cup), C.BrassDark, Kit.DECOR)
	-- L'œuf blanc qui attend. À l'étape 4, chaque joueur verra le sien à la place
	local egg = Kit.model(model, "Egg")
	local y = cup.Y + 0.9
	for i, width in { 2.6, 3.8, 4.4, 4.2, 3.4, 2.2 } do
		local color = Kit.shade(C.White, if i % 2 == 0 then 0 else -0.03)
		Kit.box(
			egg,
			"Shell",
			Vector3.new(width, 0.84, width),
			CFrame.new(cup.X, y + (i - 0.5) * 0.84, cup.Z),
			color,
			Kit.SOFT
		)
	end

	-- Texte au sol, lisible en arrivant des bases
	local plate = CFrame.new(0, 0.32, cfg.Z + cfg.Radius + 5.4) * CFrame.Angles(0, math.rad(-90), 0)
	local text = Kit.box(model, "Here", Vector3.new(5, 0.2, 21), plate, C.TealDark, Kit.DECOR)
	text.Material = Enum.Material.SmoothPlastic
	Kit.sign(text, Enum.NormalId.Top, "Pad.Here", C.Signature)
end

function Machine.build(root: Instance, ctx: any)
	local machine = Kit.model(root, "Machine")
	machine.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- visible de partout, jamais retirée
	foot(machine, ctx)
	tube(machine, ctx)
	pad(machine, ctx)
end

return Machine
