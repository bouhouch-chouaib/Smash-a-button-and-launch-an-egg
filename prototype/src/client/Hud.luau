--!strict
-- Interface du prototype : Force, jauge, étages, annonces, fiche, PASSER, RETOUR, panneau d'essai.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local FloorMath = require(ReplicatedStorage.Shared.FloorMath)

local Hud = {}
local C = Config.Colors
local BULBS = 20
local FONT = Enum.Font.FredokaOne
local BODY = Font.fromName("BuilderSans", Enum.FontWeight.ExtraBold)

Hud.tap = nil :: any -- bouton invisible, tout l'écran
Hud.skip = nil :: any
Hud.back = nil :: any
Hud.debug = nil :: ((string, { any }) -> ())?

local scale: UIScale
local force: TextLabel
local training: Frame
local trainingFill: Frame
local trainingText: TextLabel
local gauge: Frame
local needle: Frame
local bulbs: { Frame } = {}
local strikeText: TextLabel
local ladder: Frame
local rungs: { { frame: Frame, label: TextLabel } } = {}
local announce: TextLabel
local announceScale: UIScale
local bars: { Frame } = {}
local flash: Frame
local card: Frame
local cardLines: { [string]: TextLabel } = {}
local cardStroke: UIStroke
local note: TextLabel
local panel: Frame

local SUFFIXES = { "", "K", "M", "B", "T" }
function Hud.number(value: number): string
	local index = 1
	while value >= 1000 and index < #SUFFIXES do
		value /= 1000
		index += 1
	end
	if index == 1 then
		return if value % 1 == 0 then tostring(value) else (string.format("%.1f", value):gsub("%.", ","))
	end
	local text = string.format(if value >= 100 then "%.0f" elseif value >= 10 then "%.1f" else "%.2f", value)
	if string.find(text, "%.") then
		text = text:gsub("0+$", ""):gsub("%.$", "")
	end
	return (text:gsub("%.", ",")) .. SUFFIXES[index]
end

local function make(className: string, properties: { [string]: any }, parent: Instance): any
	local instance = Instance.new(className)
	for key, value in properties do
		(instance :: any)[key] = value
	end
	instance.Parent = parent
	return instance
end

local function text(parent: Instance, properties: { [string]: any }): TextLabel
	local label = make("TextLabel", {
		BackgroundTransparency = 1,
		Font = FONT,
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 48,
	}, parent)
	for key, value in properties do
		label[key] = value
	end
	make("UIStroke", { Color = C.Ink, Thickness = math.max(3, label.TextSize / 16) }, label)
	return label
end

local function round(parent: Instance, radius: number)
	make("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function button(parent: Instance, label: string, color: Color3, properties: { [string]: any }): TextButton
	local instance = make("TextButton", {
		BackgroundColor3 = color,
		AutoButtonColor = true,
		Font = FONT,
		Text = label,
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 50,
		BorderSizePixel = 0,
	}, parent)
	for key, value in properties do
		instance[key] = value
	end
	round(instance, 26)
	make("UIStroke", { Color = C.Ink, Thickness = 5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, instance)
	make("UIStroke", { Color = C.Ink, Thickness = 3 }, instance)
	return instance
end

local function buildGauge(root: Instance)
	gauge = make("Frame", {
		Name = "Gauge",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0.66, 0.5),
		Size = UDim2.new(0, 110, 0.84, 0),
		BackgroundColor3 = C.StructureDark,
		Visible = false,
	}, root)
	round(gauge, 30)
	make("UIStroke", { Color = C.Brass, Thickness = 8 }, gauge)
	for index = 1, BULBS do
		local bulb = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 1 - (index - 0.5) / BULBS),
			Size = UDim2.fromOffset(34, 34),
			BorderSizePixel = 0,
		}, gauge)
		round(bulb, 17)
		bulbs[index] = bulb
	end
	needle = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(170, 20),
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 3,
	}, gauge)
	round(needle, 10)
	make("UIStroke", { Color = C.Ink, Thickness = 5 }, needle)
	strikeText = text(root, {
		Name = "StrikeText",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -40),
		Size = UDim2.fromOffset(900, 120),
		Text = "FRAPPE !",
		TextSize = 110,
		TextColor3 = C.Signature,
		Visible = false,
	})
