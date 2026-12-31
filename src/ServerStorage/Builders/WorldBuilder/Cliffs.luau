--!strict
-- Falaises de la cuvette, comme dans Slash : blocs de terre en damier et en relief, herbe qui déborde en dents,
-- quelques lianes. Le mur avant descend en marches vers la machine.

local Kit = require(script.Parent.Kit)

local Cliffs = {}

function Cliffs.build(root: Instance, ctx: any)
	local World, C = ctx.World, ctx.Theme.Colors
	local lobby, alcove, cfg = World.Lobby, World.Alcove, World.Cliffs
	local rng = Random.new(lobby.Seed)
	local hw, H, outer = lobby.HalfWidth, lobby.CliffHeight, lobby.HalfWidth + lobby.Plateau
	local back, behind = lobby.BackZ + lobby.Plateau, alcove.BackZ - 14
	local cap, tone = cfg.GrassCap, lobby.Tone

	local solid = Kit.folder(root, "Cliffs")
	local function cliff(x0: number, x1: number, z0: number, z1: number, top: number)
		local a, b = Vector3.new(x0, -lobby.GroundThickness, z0), Vector3.new(x1, top - cap, z1)
		Kit.span(solid, "Earth", a, b, C.Earth)
		Kit.span(solid, "Grass", Vector3.new(x0, top - cap, z0), Vector3.new(x1, top, z1), C.Grass)
	end

	local blocks = Kit.folder(root, "CliffBlocks")
	local rowHeight = (H - cap) / cfg.Rows
	-- Habille une face : `a` → `b` au pied du mur, `normal` vers le joueur
	local function face(a: Vector3, b: Vector3, normal: Vector3, top: number, from: number?)
		local length = (b - a).Magnitude
		local dir = (b - a).Unit
		local alongX = math.abs(dir.X) > 0.5
		local columns = math.max(1, math.round(length / cfg.Column))
		local bottom = from or 0
		local rows = math.max(1, math.round((top - cap - bottom) / rowHeight))
		local width, height = length / columns, (top - cap - bottom) / rows
		local function piece(name: string, along: number, y: number, size: Vector3, color: Color3)
			local at = a + dir * along + normal * (size.Z / 2) + Vector3.new(0, y, 0)
			local turned = if alongX then size else Vector3.new(size.Z, size.Y, size.X)
			Kit.box(blocks, name, turned, CFrame.new(at), color, Kit.DECOR)
		end
		local previous = 0
		for c = 0, columns - 1 do
			local middle = (c + 0.5) * width
			for r = 0, rows - 1 do
				local dark = (r + c) % 2 == 1
				local relief = (if dark then cfg.Relief else cfg.Flat) + (if rng:NextNumber() < 0.12 then 0.5 else 0)
				local color = Kit.shade(C.Earth, if dark then -tone else tone)
				piece("Block", middle, bottom + (r + 0.5) * height, Vector3.new(width, height, relief), color)
			end
			-- Dent d'herbe : jamais deux de même longueur côte à côte
			local drop = previous
			while drop == previous do
				drop = cfg.Drips[rng:NextInteger(1, #cfg.Drips)]
			end
			previous = drop
			drop = math.min(drop, (top - cap - bottom) * 0.5) -- courtes sur les marches
			local color = Kit.shade(C.Grass, if c % 2 == 0 then tone else -tone)
			local depth = cfg.DripDepth
			piece("Drip", middle, top - (cap + drop) / 2, Vector3.new(width, cap + drop, depth), color)
			if rng:NextNumber() < cfg.TipChance then
				local tip = width * rng:NextNumber(0.35, 0.6)
				local shift = rng:NextNumber(-0.5, 0.5) * (width - tip)
				piece("Tip", middle + shift, top - cap - drop - 0.6, Vector3.new(tip, 1.4, depth * 0.85), color)
			end
			if rng:NextNumber() < cfg.VineChance then
				local x = middle + rng:NextNumber(-0.3, 0.3) * width
				for s = 1, rng:NextInteger(3, 7) do
					local y = top - cap - drop - s * 1.3 + 0.6
					local swing = if s % 2 == 0 then 0.35 else 0
					if y > 4 then
						piece("Vine", x + swing, y, Vector3.new(0.7, 1.35, 0.9), Kit.shade(C.Leaf, -tone))
					end
					if y > 4 and s % 3 == 0 then
						piece("Leaf", x + swing + 0.7, y, Vector3.new(1.1, 0.8, 0.7), Kit.shade(C.Leaf, 0.12))
					end
				end
			end
		end
	end

	-- Côtés et fond
	local front, X, Z = lobby.FrontZ, Vector3.xAxis, Vector3.zAxis
	cliff(-outer, -hw, front, lobby.BackZ, H)
	cliff(hw, outer, front, lobby.BackZ, H)
	cliff(-outer, outer, lobby.BackZ, back, H)
	face(Vector3.new(-hw, 0, front), Vector3.new(-hw, 0, lobby.BackZ), X, H)
	face(Vector3.new(hw, 0, front), Vector3.new(hw, 0, lobby.BackZ), -X, H)
	face(Vector3.new(-hw, 0, lobby.BackZ), Vector3.new(hw, 0, lobby.BackZ), -Z, H)

	-- Mur avant : deux marches, puis la falaise ; derrière la machine, la falaise continue
	for _, side in { -1, 1 } do
		local x = alcove.HalfWidth
		face(Vector3.new(side * x, 0, alcove.BackZ), Vector3.new(side * x, 0, front), -X * side, alcove.Steps[1].Height)
		for index, step in alcove.Steps do
			local far = x + step.Width
			cliff(math.min(side * x, side * far), math.max(side * x, side * far), behind, front, step.Height)
			face(Vector3.new(side * x, 0, front), Vector3.new(side * far, 0, front), Z, step.Height)
			x = far
			-- Flanc de la marche suivante, tourné vers la machine
			local next = alcove.Steps[index + 1]
			local rise = Vector3.new(side * x, 0, front)
			face(Vector3.new(side * x, 0, behind), rise, -X * side, if next then next.Height else H, step.Height)
		end
		cliff(math.min(side * x, side * outer), math.max(side * x, side * outer), behind, front, H)
		face(Vector3.new(side * x, 0, front), Vector3.new(side * hw, 0, front), Z, H)
	end
	cliff(-alcove.HalfWidth, alcove.HalfWidth, behind, alcove.BackZ, alcove.Steps[1].Height)

	-- Prairie à perte de vue : depuis le haut du tube, le monde ne s'arrête pas au bord des falaises
	local far, low = cfg.Horizon, H - 3
	local function meadow(x0: number, x1: number, z0: number, z1: number)
		local a, b = Vector3.new(x0, low - 4, z0), Vector3.new(x1, low, z1)
		Kit.span(solid, "Horizon", a, b, C.Grass, Kit.DECOR)
	end
	meadow(-far, far, back, far)
	meadow(-far, far, -far, behind)
	meadow(-far, -outer, behind, back)
	meadow(outer, far, behind, back)
end

return Cliffs
