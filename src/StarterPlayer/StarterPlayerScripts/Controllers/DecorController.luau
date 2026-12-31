--!strict
-- Ce qui bouge dans le décor : ampoules qui courent, engrenages et moulin qui tournent, fanions au vent.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Theme = require(ReplicatedStorage.Config.Theme)
local World = require(ReplicatedStorage.Config.World)

local DecorController = {}

local cfg = World.Decor
local ON = Color3.fromHex(Theme.Colors.Bulb)
local OFF = Color3.fromHex(Theme.Colors.BulbOff)

type Entry = { rest: CFrame, phase: number, speed: number }

-- Suit les instances d'un tag, y compris celles que le streaming ajoute ou retire
local function follow(tag: string, make: (any) -> any): { [any]: any }
	local items = {}
	local function add(item: any)
		if item:IsDescendantOf(workspace) then
			items[item] = make(item)
		end
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(add)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(function(item)
		items[item] = nil
	end)
	for _, item in CollectionService:GetTagged(tag) do
		add(item)
	end
	return items
end

function DecorController:Start()
	local bulbs = follow(World.Tags.Bulb, function(bulb: BasePart)
		return { phase = bulb:GetAttribute("Phase") or 0, lit = true }
	end)
	local spinners = follow(World.Tags.Spin, function(model: Model): Entry
		return { rest = model:GetPivot(), phase = 0, speed = math.rad(model:GetAttribute("SpinSpeed") :: number) }
	end)
	local pennants = follow(World.Tags.Pennant, function(part: BasePart): Entry
		return { rest = part.CFrame, phase = part:GetAttribute("Phase") :: number, speed = 0 }
	end)

	task.spawn(function()
		local step = 0
		while true do
			step += 1
			for bulb, state in bulbs do
				local lit = (state.phase - step) % cfg.BulbCycle >= 1
				if lit ~= state.lit then
					state.lit = lit
					bulb.Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
					bulb.Color = if lit then ON else OFF
				end
			end
			task.wait(cfg.BulbSeconds)
		end
	end)

	RunService.PreRender:Connect(function()
		local now = os.clock()
		local eye = workspace.CurrentCamera.CFrame.Position
		for model, entry in spinners do
			if (entry.rest.Position - eye).Magnitude < cfg.SpinRange then
				model:PivotTo(entry.rest * CFrame.Angles(0, 0, now * entry.speed))
			end
		end
		local parts, places = {}, {}
		for part, entry in pennants do
			if (entry.rest.Position - eye).Magnitude < cfg.PennantRange then
				local swing = math.sin(now * 2.2 + entry.phase * 0.7) * math.rad(cfg.PennantDegrees)
				local top = CFrame.new(0, part.Size.Y / 2, 0)
				table.insert(parts, part)
				table.insert(places, entry.rest * top * CFrame.Angles(0, 0, swing) * top:Inverse())
			end
		end
		workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

return DecorController