end

local function buildLadder(root: Instance)
	ladder = make("Frame", {
		Name = "FloorLadder",
		Position = UDim2.new(0, 40, 0.03, 0),
		Size = UDim2.fromOffset(300, 440),
		BackgroundTransparency = 1,
		Visible = false,
	}, root)
	make("UIListLayout", {
		Padding = UDim.new(0, 14),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, ladder)
	for index = 1, #Config.Floors + 1 do
		local frame = make("Frame", {
			LayoutOrder = -index,
			Size = UDim2.fromOffset(300, 84),
			BorderSizePixel = 0,
		}, ladder)
		round(frame, 24)
		make("UIStroke", { Color = C.Ink, Thickness = 5 }, frame)
		local label = text(frame, { Size = UDim2.fromScale(1, 1), TextSize = 42 })
		rungs[index] = { frame = frame, label = label }
	end
end

local function buildCard(root: Instance)
	card = make("Frame", {
		Name = "Card",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -40, 0.5, 0),
		Size = UDim2.fromOffset(580, 330),
		BackgroundColor3 = C.Window,
		BackgroundTransparency = 0.1,
		Visible = false,
	}, root)
	round(card, 36)
	cardStroke = make("UIStroke", { Thickness = 9 }, card)
	local function line(name: string, y: number, height: number, size: number, color: Color3?)
		cardLines[name] = text(card, {
			Position = UDim2.fromOffset(20, y),
			Size = UDim2.new(1, -40, 0, height),
			TextSize = size,
			TextColor3 = color or Color3.new(1, 1, 1),
			TextTruncate = Enum.TextTruncate.None,
		})
	end
	line("name", 16, 84, 74)
	line("tags", 100, 54, 40)
	line("income", 160, 74, 66, C.Cash)
	line("odds", 238, 40, 34, C.White)
	line("force", 280, 40, 36, C.Force)
	cardLines.name.TextScaled = true
	make("UITextSizeConstraint", { MaxTextSize = 74 }, cardLines.name)
	cardLines.tags.TextScaled = true
	make("UITextSizeConstraint", { MaxTextSize = 40 }, cardLines.tags)
end

