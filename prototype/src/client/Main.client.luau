--!strict
-- Client du prototype : approche du socle, jauge, frappe, fiche, essais automatiques.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local FloorMath = require(Shared.FloorMath)
local GaugeMath = require(Shared.GaugeMath)

local Animal = require(script.Parent.Animal)
local Audio = require(script.Parent.Audio)
local Fx = require(script.Parent.Fx)
local Hammer = require(script.Parent.Hammer)
local Hud = require(script.Parent.Hud)
local Scene = require(script.Parent.Scene)
local Tube = require(script.Parent.Tube)

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local enterPad = remotes:WaitForChild("EnterPad") :: RemoteFunction
local strikeRemote = remotes:WaitForChild("Strike") :: RemoteFunction
local leavePad = remotes:WaitForChild("LeavePad") :: RemoteEvent
local strikeDone = remotes:WaitForChild("StrikeDone") :: RemoteEvent
local trainTick = remotes:WaitForChild("TrainTick") :: RemoteEvent
local debugRequest = remotes:WaitForChild("Debug") :: RemoteEvent
local debugReply = remotes:WaitForChild("DebugReply") :: RemoteEvent

local W = Config.World
local C = Config.Colors

local stage = Instance.new("Folder")
stage.Name = "Stage"
stage.Parent = workspace
Fx.init(stage)
Audio.init(stage)
Tube.init(stage)
Hammer.init(stage)
Animal.init(stage)
Scene.init(stage)
Hud.init()

-- Le bouton de la machine s'enfonce vraiment, chez le joueur
local button = Instance.new("Part")
button.Name = "Button"
button.Size = Vector3.new(5, 1.4, 5)
button.Color = C.Red
button.Material = Enum.Material.SmoothPlastic
button.Anchored = true
button.Parent = stage

type Mode = "roam" | "asking" | "armed" | "scene"
local mode: Mode = "roam"
local mustLeave = false -- après RETOUR, il faut sortir du cercle avant de revenir
local startAt = 0
local clock = 0
local training = 0 -- temps restant avant de cacher la barre de Force
local tapAt = -10
local inside = 0 -- temps passé dans le cercle du socle
local request = 0 -- un retour du serveur trop vieux est ignoré
local forced: { [string]: number }? = nil -- prochain choix d'essai

local function characterRoot(): (BasePart?, Humanoid?)
	local character = player.Character
	if not character then
		return nil, nil
	end
	return character:FindFirstChild("HumanoidRootPart") :: BasePart?, character:FindFirstChildOfClass("Humanoid")
end

local function best(): number
	return player:GetAttribute("Best") or 1
end

-- Affiche la Force. Pendant une scène, on attend la fin pour ne rien dévoiler.
local function refresh()
	local force = player:GetAttribute("Force") or 0
	Hud.setForce(force, best())
	if not Scene.isActive() then
		local progress = force / FloorMath.nextForce(best(), Config.Floors, Config.BeyondForce)
		Tube.refresh(best(), FloorMath.crackLevel(math.clamp(progress, 0, 1)))
	end
end

local function lockPlayer(locked: boolean)
	local root, humanoid = characterRoot()
	if root and humanoid then
		root.Anchored = locked
		humanoid.WalkSpeed = if locked then 0 else 16 -- sinon les jambes courent sur place
		if locked then
			local height = humanoid.HipHeight + root.Size.Y / 2 + 0.6
			root.CFrame = CFrame.new(W.Pad + Vector3.new(0, height, 0))
		end
	end
	GuiService.TouchControlsEnabled = not locked
	Hud.tap.Visible = locked
end

-- Rend la main au joueur, quoi qu'il se soit passé
local function release()
	request += 1
	if Scene.isActive() then
		Scene.stop()
	end
	mode = "roam"
	mustLeave = true
	lockPlayer(false)
	Hud.setPad(false)
	Hud.setForceVisible(true)
	leavePad:FireServer()
	local camera = workspace.CurrentCamera
	local _, humanoid = characterRoot()
	camera.CameraType = Enum.CameraType.Custom
	camera.FieldOfView = 70
	if humanoid then
		camera.CameraSubject = humanoid
	end
	refresh()
end

local function goBack()
	local root = characterRoot()
	release()
	if root then
		root.CFrame = CFrame.new(W.Exit)
	end
