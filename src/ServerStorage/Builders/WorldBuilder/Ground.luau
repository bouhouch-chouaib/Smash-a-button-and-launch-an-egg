--!strict
-- Sol de la cuvette : pelouse en damier, parvis crème et bleu canard, chemin des bases, murs invisibles.

local Kit = require(script.Parent.Kit)

local Ground = {}

local FLAT = { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }

function Ground.build(root: Instance, ctx: any)
	local World, C = ctx.World, ctx.Theme.Colors
	local lobby, alcove = World.Lobby, World.Alcove
	local hw, tile, tone = lobby.HalfWidth, lobby.LawnTile, lobby.Tone

	-- Un seul grand sol solide ; les dalles sont peintes dessus
	local folder = Kit.folder(root, "Ground")
	local function lawn(x0: number, x1: number, z0: number, z1: number)
		for i = 0, math.ceil((x1 - x0) / tile) - 1 do
			for j = 0, math.ceil((z1 - z0) / tile) - 1 do
				local a = Vector3.new(x0 + i * tile, -lobby.GroundThickness, z0 + j * tile)
				local b = Vector3.new(math.min(a.X + tile, x1), 0, math.min(a.Z + tile, z1))
				Kit.span(folder, "Lawn", a, b, Kit.shade(C.Lawn, if (i + j) % 2 == 0 then tone else -tone))
			end
		end
	end
	lawn(-hw, hw, lobby.FrontZ, lobby.BackZ)
	lawn(-alcove.HalfWidth, alcove.HalfWidth, alcove.BackZ, lobby.FrontZ)

	-- Parvis : damier aux coins coupés en escalier, bordé de laiton
	local plaza = World.Plaza
	local paving = Kit.folder(root, "Plaza")
	local size = plaza.Tile
	local columns, rows = plaza.HalfWidth * 2 / size, (plaza.ToZ - plaza.FromZ) / size
	local function inside(i: number, j: number): boolean
		if i < 0 or j < 0 or i >= columns or j >= rows then
			return false
		end
		return math.min(i, columns - 1 - i) + math.min(j, rows - 1 - j) >= plaza.Corner
	end
	for i = 0, columns - 1 do
		for j = 0, rows - 1 do
			if not inside(i, j) then
				continue
			end
			local x, z = -plaza.HalfWidth + (i + 0.5) * size, plaza.FromZ + (j + 0.5) * size
			local color = if (i + j) % 2 == 0 then C.PlazaLight else C.PlazaDark
			Kit.box(
				paving,
				"Tile",
				Vector3.new(size, plaza.Height, size),
				CFrame.new(x, plaza.Height / 2, z),
				color,
				FLAT
			)
			for _, side in { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } } do
				if not inside(i + side[1], j + side[2]) then
					local along = side[1] == 0
					local edge = Vector3.new(if along then size + 0.8 else 0.8, 0.35, if along then 0.8 else size + 0.8)
					local at = CFrame.new(x + side[1] * size / 2, 0.175, z + side[2] * size / 2)
					Kit.box(paving, "Edge", edge, at, C.Brass, FLAT)
				end
			end
		end
	end

	-- Chemin : une allée devant les bases, un raccord vers le parvis, un pas devant chaque portillon
	local path = World.Path
	local walk = Kit.folder(root, "Path")
	local function lane(x0: number, x1: number, z0: number, z1: number)
		local countX = math.max(1, math.round((x1 - x0) / path.Tile))
		local countZ = math.max(1, math.round((z1 - z0) / path.Tile))
		local w, d = (x1 - x0) / countX, (z1 - z0) / countZ
		for i = 0, countX - 1 do
			for j = 0, countZ - 1 do
				local at = CFrame.new(x0 + (i + 0.5) * w, path.Height / 2, z0 + (j + 0.5) * d)
				local color = Kit.shade(C.Path, if (i + j) % 2 == 0 then tone else -tone)
				Kit.box(walk, "Tile", Vector3.new(w, path.Height, d), at, color, FLAT)
			end
		end
	end
	lane(-path.HalfWidth, path.HalfWidth, path.FromZ, path.ToZ)
	lane(-path.Link / 2, path.Link / 2, plaza.ToZ, path.FromZ)
	for index = 1, World.Plots.Count do
		local x = ctx.Layout.plotX(index, World.Plots)
		lane(x - World.Plots.GateWidth / 2, x + World.Plots.GateWidth / 2, path.ToZ, World.Plots.FrontZ + 1)
	end

	-- Murs invisibles tout autour, et de chaque côté de la machine : personne ne passe derrière
	local guards = Kit.folder(root, "Guards")
	local up = lobby.GuardHeight
	local function guard(name: string, x0: number, x1: number, z0: number, z1: number)
		Kit.invisible(guards, name, Vector3.new(x0, 0, z0), Vector3.new(x1, up, z1), true)
	end
	guard("Left", -hw - 2, -hw, lobby.FrontZ - 2, lobby.BackZ + 2)
	guard("Right", hw, hw + 2, lobby.FrontZ - 2, lobby.BackZ + 2)
	guard("Back", -hw, hw, lobby.BackZ, lobby.BackZ + 2)
	guard("FrontLeft", -hw, -World.Machine.Half, lobby.FrontZ - 2, lobby.FrontZ)
	guard("FrontRight", World.Machine.Half, hw, lobby.FrontZ - 2, lobby.FrontZ)
end

return Ground
