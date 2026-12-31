--!strict
-- Les stands du lobby (docs/02 §3) : la Forge et la Vente contre le mur avant, les classements sur le mur de droite.
-- Noms lus par les prochains services : Stands/Forge/Zone, Stands/Sell/Zone, Boards/<nom>/Screen.
-- Repère d'un stand : l'avant regarde vers -Z local.

local Kit = require(script.Parent.Kit)

local Stands = {}

-- Baraque foraine : plancher, mur de planches, comptoir, toile rayée
local function stall(parent: Instance, name: string, cf: CFrame, second: string, ctx: any): Model
	local C, cfg = ctx.Theme.Colors, ctx.World.Stands
	local w = cfg.Width
	local model = Kit.model(parent, name)
	local list = {
		{ 0, 0, 0, w + 1, 0.5, 10, C.WoodDark, "Deck" },
		{ 0, 0.5, -2.6, w - 3, 2.8, 2, C.Teal, "Counter" },
		{ 0, 1.3, -2.7, w - 2.6, 0.7, 2.2, C.Cream, "Band" },
		{ 0, 3.3, -2.6, w - 2, 0.6, 3, C.Wood, "Top" },
	}
	for i = 0, 5 do
		local x = (i + 0.5) / 6 * w - w / 2
		table.insert(
			list,
			{ x, 0.5, 4, w / 6, 10.5, 0.8, Kit.shade(C.Wood, if i % 2 == 0 then 0.06 else -0.06), "Plank" }
		)
	end
	for _, x in { -w / 2 + 0.5, w / 2 - 0.5 } do
		table.insert(list, { x, 0.5, -4.2, 1.1, 8.6, 1.1, C.Teal, "Post" })
		table.insert(list, { x, 0.5, 3.8, 1.3, 11, 1.3, C.Teal, "Post" })
		table.insert(list, { x, 0.5, -4.2, 1.7, 0.8, 1.7, C.Brass, "Foot" })
	end
	Kit.blocks(model, cf, list, Kit.SOFT)

	-- Toile rayée, du mur vers l'avant, avec son bord à dents
	local stripes, back, front = 9, Vector3.new(0, 12, 4.6), Vector3.new(0, 9.2, -6.4)
	local slope = CFrame.lookAt(back, front)
	local length = (front - back).Magnitude
	local width = (w + 3) / stripes
	for i = 0, stripes - 1 do
		local x = (i + 0.5) * width - (w + 3) / 2
		local color = if i % 2 == 0 then C.Cream else second
		-- lookAt retourne l'axe X : les deux repères gardent la même bande au même endroit
		local at = cf * CFrame.new(x, 0, 0) * slope * CFrame.new(0, 0, -length / 2)
		Kit.box(model, "Awning", Vector3.new(width, 0.5, length), at, color, Kit.SOFT)
		local drop = if i % 2 == 0 then 1.9 else 1.4
		Kit.box(model, "Lip", Vector3.new(width, drop, 0.5), cf * CFrame.new(x, 9.3 - drop / 2, -6.5), color, Kit.SOFT)
	end

	-- Zone au sol, devant le comptoir
	local depth = cfg.ZoneDepth
	local z = -5.6 - depth / 2
	Kit.blocks(model, cf, {
		{ 0, 0, z - depth / 2, w, 0.16, 0.7, C.White, "Frame" },
		{ 0, 0, z + depth / 2, w, 0.16, 0.7, C.White, "Frame" },
		{ -w / 2, 0, z, 0.7, 0.16, depth, C.White, "Frame" },
		{ w / 2, 0, z, 0.7, 0.16, depth, C.White, "Frame" },
	}, Kit.DECOR)
	local zone = Kit.box(
		model,
		"Zone",
		Vector3.new(w, cfg.ZoneHeight, depth),
		cf * CFrame.new(0, cfg.ZoneHeight / 2, z),
		C.White,
		Kit.DECOR
	)
	zone.Transparency = 1
	return model
end

-- Marteau exposé : tête énorme, manche court
local function hammer(parent: Instance, at: CFrame, head: string, band: string, C: any)
	Kit.blocks(parent, at, {
		{ 0, -2.6, 0, 0.6, 3.6, 0.6, C.WoodDark },
		{ 0, 0.6, 0, 4, 2.4, 1.3, head },
		{ -1.7, 0.45, 0, 0.6, 2.7, 1.5, band },
		{ 1.7, 0.45, 0, 0.6, 2.7, 1.5, band },
	}, { Material = Enum.Material.SmoothPlastic, CanCollide = false, CanQuery = false, CanTouch = false })
end

local function forge(parent: Instance, cf: CFrame, ctx: any)
	local C = ctx.Theme.Colors
	local model = stall(parent, "Forge", cf, C.Red, ctx)
	hammer(model, cf * CFrame.new(-5, 4.4, 3), C.Wood, C.WoodDark, C)
	hammer(model, cf * CFrame.new(0, 4.4, 3), C.Iron, C.Brass, C)
	hammer(model, cf * CFrame.new(5, 4.4, 3), C.Teal, C.Signature, C)
	-- Fourneau et sa cheminée, à côté de la baraque
	local side = cf * CFrame.new(-13, 0, 1) * CFrame.Angles(0, -0.12, 0)
	Kit.blocks(model, side, {
		{ 0, 0, 0, 6, 5, 6, C.Stone },
		{ 0, 5, 0, 4.6, 1.6, 4.6, Kit.shade(C.Stone, -0.1) },
		{ 0, 6.6, 0, 2.8, 8, 2.8, C.Stone },
		{ 0, 14.6, 0, 3.6, 0.9, 3.6, C.Iron },
	}, Kit.SOFT)
	local fire =
		Kit.blocks(model, side, { { 0, 0.9, -2.9, 3.4, 2.4, 0.5, Kit.shade(C.Force, -0.35), "Fire" } }, Kit.DECOR)[1]
	fire.Material = Enum.Material.Neon
	local glow = Instance.new("PointLight")
	glow.Color = Kit.color(C.Force)
	glow.Range = 12
	glow.Brightness = 1
	glow.Parent = fire
	-- Enclume sur le comptoir
	Kit.blocks(model, cf * CFrame.new(3.6, 3.9, -2.6), {
		{ 0, 0, 0, 1.6, 0.5, 1.2, C.Iron },
		{ 0, 0.5, 0, 1, 0.5, 0.8, C.Iron },
		{ 0, 1, 0, 3, 0.8, 1.2, Kit.shade(C.Iron, 0.12) },
	}, Kit.DECOR)
	Kit.floating(model, (cf * CFrame.new(0, 15, -2)).Position, 15, 4, "Stand.Forge", C.Signature)
