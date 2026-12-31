--!strict
-- Décor des étages, en volumes simples (docs/03 §4) : un repère contre le fond, quelques accessoires, l'avant dégagé.
-- Le rendu final d'un étage vient à l'étape 8. Repère local : milieu du fond, Y = 0 sur le sol, +Z vers le joueur.

local CollectionService = game:GetService("CollectionService")

local Kit = require(script.Parent.Kit)

local Floors = {}

local builders: { [string]: (Instance, CFrame, any) -> () } = {}

function builders.Meadow(parent: Instance, cf: CFrame, C: any)
	-- Moulin, un peu de travers
	local mill = cf * CFrame.new(-9, 0, 3.6) * CFrame.Angles(0, 0.08, 0)
	local rows = {}
	for i = 0, 4 do
		local width = 9.5 - i * 0.8
		local color = Kit.shade(C.Cream, if i % 2 == 0 then 0 else -0.06)
		table.insert(rows, { 0, i * 4, 0, width, 4, 5.4 - i * 0.4, color })
	end
	table.insert(rows, { 0, 20, 0, 8, 1.6, 5.4, C.Red })
	table.insert(rows, { 0, 21.6, 0, 5.4, 1.6, 4.4, Kit.shade(C.Red, -0.1) })
	table.insert(rows, { 0, 23.2, 0, 2.6, 1.4, 3, C.Red })
	table.insert(rows, { 0, 0, 2.7, 3, 5, 0.5, C.WoodDark })
	table.insert(rows, { 0, 9, 2.3, 2, 2.4, 0.5, C.Window })
	Kit.blocks(parent, mill, rows, Kit.SOFT)
	local wings = Kit.model(parent, "Wings")
	local hub = mill * CFrame.new(0, 18, 3.4)
	Kit.box(wings, "Hub", Vector3.new(1.8, 1.8, 1.4), hub, C.WoodDark, Kit.SOFT)
	for i = 1, 4 do
		local arm = hub * CFrame.Angles(0, 0, i * math.pi / 2)
		Kit.box(wings, "Arm", Vector3.new(0.7, 11, 0.5), arm * CFrame.new(0, 5.5, 0.2), C.WoodDark, Kit.SOFT)
		Kit.box(wings, "Sail", Vector3.new(2.8, 7.6, 0.3), arm * CFrame.new(1.5, 7, 0.1), C.White, Kit.SOFT)
	end
	wings.WorldPivot = hub
	wings:SetAttribute("SpinSpeed", 22)
	CollectionService:AddTag(wings, Kit.Tags.Spin)

	local leaf, dark = "#46C43A", "#34A82E"
	Kit.blocks(parent, cf, {
		{ 10, 0, 3, 2, 7, 2, C.Wood },
		{ 10, 6, 3, 9, 5, 5.4, dark },
		{ 10.6, 11, 3, 6.4, 3.6, 4.4, leaf },
		{ 17, 0, 3.4, 4.4, 3, 4, leaf },
		{ -18, 0, 3, 4, 2.6, 4, dark },
		{ 2, 0, 1.4, 14, 7, 1.6, "#8BE86F" }, -- collines du fond
		{ 14, 0, 1, 16, 10, 1, "#A5F08A" },
	}, Kit.SOFT)
	local flowers = {}
	for i, x in { -19.5, -15, 3, 6, 13, 19.4 } do
		local color = if i % 3 == 0 then C.White elseif i % 3 == 1 then C.Signature else "#FF8FC2"
		table.insert(flowers, { x, 0, 5.2, 0.4, 1.6, 0.4, dark })
		table.insert(flowers, { x, 1.5, 5.2, 1.3, 1, 1.3, color })
	end
	Kit.blocks(parent, cf, flowers, Kit.DECOR)
end

