--!strict
-- Les six bases de niveau 1 (docs/02 §8) : enclos ouvert vers le ciel, panneau du propriétaire, emplacement de
-- l'enclume. Comme dans Slash, tout se traverse. Noms lus par les services : Plot_i, Floor, Spawn, AnvilSpot.

local CollectionService = game:GetService("CollectionService")

local Kit = require(script.Parent.Kit)

local Plots = {}

local function fence(cfg: any, C: any): ({ any }, number, number)
	local half, gate, h = cfg.Size / 2, cfg.GateWidth / 2, cfg.FenceHeight
	local list = {}
	local function post(x: number, z: number, big: boolean)
		local size, height = if big then 1.8 else 1.2, if big then h + 1.4 else h
		table.insert(list, { x, 0, z, size, height, size, C.Teal, "Post" })
		table.insert(list, { x, height, z, size + 0.5, 0.5, size + 0.5, C.Brass, "Cap" })
	end
	local function side(x0: number, z0: number, x1: number, z1: number)
		local length = math.max(math.abs(x1 - x0), math.abs(z1 - z0))
		local alongX = z0 == z1
		local bays = math.max(1, math.round(length / 6.5))
		for i = 1, bays - 1 do
			post(x0 + (x1 - x0) * i / bays, z0 + (z1 - z0) * i / bays, false)
		end
		for row, y in { 0.9, 2.3 } do
			local color = if row == 1 then C.Cream else C.Red
			local w, d = if alongX then length else 0.5, if alongX then 0.5 else length
			table.insert(list, { (x0 + x1) / 2, y, (z0 + z1) / 2, w, 0.7, d, color, "Rail" })
		end
	end
	side(-half, -half, -gate, -half)
	side(gate, -half, half, -half)
	side(-half, -half, -half, half)
	side(half, -half, half, half)
	side(-half, half, half, half)
	for _, corner in { { -half, -half }, { half, -half }, { -half, half }, { half, half } } do
		post(corner[1], corner[2], true)
	end
	return list, gate, half
end

function Plots.build(root: Instance, ctx: any)
	local World, C = ctx.World, ctx.Theme.Colors
	local cfg = World.Plots
	local folder = Kit.folder(root, "Plots")
	for index = 1, cfg.Count do
		local cf = CFrame.new(ctx.Layout.plotX(index, cfg), 0, cfg.FrontZ + cfg.Size / 2)
		local plot = Kit.model(folder, `Plot_{index}`)
		plot:SetAttribute("PlotIndex", index)
		local list, gate, half = fence(cfg, C)

		-- Entrée : deux poteaux plus hauts, une ampoule sur chacun, rien au-dessus du passage
		for _, x in { -gate, gate } do
			table.insert(list, { x, 0, -half, 2.2, 5, 2.2, C.Teal, "Gate" })
			table.insert(list, { x, 2.4, -half, 2.5, 1.2, 2.5, C.Cream, "Band" })
			table.insert(list, { x, 5, -half, 2.9, 0.6, 2.9, C.Brass, "Cap" })
			Kit.bulb(plot, (cf * CFrame.new(x, 6.2, -half)).Position, 1.4, index * 2)
		end
		Kit.blocks(plot, cf, list, Kit.SOFT)

		local floor =
			Kit.box(plot, "Floor", Vector3.new(cfg.Size, 0.2, cfg.Size), cf * CFrame.new(0, -0.1, 0), C.Lawn, {
				Transparency = 1,
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				CastShadow = false,
			})
		plot.PrimaryPart = floor

		-- Panneau du propriétaire, à gauche du portillon quand on regarde la base
		local sign = cf * CFrame.new(gate + 6.4, 0, -half - 1.6)
		Kit.blocks(plot, sign, {
			{ -3.6, 0, 0, 0.8, 4, 0.8, C.WoodDark },
			{ 3.6, 0, 0, 0.8, 4, 0.8, C.WoodDark },
			{ 0, 2.6, -0.2, 9.4, 3.6, 0.7, C.Brass },
		}, Kit.SOFT)
		local board =
			Kit.box(plot, "Owner", Vector3.new(8.6, 2.8, 1), sign * CFrame.new(0, 4.4, -0.2), C.TealDark, Kit.SOFT)
		board.Material = Enum.Material.SmoothPlastic
		Kit.sign(board, Enum.NormalId.Front, "Plot.Free", C.White).Name = "OwnerText"

		-- Billot de l'enclume, à l'avant de la base : le joueur s'y entraîne face à la machine
		local spot = cfg.AnvilSpot
		local at = cf * CFrame.new(-spot.X, 0, -half + spot.Front)
		Kit.disc(plot, "Stump", 3, 0.7, at, C.WoodDark, Kit.SOFT)
		Kit.disc(plot, "Stump", 2.6, 0.78, at, C.Wood, Kit.SOFT)
		local anchor = Kit.box(plot, "AnvilSpot", Vector3.one, at * CFrame.new(0, 1.2, 0), C.Wood, Kit.DECOR)
		anchor.Transparency = 1

		local spawnPoint =
			Kit.box(plot, "Spawn", Vector3.one, cf * CFrame.new(0, 3, -half - cfg.SpawnFront), C.Wood, Kit.DECOR)
		spawnPoint.Transparency = 1
		CollectionService:AddTag(plot, Kit.Tags.Plot)
	end
end

return Plots