local function buildPanel(root: Instance)
	panel = make("Frame", {
		Name = "TestPanel",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -20, 0, 20),
		Size = UDim2.fromOffset(888, 420),
		BackgroundColor3 = C.Window,
		BackgroundTransparency = 0.1,
		Visible = false,
		ZIndex = 20,
	}, root)
	round(panel, 24)
	make("UIPadding", {
		PaddingTop = UDim.new(0, 14),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
	}, panel)
	make("UIGridLayout", {
		CellSize = UDim2.fromOffset(420, 88),
		CellPadding = UDim2.fromOffset(14, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, panel)
	local order = 0
	local function row(label: string, color: Color3, action: (TextButton) -> ())
		order += 1
		local item = button(panel, label, color, {
			TextSize = 34,
			LayoutOrder = order,
			ZIndex = 21,
		})
		item.Activated:Connect(function()
			action(item)
		end)
	end
	local names = { floor = {}, rarity = {}, size = {}, mutation = {} } :: { [string]: { string } }
	for _, entry in Config.Floors do
		table.insert(names.floor, entry.Name)
	end
	for _, entry in Config.Rarities do
		table.insert(names.rarity, entry.Name)
	end
	for _, entry in Config.Sizes do
		table.insert(names.size, entry.Name)
	end
	for _, entry in Config.Mutations do
		table.insert(names.mutation, if entry.Name == "" then "AUCUNE" else entry.Name)
	end
	local choice = { floor = 1, rarity = 1, size = 1, mutation = 1 } :: { [string]: number }
	for _, entry in { { "floor", "Étage" }, { "rarity", "Rareté" }, { "size", "Taille" }, { "mutation", "Mutation" } } do
		local key, title = entry[1], entry[2]
		row(`{title} : {names[key][1]}`, C.StructureDark, function(item)
			choice[key] = choice[key] % #names[key] + 1
			item.Text = `{title} : {names[key][choice[key]]}`
		end)
	end
	local function send(name: string, words: { any })
		if Hud.debug then
			Hud.debug(name, words)
		end
	end
	row("FRAPPER CE CHOIX", C.Red, function()
		send("strike", { choice.floor, choice.rarity, choice.size, choice.mutation })
	end)
	row("60 FRAPPES", C.WoodDark, function()
		send("auto", { 60, 1 })
	end)
	row("VERRE DEVANT : OUI/NON", C.StructureDark, function()
		send("glass", {})
	end)
	row("MESURES", C.StructureDark, function()
		send("stats", {})
	end)
end

function Hud.init()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	-- Tout l'écran, même sous l'encoche : on peut frapper n'importe où
	local touch = make("ScreenGui", {
		Name = "TapLayer",
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.None,
		DisplayOrder = 1,
	}, playerGui)
	Hud.tap = make("TextButton", {
		Name = "Tap",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Selectable = false,
		Visible = false,
	}, touch)
	for index = 1, 2 do
		bars[index] = make("Frame", {
			AnchorPoint = Vector2.new(0, index - 1),
			Position = UDim2.fromScale(0, index - 1),
			Size = UDim2.fromScale(1, 0),
			BackgroundColor3 = Color3.new(),
			BorderSizePixel = 0,
		}, touch)
	end
	flash = make("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, touch)

	local gui = make("ScreenGui", {
		Name = "Hud",
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		DisplayOrder = 2,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, playerGui)
	local root = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
	scale = make("UIScale", {}, root)
	-- Maquette en 1920 × 1080 ; jamais sous la moitié, pour garder des boutons assez gros au doigt
	local function fit()
		local size = gui.AbsoluteSize
		scale.Scale = math.clamp(math.min(size.X / 1920, size.Y / 1080), 0.5, 1.4)
		root.Size = UDim2.fromOffset(size.X / scale.Scale, size.Y / scale.Scale)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()

	force = text(root, {
		Name = "Force",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 40, 1, -40),
		Size = UDim2.fromOffset(600, 90),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 72,
		TextColor3 = C.Force,
	})
	training = make("Frame", {
		Name = "Training",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 20),
		Size = UDim2.fromOffset(700, 66),
		BackgroundColor3 = C.Ink,
		Visible = false,
	}, root)
	round(training, 24)
	make("UIStroke", { Color = C.Ink, Thickness = 6 }, training)
	trainingFill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.Force }, training)
	round(trainingFill, 24)
	trainingText = text(training, { Size = UDim2.fromScale(1, 1), TextSize = 40, ZIndex = 2 })

	buildGauge(root)
	buildLadder(root)
	announce = text(root, {
		Name = "Announce",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.2),
		Size = UDim2.fromOffset(1600, 200),
		TextSize = 150,
		TextTransparency = 1,
		Visible = false,
	})
	announceScale = make("UIScale", {}, announce)
	buildCard(root)
	Hud.back = button(root, "RETOUR", C.StructureDark, {
		Name = "Back",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 40, 1, -40),
		Size = UDim2.fromOffset(270, 100),
		Visible = false,
	})
	Hud.skip = button(root, "PASSER", C.Force, {
		Name = "Skip",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -40, 1, -40),
		Size = UDim2.fromOffset(340, 130),
		TextSize = 64,
		Visible = false,
	})
	note = text(root, {
		Name = "Note",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 100),
		Size = UDim2.fromOffset(1500, 130),
		TextSize = 34,
		TextWrapped = true,
		Visible = false,
	})
	note.FontFace = BODY
	buildPanel(root)
end

local lastForce = -1
function Hud.setForce(value: number, best: number)
	force.Text = `FORCE {Hud.number(value)}`
	local need = FloorMath.nextForce(best, Config.Floors, Config.BeyondForce)
	trainingFill.Size = UDim2.fromScale(math.clamp(value / need, 0, 1), 1)
	trainingFill.BackgroundColor3 = if value >= need then C.Signature else C.Force
	trainingText.Text = `{Hud.number(value)} / {Hud.number(need)}`
	if value > lastForce and lastForce >= 0 then
		force.TextSize = 88
		TweenService:Create(force, TweenInfo.new(0.2), { TextSize = 72 }):Play()
	end
	lastForce = value
	for index, rung in rungs do
		local floor = Config.Floors[index]
		local open = index <= best
		rung.frame.BackgroundColor3 = if open then floor.Dark elseif index == best + 1 then C.Window else C.Ink
		rung.frame.BackgroundTransparency = if index > best + 1 then 0.6 else 0.1
		rung.label.Text = if open
			then floor.Name
			elseif index == best + 1 then `{math.floor(math.min(value / need, 1) * 100)} %`
			else "?"
	end