function builders.Savanna(parent: Instance, cf: CFrame, C: any)
	local leaf, dark = "#A8B83A", "#8E9E2C"
	Kit.disc(
		parent,
		"Sun",
		9,
		0.6,
		cf * CFrame.new(-7, 34, 0.5) * CFrame.Angles(math.pi / 2, 0, 0),
		"#FFE27A",
		Kit.DECOR
	)
	-- Baobab
	Kit.blocks(parent, cf * CFrame.new(9, 0, 3.4), {
		{ 0, 0, 0, 10, 3, 6, Kit.shade(C.Wood, -0.08) },
		{ 0, 3, 0, 8, 12, 5.4, C.Wood },
		{ -4, 13, 0, 3.4, 6, 3.4, C.Wood },
		{ 4, 12, 0, 3, 7, 3, Kit.shade(C.Wood, 0.08) },
		{ -6, 18, 0, 11, 3.4, 6, dark },
		{ 5.6, 18.4, 0, 12, 3.6, 6, leaf },
		{ 0, 21.4, 0, 12, 2.8, 5, leaf },
	}, Kit.SOFT)
	-- Acacia, herbes sèches, rocher
	Kit.blocks(parent, cf * CFrame.new(-14, 0, 3), {
		{ 0, 0, 0, 1.6, 11, 1.6, C.WoodDark },
		{ -0.6, 11, 0, 11, 2, 5.4, dark },
		{ 0.8, 13, 0, 7, 1.6, 4.4, leaf },
	}, Kit.SOFT)
	Kit.blocks(parent, cf, {
		{ -3.5, 0, 3, 6, 4, 4, "#C98A4A" },
		{ -5.4, 0, 4.2, 3, 2.4, 3, "#B4763A" },
		{ 0, 0, 0.8, 42, 9, 0.8, "#E8A94A" },
		{ -10, 9, 0.8, 14, 5, 0.8, "#E8A94A" },
	}, Kit.SOFT)
	local grass = {}
	for i, x in { -19, -9.4, 1, 17.6, 19.6 } do
		table.insert(grass, { x, 0, 5, 0.6, 2.4 + i % 2, 0.6, "#D89A2E" })
		table.insert(grass, { x + 0.9, 0, 5.2, 0.6, 1.8, 0.6, "#F7D06A" })
	end
	Kit.blocks(parent, cf, grass, Kit.DECOR)
end

function builders.Jungle(parent: Instance, cf: CFrame, C: any)
	local leaf, dark, rock = "#2FA83C", "#1F7F33", "#5F7466"
	-- Cascade entre deux falaises
	Kit.blocks(parent, cf, {
		{ -14, 0, 2.6, 8, 34, 5, rock },
		{ -13, 34, 2.6, 6, 6, 4.4, Kit.shade(rock, 0.08) },
		{ -1.4, 0, 2.2, 6, 28, 4.2, Kit.shade(rock, -0.08) },
		{ -7.4, 0, 1.6, 7, 38, 2.4, "#7FD9F2" },
		{ -7.4, 38, 1.8, 10, 3, 3.6, rock },
		{ -7.4, 0, 4.2, 9, 1, 3, "#BFF1FF" },
		{ -14, 40, 2.6, 7, 1.6, 5.6, leaf },
		{ -1.4, 28, 2.4, 7, 1.6, 5, leaf },
	}, Kit.SOFT)
	local streaks = {}
	for i, x in { -9.6, -7.2, -5.2 } do
		table.insert(streaks, { x, 3 + i * 4, 2.9, 0.7, 14, 0.2, "#E4FAFF" })
	end
	-- Lianes qui pendent du haut, grandes feuilles au sol
	for i, x in { 5, 8, 12, 16, 19, -19 } do
		local length = 12 + (i * 7) % 15
		table.insert(streaks, { x, 57 - length, 2 + i % 3, 0.9, length, 0.9, if i % 2 == 0 then dark else leaf })
		table.insert(streaks, { x + 0.7, 58 - length, 2 + i % 3, 1.8, 1.2, 0.8, leaf })
	end
	Kit.blocks(parent, cf, streaks, Kit.DECOR)
	Kit.blocks(parent, cf * CFrame.new(12, 0, 3), {
		{ 0, 0, 0, 2.6, 22, 2.6, C.WoodDark },
		{ 0, 20, 0, 13, 4, 5.6, dark },
		{ -1.4, 24, 0, 9, 3.6, 5, leaf },
		{ 1, 27.4, 0, 5, 2.4, 4, dark },
	}, Kit.SOFT)
	for i, x in { 6, 17.6, 19.4 } do
		for _, lean in { -0.6, 0, 0.6 } do
			local at = cf * CFrame.new(x, 0, 4 + i % 2) * CFrame.Angles(0, 0, lean) * CFrame.new(0, 2.6, 0)
			Kit.box(parent, "Leaf", Vector3.new(1.6, 5, 0.5), at, if lean == 0 then leaf else dark, Kit.DECOR)
		end
	end
end

function Floors.build(parent: Instance, id: string, cf: CFrame, C: any)
	builders[id](Kit.model(parent, "Diorama"), cf, C)
end

return Floors
