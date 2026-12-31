--!strict
-- Fête foraine autour de la cuvette : arbres et tentes sur les hauteurs, guirlandes de fanions au bord du parvis.
-- Rien n'a de collision.

local CollectionService = game:GetService("CollectionService")

local Kit = require(script.Parent.Kit)

local Decor = {}

local function tent(parent: Instance, cf: CFrame, k: number, C: any)
	local model = Kit.model(parent, "Tent")
	local list = {}
	for i = 0, 6 do
		table.insert(list, { (i - 3) * 2.3, 0, 0, 2.3, 8, 15.6, if i % 2 == 0 then C.Red else C.Cream, "Cloth" })
	end
	table.insert(list, { 0, 0, -7.9, 4.4, 6, 0.4, C.Window, "Door" })
	table.insert(list, { 0, 0, 7.9, 4.4, 6, 0.4, C.Window, "Door" })
	table.insert(list, { 0, 7.4, 0, 18, 1.2, 17.6, C.Brass, "Rim" })
	for i, width in { 16.6, 12.8, 9, 5.4, 2.4 } do
		local color = if i % 2 == 1 then C.Cream else C.Red
		table.insert(list, { 0, 6.4 + i * 2.2, 0, width, 2.2, width, color, "Roof" })
	end
	table.insert(list, { 0, 19.6, 0, 0.5, 4, 0.5, C.BrassDark, "Pole" })
	table.insert(list, { 1.5, 21.6, 0, 2.8, 1.8, 0.3, C.Teal, "Flag" })
	Kit.blocks(model, cf, list, Kit.SOFT, k)
end

local function tree(parent: Instance, at: Vector3, k: number, rng: Random, C: any)
	local cf = CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
	local light = Kit.shade(C.Leaf, rng:NextNumber(0.06, 0.16))
	Kit.blocks(parent, cf, {
		{ 0, 0, 0, 1.8, 5, 1.8, C.WoodDark, "Trunk" },
		{ 0, 4.4, 0, 8.6, 4, 8.2, C.Leaf, "Leaves" },
		{ 0.4, 8.4, -0.3, 6.6, 3.6, 6.4, light, "Leaves" },
		{ 0, 12, 0.2, 3.8, 2.4, 3.6, C.Leaf, "Leaves" },
	}, Kit.DECOR, k)
end

local function heights(root: Instance, ctx: any)
	local World, C = ctx.World, ctx.Theme.Colors
	local lobby, cfg = World.Lobby, World.Heights
	local folder = Kit.folder(root, "Heights")
	local rng = Random.new(lobby.Seed + 1)
	local hw, H = lobby.HalfWidth, lobby.CliffHeight
	local taken = {}
	for _, spot in cfg.Tents do
		local cf = CFrame.new(spot.X, H, spot.Z) * CFrame.Angles(0, math.rad(spot.Yaw), 0)
		tent(folder, cf, spot.Scale, C)
		table.insert(taken, { spot.X, spot.Z, 14 * spot.Scale })
	end
	local lawn = cfg.LawnTent
	tent(folder, CFrame.new(lawn.X, 0, lawn.Z) * CFrame.Angles(0, math.rad(lawn.Yaw), 0), lawn.Scale, C)

	-- Arbres tirés au hasard sur le plateau, gardés s'ils ne touchent rien
	local edge = World.Alcove.HalfWidth + 20
	local placed = 0
	for _ = 1, cfg.Trees * 40 do
		if placed >= cfg.Trees then
			break
		end
		local x = rng:NextNumber(-hw - lobby.Plateau + 5, hw + lobby.Plateau - 5)
		local z = rng:NextNumber(World.Alcove.BackZ - 9, lobby.BackZ + lobby.Plateau - 5)
		local k = rng:NextNumber(0.9, 1.6)
		local r = 4.6 * k
		local above = math.abs(x) > hw + r or z > lobby.BackZ + r or (z < lobby.FrontZ - r and math.abs(x) > edge + r)
		for _, other in taken do
			above = above and math.sqrt((other[1] - x) ^ 2 + (other[2] - z) ^ 2) > other[3] + r + cfg.TreeGap - 6
		end
		if above then
			placed += 1
			table.insert(taken, { x, z, r })
			tree(folder, Vector3.new(x, H, z), k, rng, C)
		end
	end
end

local function garlands(root: Instance, ctx: any)
	local World, C, cfg = ctx.World, ctx.Theme.Colors, ctx.World.Garland
	local folder = Kit.folder(root, "Garlands")
	local colors = { C.Red, C.Cream, C.Teal, C.Signature }
	local function string(a: Vector3, b: Vector3)
		local n = cfg.Pieces
		local function point(t: number): Vector3
			return a:Lerp(b, t) - Vector3.new(0, cfg.Sag * 4 * t * (1 - t), 0)
		end
		for i = 1, n do
			local p, q = point((i - 1) / n), point(i / n)
			local link = CFrame.lookAt((p + q) / 2, q)
			Kit.box(folder, "Wire", Vector3.new(0.2, 0.2, (q - p).Magnitude + 0.1), link, C.WoodDark, Kit.DECOR)
			local flag = Kit.box(
				folder,
				"Pennant",
				Vector3.new(0.2, 2, 1.9),
				link * CFrame.new(0, -1.1, 0),
				colors[(i - 1) % 4 + 1],
				Kit.DECOR
			)
			flag:SetAttribute("Phase", i)
			CollectionService:AddTag(flag, Kit.Tags.Pennant)
			if i < n and i % 2 == 0 then
				Kit.bulb(folder, q - Vector3.new(0, 0.5, 0), 0.9, i / 2)
			end
		end
	end
	for _, side in { -1, 1 } do
		local previous = Vector3.new(side * (World.Machine.Half + 3), World.Machine.Foot - 1, World.Machine.Half + 2)
		for _, z in cfg.MastZ do
			local x = side * cfg.MastX
			Kit.blocks(folder, CFrame.new(x, 0, z), {
				{ 0, 0, 0, 3, 1.2, 3, C.TealDark, "Foot" },
				{ 0, 1.2, 0, 1.3, cfg.MastHeight - 1.2, 1.3, C.Teal, "Mast" },
				{ 0, 5, 0, 1.6, 1.4, 1.6, C.Cream, "Band" },
				{ 0, 10, 0, 1.6, 1.4, 1.6, C.Cream, "Band" },
				{ 0, cfg.MastHeight, 0, 2.2, 0.8, 2.2, C.Brass, "Cap" },
			}, Kit.SOFT)
			local top = Vector3.new(x, cfg.MastHeight, z)
			Kit.bulb(folder, top + Vector3.new(0, 1.8, 0), 2, 1)
			string(previous, top)
			previous = top
		end
	end
end

function Decor.build(root: Instance, ctx: any)
	heights(root, ctx)
	garlands(root, ctx)
end

return Decor
