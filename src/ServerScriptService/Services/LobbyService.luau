--!strict
-- Donne une base à chaque joueur et le fait apparaître devant, face à la machine.
-- Provisoire : PlotService prendra la suite à l'étape 5 (animaux, revenu).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local World = require(ReplicatedStorage.Config.World)

local LobbyService = {}

local plots: { Model } = {}
local owned: { [Player]: Model } = {}

local function release(player: Player)
	local plot = owned[player]
	if plot then
		owned[player] = nil
		plot:SetAttribute("OwnerUserId", nil)
		plot:SetAttribute("OwnerName", nil)
	end
end

local function claim(player: Player): Model?
	for _, plot in plots do
		if plot:GetAttribute("OwnerUserId") == nil then
			plot:SetAttribute("OwnerUserId", player.UserId)
			plot:SetAttribute("OwnerName", player.DisplayName)
			owned[player] = plot
			return plot
		end
	end
	warn("[LobbyService] Plus de base libre : la taille du serveur doit être " .. World.Plots.Count)
	return nil
end

local function place(player: Player, character: Model)
	local plot = owned[player]
	local spot = plot and plot:FindFirstChild("Spawn") :: BasePart?
	if not spot or not character:WaitForChild("HumanoidRootPart", 10) then
		return
	end
	task.wait() -- Roblox pose d'abord le personnage sur l'apparition de secours
	if character.Parent then
		character:PivotTo(spot.CFrame)
	end
end

local function join(player: Player)
	claim(player)
	player.CharacterAdded:Connect(function(character)
		place(player, character)
	end)
	if player.Character then
		place(player, player.Character)
	end
end

function LobbyService:Init()
	for _, plot in CollectionService:GetTagged(World.Tags.Plot) do
		table.insert(plots, plot :: Model)
	end
	-- Les bases du milieu d'abord : ce sont les plus proches de la machine
	local middle = (World.Plots.Count + 1) / 2
	table.sort(plots, function(a, b)
		local ia, ib = a:GetAttribute("PlotIndex") :: number, b:GetAttribute("PlotIndex") :: number
		local da, db = math.abs(ia - middle), math.abs(ib - middle)
		return if da == db then ia < ib else da < db
	end)
end

function LobbyService:Start()
	Players.PlayerAdded:Connect(join)
	Players.PlayerRemoving:Connect(release)
	for _, player in Players:GetPlayers() do
		task.spawn(join, player)
	end
end

return LobbyService