end

-- Demande une jauge au serveur, puis la montre
local function arm()
	mode = "asking"
	request += 1
	local id = request
	Hud.setPad(false)
	workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	task.spawn(function()
		local ok, reply
		-- Le serveur peut voir le joueur avec un peu de retard : on redemande avant d'abandonner
		for _ = 1, 6 do
			ok, reply = pcall(function()
				return enterPad:InvokeServer()
			end)
			if id ~= request then
				return
			end
			if ok and reply and reply.ok then
				break
			end
			task.wait(0.2)
			if id ~= request then
				return
			end
		end
		if ok and reply and reply.ok then
			startAt = reply.startAt
			mode = "armed"
			Hud.setPad(true)
			Hud.setForceVisible(false)
			refresh()
		else
			release()
			mustLeave = false -- pas de réponse : il pourra réessayer sans sortir du cercle
		end
	end)
end

local function finishScene()
	if not Scene.isActive() then
		return
	end
	strikeDone:FireServer(Scene.wasSkipped())
	Scene.stop()
	refresh()
	arm()
end

local function press()
	local now = workspace:GetServerTimeNow()
	local position = GaugeMath.positionAt(now - startAt, Config.Gauge)
	local choice = forced
	forced = nil
	local zone = (choice and choice.zone) or GaugeMath.zoneAt(position, Config.Gauge)
	mode = "scene"
	request += 1
	local id = request
	Hud.setPad(false)
	Hud.closePanel()
	Scene.begin(zone)
	task.spawn(function()
		local ok, reply = pcall(function()
			return strikeRemote:InvokeServer(now, choice)
		end)
		if id ~= request or not Scene.isActive() then
			return
		end
		if ok and reply and reply.ok then
			Scene.setResult(reply)
		else
			-- Refus ou coupure : la jauge revient, rien n'est perdu
			Scene.stop()
			arm()
		end
	end)
	-- Le serveur ne répond plus du tout : on rend la main
	task.delay(5, function()
		if id == request and Scene.isActive() and Scene.time() :: number <= Config.Strike.Hush then
			release()
		end
	end)
end

local function onTap()
	if mode == "armed" then
		press()
	elseif mode == "scene" and Scene.isDone() then
		finishScene()
	end
end

local function onSkip()
	if mode == "scene" and Scene.canSkip() then
		Scene.skip()
	end
end

----------------------------------------------------------------------------------------------------
-- Commandes : souris, doigt, clavier, manette

local context = Instance.new("InputContext")
context.Name = "Strike"
context.Priority = 2000
context.Sink = true
context.Enabled = false
local function action(name: string, uiButton: GuiButton, keys: { Enum.KeyCode }, run: () -> ())
	local instance = Instance.new("InputAction")
	instance.Name = name
	instance.Type = Enum.InputActionType.Bool
	for _, key in keys do
		local binding = Instance.new("InputBinding")
		binding.KeyCode = key
		binding.Parent = instance
	end
	local touch = Instance.new("InputBinding")
	touch.UIButton = uiButton
	touch.Parent = instance
	instance.Pressed:Connect(run)
	instance.Parent = context
end
action("Hit", Hud.tap, { Enum.KeyCode.Space, Enum.KeyCode.ButtonR2, Enum.KeyCode.ButtonA }, onTap)
action("Skip", Hud.skip, { Enum.KeyCode.ButtonX }, onSkip)
action("Back", Hud.back, { Enum.KeyCode.ButtonB }, function()
	if mode == "armed" then
		goBack()
	end
end)
context.Parent = ReplicatedStorage

----------------------------------------------------------------------------------------------------
-- Essai automatique : n frappes d'affilée, tirées au hasard dans tous les cas possibles

type Auto = {
	total: number,
	left: number,
	wait: number,
	speed: number,
	errors: number,
	skips: number,
	frames: number,
	seconds: number,
	slow: number,
	worst: number,
	willSkip: boolean,
}
local auto: Auto? = nil
local random = Random.new()