end

local function sell(parent: Instance, cf: CFrame, ctx: any)
	local C = ctx.Theme.Colors
	local model = stall(parent, "Sell", cf, C.Teal, ctx)
	-- Piles de pièces, balance, caisses
	for i, x in { -5.4, -4, -2.7 } do
		for k = 0, 2 + (i * 2) % 3 do
			local at = cf * CFrame.new(x, 3.9 + k * 0.36, -2.8 + (i % 2) * 0.5)
			Kit.disc(model, "Coin", 0.65, 0.32, at, if k % 2 == 0 then C.Signature else C.Brass, Kit.DECOR)
		end
	end
	Kit.blocks(model, cf * CFrame.new(3.4, 3.9, -2.6), {
		{ 0, 0, 0, 1.8, 0.4, 1.4, C.BrassDark },
		{ 0, 0.4, 0, 0.4, 2.6, 0.4, C.Brass },
		{ 0, 2.8, 0, 4.4, 0.35, 0.4, C.Brass },
		{ -2, 1.5, 0, 1.6, 0.3, 1.4, C.Brass },
		{ 2, 1.1, 0, 1.6, 0.3, 1.4, C.Brass },
	}, Kit.DECOR)
	for _, crate in { { 12.6, 0, 0, 0.1, 5 }, { 12.2, 5, 0.3, -0.25, 3.6 }, { 17, 0, 1.2, 0.35, 3.8 } } do
		local at = cf * CFrame.new(crate[1], crate[2], crate[3]) * CFrame.Angles(0, crate[4], 0)
		local s = crate[5]
		Kit.blocks(model, at, {
			{ 0, 0, 0, s, s, s, C.Wood },
			{ 0, 0, 0, s + 0.3, s * 0.18, s + 0.3, C.WoodDark },
			{ 0, s * 0.84, 0, s + 0.3, s * 0.18, s + 0.3, C.WoodDark },
		}, Kit.SOFT)
	end
	Kit.floating(model, (cf * CFrame.new(0, 15, -2)).Position, 15, 4, "Stand.Sell", C.Cash)
end

local function boards(root: Instance, ctx: any)
	local C, cfg, hw = ctx.Theme.Colors, ctx.World.Boards, ctx.World.Lobby.HalfWidth
	local folder = Kit.folder(root, "Boards")
	for index, name in { "Rarest", "Force", "Cash" } do
		local at = Vector3.new(hw - 2.4, 0, cfg.Z[index])
		local cf = CFrame.lookAt(at, at - Vector3.xAxis)
		local model = Kit.model(folder, name)
		local w, h = cfg.Width, cfg.Height
		Kit.blocks(model, cf, {
			{ 0, 0, 0, w + 3, 1, 4, C.Stone },
			{ -w / 2, 1, 0, 1.6, h + 1, 1.8, C.Teal },
			{ w / 2, 1, 0, 1.6, h + 1, 1.8, C.Teal },
			{ 0, 1, 0, w, 1.2, 1.6, C.Brass },
			{ 0, h, 0, w, 1.2, 1.6, C.Brass },
		}, Kit.SOFT)
		local flat = { Material = Enum.Material.SmoothPlastic, CanCollide = false, CanQuery = false, CanTouch = false }
		local screen = Kit.box(
			model,
			"Screen",
			Vector3.new(w - 1.6, h - 2.2, 0.6),
			cf * CFrame.new(0, h / 2 + 1.1, 0),
			C.Window,
			flat
		)
		local soon = Kit.sign(screen, Enum.NormalId.Front, "Board.Soon", C.White)
		soon.Size, soon.Position = UDim2.fromScale(0.8, 0.16), UDim2.fromScale(0.1, 0.42)
		local header =
			Kit.box(model, "Header", Vector3.new(w + 1, 3.4, 2.2), cf * CFrame.new(0, h + 2.2, -0.2), C.TealDark, flat)
		Kit.sign(header, Enum.NormalId.Front, "Board." .. name, C.Signature)
		for _, side in { -1, 1 } do
			Kit.bulb(model, (cf * CFrame.new(side * w / 2, h + 4.6, 0)).Position, 1.6, index + side)
		end
	end
end

function Stands.build(root: Instance, ctx: any)
	local cfg = ctx.World.Stands
	local folder = Kit.folder(root, "Stands")
	local function place(spot: any): CFrame
		return CFrame.new(spot.X, 0, spot.Z) * CFrame.Angles(0, math.pi, 0)
	end
	forge(folder, place(cfg.Forge), ctx)
	sell(folder, place(cfg.Sell), ctx)
	boards(root, ctx)
end

return Stands
