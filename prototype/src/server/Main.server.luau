--!strict
-- Serveur du prototype : Force, jauge, tirages. Aucune sauvegarde, aucun argent (docs/08, étape 0).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local FloorMath = require(Shared.FloorMath)
local GaugeMath = require(Shared.GaugeMath)
local RollMath = require(Shared.RollMath)
local World = require(script.Parent.World)

type State = {
	force: number,
	best: number, -- étage le plus haut déjà ouvert
	trained: boolean,
	startAt: number?, -- départ de l'aiguille ; nil = pas sur le socle
	lastStrike: number,
	fast: boolean, -- essai automatique : pas de délai entre deux frappes
	strikes: number,
	skips: number,
	perfects: number,
	trainSeconds: number,
	joinedAt: number,
	firstStrikeAt: number?,
}

local states: { [Player]: State } = {}
local luck = Random.new()
local function random(): number
	return luck:NextNumber()
end

World.build()

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
local function remote(className: string, name: string): any
	local instance = Instance.new(className)
	instance.Name = name
	instance.Parent = remotes
	return instance
end
local enterPad = remote("RemoteFunction", "EnterPad")
local strike = remote("RemoteFunction", "Strike")
local leavePad = remote("RemoteEvent", "LeavePad")
local strikeDone = remote("RemoteEvent", "StrikeDone")
local trainTick = remote("RemoteEvent", "TrainTick")
local debugRequest = remote("RemoteEvent", "Debug")
local debugReply = remote("RemoteEvent", "DebugReply")
remotes.Parent = ReplicatedStorage

-- Les commandes d'essai ne servent qu'au créateur, ou dans Studio
local function isTester(player: Player): boolean
	return RunService:IsStudio() or (game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId)
end

local function publish(player: Player, state: State)
	state.best = math.max(state.best, 1)
	player:SetAttribute("Force", state.force)
	player:SetAttribute("Best", state.best)
end

local function near(player: Player, place: Vector3, radius: number): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return false
	end
	local delta = root.Position - place
	return Vector2.new(delta.X, delta.Z).Magnitude <= radius
end