local function endAuto(run: Auto)
	auto = nil
	Scene.speed, Tube.speed = 1, 1
	debugRequest:FireServer("fast", { "0" })
	local text = string.format(
		"%d/%d frappes, %d PASSER, %d erreur(s) | %.0f images/s en moyenne, %.1f %% sous 30, pire image %.0f ms",
		run.total - run.left,
		run.total,
		run.skips,
		run.errors,
		run.frames / math.max(run.seconds, 0.001),
		run.slow / math.max(run.frames, 1) * 100,
		run.worst * 1000
	)
	print("[AUTO]", text)
	player:SetAttribute("AutoReport", text)
	Hud.note(text, 20)
end

local function startAuto(total: number, speed: number)
	player:SetAttribute("AutoReport", nil)
	auto = {
		total = total,
		left = total,
		wait = 0.5,
		speed = speed,
		errors = 0,
		skips = 0,
		frames = 0,
		seconds = 0,
		slow = 0,
		worst = 0,
		willSkip = false,
	}
	Scene.speed, Tube.speed = speed, speed
	debugRequest:FireServer("fast", { "1" })
	Hud.closePanel()
	if mode == "roam" then
		local root = characterRoot()
		if root then
			mustLeave = false
			root.CFrame = CFrame.new(W.Pad + Vector3.new(0, 4, 0))
		end
	end
end

