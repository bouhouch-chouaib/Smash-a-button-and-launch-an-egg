--!strict
-- Construit le lobby et la machine dans Workspace.Lobby, depuis Config. En mode édition seulement :
--   print(require(game.ServerStorage.Builders.WorldBuilder:Clone()).build())
-- (le :Clone() évite la version en cache d'un require précédent). Ne rien modifier à la main dans Workspace.Lobby :
-- tout est remplacé à la prochaine construction.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Kit = require(script.Kit)

local BUILT_BY = "WorldBuilder"

local WorldBuilder = {}

local function fresh(module: Instance): any
	return (require :: any)(module:Clone())
end

local function effect(className: string, values: { [string]: any })
	local found = Lighting:FindFirstChildOfClass(className) or Instance.new(className)
	for key, value in values do
		(found :: any)[key] = if typeof(value) == "string" then Color3.fromHex(value) else value
	end
	found.Parent = Lighting
end

local function light(cfg: any)
	Lighting.ClockTime = cfg.ClockTime
	Lighting.GeographicLatitude = cfg.GeographicLatitude
	Lighting.Brightness = cfg.Brightness
	Lighting.Ambient = Color3.fromHex(cfg.Ambient)
	Lighting.OutdoorAmbient = Color3.fromHex(cfg.OutdoorAmbient)
	effect("Atmosphere", cfg.Atmosphere)
	effect("BloomEffect", cfg.Bloom)
	effect("ColorCorrectionEffect", cfg.ColorCorrection)
	-- Le flou de profondeur cacherait le haut du tube
	local blur = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
	if blur then
		blur.Enabled = false
	end
end

function WorldBuilder.build(): string
	local config, shared = ReplicatedStorage.Config, ReplicatedStorage.Shared
	local strings = fresh(shared.Strings)
	local ctx = {
		World = fresh(config.World),
		Floors = fresh(config.Floors),
		Theme = fresh(config.Theme),
		Layout = fresh(shared.WorldLayout),
	}
	Kit.Tags, Kit.Colors, Kit.Font = ctx.World.Tags, ctx.Theme.Colors, ctx.Theme.Font
	Kit.text = function(key: string): string
		return strings.getIn("en", key)
	end

	local previous = workspace:FindFirstChild("Lobby")
	if previous and previous:GetAttribute("BuiltBy") ~= BUILT_BY then
		error("Workspace.Lobby n'a pas été construit par WorldBuilder : à vérifier avant de le remplacer")
	end

	local root = Instance.new("Folder")
	root.Name = "NewLobby"
	root:SetAttribute("BuiltBy", BUILT_BY)
	root.Parent = workspace
	local ok, problem = pcall(function()
		for _, name in { "Ground", "Cliffs", "Machine", "Plots", "Stands", "Decor" } do
			(require :: any)(script[name]).build(root, ctx)
		end
	end)
	if not ok then
		root:Destroy() -- l'ancien lobby reste en place
		error(problem)
	end
	if previous then
		previous:Destroy()
	end
	root.Name = "Lobby"

	-- Apparition de secours, au milieu du chemin (LobbyService place chacun devant sa base)
	local spawnPoint = Instance.new("SpawnLocation")
	spawnPoint.Name = "Spawn"
	spawnPoint.Anchored = true
	spawnPoint.CanCollide = false
	spawnPoint.Transparency = 1
	spawnPoint.Duration = 0
	spawnPoint.Size = Vector3.new(8, 1, 8)
	spawnPoint.CFrame = CFrame.new(0, 0.5, ctx.World.Path.FromZ)
	spawnPoint.Parent = root

	light(ctx.World.Lighting)
	StarterPlayer.CharacterWalkSpeed = ctx.World.WalkSpeed

	local parts = 0
	for _, item in root:GetDescendants() do
		if item:IsA("BasePart") then
			parts += 1
		end
	end
	return `[WorldBuilder] Lobby : {parts} pièces`
end

return WorldBuilder