end

function Hud.setTraining(visible: boolean)
	training.Visible = visible
end

function Hud.setPad(visible: boolean)
	gauge.Visible = visible
	strikeText.Visible = visible
	ladder.Visible = visible
	Hud.back.Visible = visible
end

function Hud.setForceVisible(visible: boolean)
	force.Visible = visible
end

function Hud.setNeedle(position: number, clock: number)
	needle.Position = UDim2.fromScale(0.5, 1 - position)
	-- Sur un petit écran la colonne est plus courte : les ampoules rétrécissent avec elle
	local base = math.min(34, gauge.AbsoluteSize.Y / scale.Scale / BULBS * 0.8)
	for index, bulb in bulbs do
		local middle = (index - 0.5) / BULBS
		local lit = middle <= position
		local color = if middle >= Config.Gauge.Perfect
			then C.Signature
			elseif middle >= Config.Gauge.Middle then Color3.fromHex("8FE3FF")
			else Color3.fromHex("A9B4C6")
		bulb.BackgroundColor3 = if lit then color else color:Lerp(C.Ink, 0.55)
		local size = if middle >= Config.Gauge.Perfect then base * (1.2 + math.sin(clock * 9) * 0.15) else base
		bulb.Size = UDim2.fromOffset(size, size)
	end
end

local shown = 0
-- Une annonce à la fois, qui claque de 1,6 à 1
function Hud.announce(content: string, color: Color3, size: number?)
	shown += 1
	announce.Text = content
	announce.TextColor3 = color
	announce.TextSize = size or 150
	announce.TextTransparency = 0
	announce.Visible = true
	announceScale.Scale = 1.6
	TweenService:Create(announceScale, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { Scale = 1 }):Play()
end

function Hud.hush()
	announce.Visible = false
end

function Hud.setBars(visible: boolean)
	for _, bar in bars do
		TweenService:Create(bar, TweenInfo.new(0.2), { Size = UDim2.fromScale(1, if visible then 0.055 else 0) }):Play()
	end
end

function Hud.flash(amount: number, time: number)
	flash.BackgroundTransparency = 1 - amount
	TweenService:Create(flash, TweenInfo.new(time), { BackgroundTransparency = 1 }):Play()
end

function Hud.showCard(result: any)
	local rarity = Config.Rarities[result.rarity]
	local size, mutation = Config.Sizes[result.size], Config.Mutations[result.mutation]
	cardLines.name.Text = Config.Floors[result.floor].Animals[result.rank]
	cardLines.name.TextColor3 = rarity.Color
	local tags = { rarity.Name }
	if result.size > 1 then
		table.insert(tags, size.Name)
	end
	if result.mutation > 1 then
		table.insert(tags, mutation.Name)
	end
	cardLines.tags.Text = table.concat(tags, "  ·  ")
	cardLines.tags.TextColor3 = if result.mutation > 1 then mutation.Color else rarity.Color
	cardLines.income.Text = `+{Hud.number(result.income)} $/s`
	cardLines.odds.Text = `1 sur {Hud.number(
		if result.oneIn < 100 then math.floor(result.oneIn * 10 + 0.5) / 10 else math.floor(result.oneIn + 0.5)
	)}`
	cardLines.force.Text = if result.force > 0 then `+{Hud.number(result.force)} Force` else ""
	cardStroke.Color = rarity.Color
	card.Visible = true
	card.Position = UDim2.new(1, 200, 0.5, 0)
	TweenService:Create(card, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Position = UDim2.new(1, -40, 0.5, 0) })
		:Play()
end

function Hud.hideCard()
	card.Visible = false
end

local noteId = 0
function Hud.note(content: string, time: number)
	noteId += 1
	local id = noteId
	note.Text = content
	note.Visible = true
	task.delay(time, function()
		if noteId == id then
			note.Visible = false
		end
	end)
end

function Hud.togglePanel()
	panel.Visible = not panel.Visible
end

function Hud.closePanel()
	panel.Visible = false
end

return Hud