local function stepAuto(run: Auto, dt: number)
	if mode == "scene" then
		run.frames += 1
		run.seconds += dt
		run.worst = math.max(run.worst, dt)
		if dt > 1 / 29 then
			run.slow += 1
		end
	end
	if mode == "armed" then
		run.wait -= dt
		if run.wait <= 0 then
			if run.left <= 0 then
				endAuto(run)
				return
			end
			run.left -= 1
			run.wait = random:NextNumber(0.05, 0.4)
			run.willSkip = random:NextNumber() < 0.25
			-- Une frappe sur quatre est tirée normalement ; les autres couvrent tous les cas, percées comprises
			if run.left % 4 ~= 0 then
				forced = {
					floor = random:NextInteger(1, #Config.Floors),
					rarity = random:NextInteger(1, #Config.Rarities),
					size = random:NextInteger(1, #Config.Sizes),
					mutation = random:NextInteger(1, #Config.Mutations),
					zone = random:NextInteger(1, 3),
				}
				if random:NextNumber() < 0.3 then
					(forced :: any).breaks = 1
				end
			end
			press()
		end
	elseif mode == "scene" then
		if run.willSkip and Scene.canSkip() then
			run.willSkip = false
			run.skips += 1
			onSkip()
		elseif Scene.isDone() then
			finishScene()
		end
	end
end

local glassHidden = false
local function toggleGlass()
	glassHidden = not glassHidden
	for _, item in workspace.World.Tower:GetDescendants() do
		if item.Name == "GlassFront" then
			(item :: BasePart).Transparency = if glassHidden then 1 else 0.82
		end
	end
end

debugReply.OnClientEvent:Connect(function(name: string, words: any)
	if name == "stats" then
		Hud.note(words, 12)
	elseif name == "glass" then
		toggleGlass()
	elseif name == "panel" then
		Hud.togglePanel()
	elseif name == "auto" then
		startAuto(
			math.clamp(math.floor(tonumber(words[1]) or 60), 1, 500),
			math.clamp(tonumber(words[2]) or 1, 0.1, 10)
		)
	elseif name == "strike" then
		local function pick(index: number, limit: number): number?
			local value = tonumber(words[index])
			return if value then math.clamp(math.floor(value), 1, limit) else nil
		end
		local choice: { [string]: number } = {}
		choice.floor = pick(1, #Config.Floors) or 1
		choice.rarity = pick(2, #Config.Rarities) or 1
		choice.size = pick(3, #Config.Sizes) or 1
		choice.mutation = pick(4, #Config.Mutations) or 1
		forced = choice
		if mode == "armed" then
			press()
		else
			Hud.note("Va sur le socle : la prochaine frappe donnera ce choix.", 4)
		end
	end
end)
Hud.debug = function(name: string, words: { any })
	debugRequest:FireServer(name, words)
end

----------------------------------------------------------------------------------------------------
-- Chaque image

local function step(dt: number)
	clock += dt
	local root, humanoid = characterRoot()
	Fx.update(if Scene.isHeld() then 0 else dt * Scene.speed)

	local distance = math.huge
	if root then
		local delta = root.Position - W.Pad
		distance = Vector2.new(delta.X, delta.Z).Magnitude
	end
	if mode == "roam" then
		if mustLeave and distance > W.PadRadius + 2 then
			mustLeave = false
		end
		inside = if distance < W.PadRadius then inside + dt else 0
		-- Un court délai : le serveur doit avoir vu le joueur arriver avant qu'on le fige
		if not mustLeave and inside > 0.15 and humanoid and humanoid.Health > 0 then
			inside = 0
			lockPlayer(true)
			arm()
		end
	end

	if auto then
		stepAuto(auto, dt)
	end

	if mode == "armed" or mode == "asking" then
		local position, look = Scene.padShot()
		local camera = workspace.CurrentCamera
		camera.CameraType = Enum.CameraType.Scriptable
		local goal = CFrame.lookAt(position, look)
		camera.CFrame = camera.CFrame:Lerp(goal, 1 - math.exp(-dt * 9))
		camera.FieldOfView += (78 - camera.FieldOfView) * (1 - math.exp(-dt * 9))
		Hud.setNeedle(GaugeMath.positionAt(workspace:GetServerTimeNow() - startAt, Config.Gauge), clock)
	end
	if mode == "scene" then
		Scene.holdAt = player:GetAttribute("HoldAt")
		if Scene.step(dt) and Scene.isDone() and Scene.cardAge() > Config.Strike.CardStay then
			finishScene()
		end
	else
		Scene.renderIdle(clock)
		Tube.bulbsBreathe(clock)
	end

	button.CFrame = CFrame.new(W.Button + Vector3.new(0, 1.9 - Scene.buttonPress() * 0.7, 0))
	training -= dt
	Hud.setTraining(training > 0 and mode == "roam")
	if root then
		local tap = (clock - tapAt) / 0.45
		Hammer.render(root, Scene.time(), clock, if mode == "roam" and tap < 1 then tap else nil)
	else
		Hammer.hide()
	end
	context.Enabled = mode ~= "roam"
end

-- Une erreur ne doit jamais bloquer la caméra ni les contrôles
RunService:BindToRenderStep("Prototype", Enum.RenderPriority.Camera.Value + 1, function(dt: number)
	local ok, problem = xpcall(step, function(message)
		return debug.traceback(tostring(message))
	end, dt)
	if not ok then
		warn("[PROTOTYPE]", problem)
		if auto then
			auto.errors += 1
		end
		release()
		if auto then
			mustLeave = false -- l'essai automatique repart tout seul
		end
	end
end)

trainTick.OnClientEvent:Connect(function(_won: number)
	training = 1.2
	tapAt = clock
	-- Le son et les étincelles tombent quand le marteau touche
	task.delay(0.4, function()
		Audio.play("anvil", 0.94 + random:NextNumber() * 0.12)
		Fx.burst({
			count = 5,
			at = W.Anvil + Vector3.new(0, 3.8, 0),
			color = C.Signature,
			speed = 14,
			lift = 14,
			size = 0.45,
			life = 0.4,
			neon = true,
		})
	end)
end)

-- Un plafond qui se fissure davantage s'entend de loin
local lastCrack = 0
player:GetAttributeChangedSignal("Force"):Connect(function()
	if Scene.isActive() then
		return
	end
	refresh()
	local progress = player:GetAttribute("Force") / FloorMath.nextForce(best(), Config.Floors, Config.BeyondForce)
	local level = FloorMath.crackLevel(math.clamp(progress, 0, 1)) + (if progress >= 1 then 1 else 0)
	if level > lastCrack then
		Audio.play("ceiling_crack")
		Fx.burst({
			kind = "Shard",
			count = 5,
			at = Vector3.new(0, Tube.ceilingY(best()), 0),
			area = Vector3.new(10, 0, 10),
			color = C.Glass,
			speed = 8,
			size = 2.5,
			life = 1.2,
		})
	end
	lastCrack = level
end)
player:GetAttributeChangedSignal("Best"):Connect(function()
	lastCrack = 0
end)

local function onCharacter(character: Model)
	if mode ~= "roam" then
		release()
	end
	mustLeave = false
	character:WaitForChild("HumanoidRootPart")
	character:WaitForChild("RightHand", 5)
	character:WaitForChild("LeftHand", 5)
	Hammer.attach(character)
end
player.CharacterAdded:Connect(onCharacter)
if player.Character then
	task.spawn(onCharacter, player.Character)
end
refresh()
