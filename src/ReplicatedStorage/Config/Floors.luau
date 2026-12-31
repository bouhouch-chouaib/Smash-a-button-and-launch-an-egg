--!strict
-- Étages construits dans le tube, de bas en haut (docs/02 §4, docs/03 §4).

local Floors = {}

Floors.List = {
	{ Id = "Meadow", Light = "#6BEA4F", Dark = "#5DD944" },
	{ Id = "Savanna", Light = "#F2C14E", Dark = "#E6B03E" },
	{ Id = "Jungle", Light = "#3FBF4A", Dark = "#33AA3E" },
}

-- Étage suivant : on n'en voit que le bas, le reste se perd dans les nuages
Floors.Next = { Id = "Desert", Light = "#F7D98B", Dark = "#EBC976" }

return Floors
