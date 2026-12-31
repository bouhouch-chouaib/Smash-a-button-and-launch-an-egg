--!strict
-- Textes du décor dans la langue du joueur, et nom du propriétaire sur le panneau de chaque base.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Strings = require(ReplicatedStorage.Shared.Strings)
local World = require(ReplicatedStorage.Config.World)

local WorldTextController = {}

local function each(tag: string, callback: (any) -> ())
	CollectionService:GetInstanceAddedSignal(tag):Connect(callback)
	for _, item in CollectionService:GetTagged(tag) do
		task.spawn(callback, item)
	end
end

function WorldTextController:Start()
	local language = Strings.languageOf(Players.LocalPlayer.LocaleId)
	each(World.Tags.Text, function(label: TextLabel)
		if not label:IsDescendantOf(workspace) then
			return
		end
		local function show()
			local plot = label:FindFirstAncestorWhichIsA("Model")
			local owner = if label.Name == "OwnerText" and plot then plot:GetAttribute("OwnerName") else nil
			label.Text = owner or Strings.getIn(language, label:GetAttribute("TextKey") :: string)
		end
		show()
		local plot = label:FindFirstAncestorWhichIsA("Model")
		if label.Name == "OwnerText" and plot then
			plot:GetAttributeChangedSignal("OwnerName"):Connect(show)
		end
	end)
end

return WorldTextController