local function gain(state: State): number
	return Config.Anvil.Gain[math.min(state.best, #Config.Anvil.Gain)]
end

-- Tirage complet, décidé avant que l'œuf parte. `forced` : choix de la commande d'essai.
local function resolve(state: State, zone: number, forced: { [string]: number }?): { [string]: any }
	local pick = forced or {}
	local floor = pick.floor or FloorMath.floorFor(state.force, Config.Floors)
	local chance = Config.Luck.Hammer * (if zone == 3 then Config.Luck.Perfect else 1)
	local exponent = Config.Luck.BonusExponent
	local rarity = pick.rarity or RollMath.pick(RollMath.rarityWeights(Config.Rarities, zone, chance), random)
	local rank = RollMath.pickRank(Config.Ranks, rarity, random)
	local size = pick.size or RollMath.pick(RollMath.bonusWeights(Config.Sizes, chance, exponent), random)
	local mutation = pick.mutation or RollMath.pick(RollMath.bonusWeights(Config.Mutations, chance, exponent), random)
	local breaks = if pick.floor then pick.breaks == 1 else floor > state.best
	local won = 0
	if state.trained and pick.floor == nil then
		won = Config.Anvil.StrikeSeconds[zone] / Config.Anvil.Interval * gain(state)
	end
	return {
		ok = true,
		zone = zone,
		floor = floor,
		rarity = rarity,
		rank = rank,
		size = size,
		mutation = mutation,
		income = Config.Floors[floor].Income
			* Config.Ranks[rank].Income
			* Config.Sizes[size].Income
			* Config.Mutations[mutation].Income,
		oneIn = RollMath.oneIn(Config, rank, size, mutation),
		force = won,
		breaks = breaks,
	}
end

enterPad.OnServerInvoke = function(player: Player)
	local state = states[player]
	if not state or not near(player, Config.World.Pad, Config.World.PadRadius + 6) then
		return { ok = false, reason = "loin" }
	end
	state.startAt = workspace:GetServerTimeNow()
	return { ok = true, startAt = state.startAt }
end

strike.OnServerInvoke = function(player: Player, shownAt: unknown, forced: unknown)
	local state = states[player]
	if not state or not state.startAt then
		return { ok = false, reason = "socle" }
	end
	local now = workspace:GetServerTimeNow()
	if not state.fast and now - state.lastStrike < Config.Strike.MinDelay then
		return { ok = false, reason = "delai" }
	end
	if typeof(shownAt) ~= "number" or shownAt ~= shownAt then
		return { ok = false, reason = "heure" }
	end
	local pressed = math.clamp(shownAt, math.max(now - Config.Strike.MaxLag, state.startAt), now)
	local zone = GaugeMath.zoneAt(GaugeMath.positionAt(pressed - state.startAt, Config.Gauge), Config.Gauge)

	-- Choix d'essai : chaque valeur est bornée, le reste est tiré normalement
	local choice: { [string]: number }? = nil
	if typeof(forced) == "table" and isTester(player) then
		local clean: { [string]: number } = {}
		local limits = {
			floor = #Config.Floors,
			rarity = #Config.Rarities,
			size = #Config.Sizes,
			mutation = #Config.Mutations,
			zone = 3,
			breaks = 1, -- joue la première percée
		}
		for key, limit in limits do
			local value = (forced :: any)[key]
			if typeof(value) == "number" and value == value then
				clean[key] = math.clamp(math.floor(value), 1, limit)
			end
		end
		choice = clean
		zone = clean.zone or zone
	end

	local result = resolve(state, zone, choice)
	state.startAt = nil
	state.lastStrike = now
	state.strikes += 1
	state.firstStrikeAt = state.firstStrikeAt or now
	if zone == 3 then
		state.perfects += 1
	end
	state.force += result.force
	if not choice then
		state.best = math.max(state.best, result.floor) -- un essai n'ouvre pas d'étage
	end
	publish(player, state)
	return result
end

leavePad.OnServerEvent:Connect(function(player: Player)
	local state = states[player]
	if state then
		state.startAt = nil
	end
end)

strikeDone.OnServerEvent:Connect(function(player: Player, skipped: unknown)
	local state = states[player]
	if state and skipped == true then
		state.skips += 1
	end
end)

-- Ce que la porte de l'étape 0 demande de noter pour chaque testeur
local function report(state: State): string
	local now = workspace:GetServerTimeNow()
	local first = state.firstStrikeAt
	return string.format(
		"%.1f min | %d frappes (%d PASSER, %d PARFAIT) | 1re frappe : %s | entraînement : %d s | Force %d | étage %d",
		(now - state.joinedAt) / 60,
		state.strikes,
		state.skips,
		state.perfects,
		if first then string.format("%d s", first - state.joinedAt) else "jamais",
		state.trainSeconds,
		state.force,
		state.best
	)
end

local function command(player: Player, name: string, words: { string })
	local state = states[player]
	if not state or not isTester(player) then
		return
	end
	if name == "force" then
		state.force = math.clamp(tonumber(words[1]) or 0, 0, 1e9)
		publish(player, state)
	elseif name == "reset" then
		state.force, state.best, state.trained = 0, 1, false
		state.strikes, state.skips, state.perfects, state.trainSeconds = 0, 0, 0, 0
		state.joinedAt, state.firstStrikeAt = workspace:GetServerTimeNow(), nil
		publish(player, state)
	elseif name == "fast" then
		state.fast = words[1] == "1"
	elseif name == "stats" then
		local text = report(state)
		print("[ESSAI]", text)
		debugReply:FireClient(player, "stats", text)
	else
		-- /strike, /auto, /glass, /panel : joués par le client
		debugReply:FireClient(player, name, words)
	end
end

debugRequest.OnServerEvent:Connect(function(player: Player, name: unknown, words: unknown)
	if typeof(name) ~= "string" or typeof(words) ~= "table" then
		return
	end
	local clean: { string } = {}
	for index = 1, 4 do
		local word = (words :: any)[index]
		if typeof(word) == "string" or typeof(word) == "number" then
			clean[index] = tostring(word)
		end
	end
	command(player, name, clean)
end)

for _, name in { "force", "strike", "auto", "stats", "reset", "glass", "panel" } do
	local chat = Instance.new("TextChatCommand")
	chat.Name = name
	chat.PrimaryAlias = "/" .. name
	chat.Triggered:Connect(function(source: TextSource, text: string)
		local player = Players:GetPlayerByUserId(source.UserId)
		if player then
			local words = string.split(text, " ")
			table.remove(words, 1)
			command(player, name, words)
		end
	end)
	chat.Parent = TextChatService
end

local function join(player: Player)
	if states[player] then
		return
	end
	local state: State = {
		force = 0,
		best = 1,
		trained = false,
		lastStrike = 0,
		fast = false,
		strikes = 0,
		skips = 0,
		perfects = 0,
		trainSeconds = 0,
		joinedAt = workspace:GetServerTimeNow(),
	}
	states[player] = state
	publish(player, state)
	-- Le chronomètre part quand le joueur peut vraiment jouer
	if player.Presence ~= Enum.PlayerPresence.Connected then
		player:GetPropertyChangedSignal("Presence"):Once(function()
			state.joinedAt = workspace:GetServerTimeNow()
		end)
	end
end
Players.PlayerAdded:Connect(join)
for _, player in Players:GetPlayers() do
	join(player)
end
Players.PlayerRemoving:Connect(function(player: Player)
	local state = states[player]
	if state then
		print("[ESSAI] départ :", report(state))
		states[player] = nil
	end
end)

-- Entraînement : être dans le cercle de l'enclume suffit
task.spawn(function()
	while true do
		task.wait(Config.Anvil.Interval)
		for player, state in states do
			if not state.startAt and near(player, Config.World.Anvil, Config.Anvil.Radius) then
				local won = gain(state)
				state.trained = true
				state.force += won
				state.trainSeconds += Config.Anvil.Interval
				publish(player, state)
				trainTick:FireClient(player, won)
			end
		end
	end
end)
