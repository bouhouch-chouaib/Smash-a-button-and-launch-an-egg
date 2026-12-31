--!strict
-- Positions calculées depuis Config/World. Module pur (nombres seulement), testé avec lune.

local WorldLayout = {}

function WorldLayout.plotX(index: number, plots: any): number
	return (index - (plots.Count + 1) / 2) * plots.Spacing
end

-- Marque où se tient le joueur `index` autour du bouton : x, z, angle en degrés (0 : dans l'axe)
function WorldLayout.spot(index: number, count: number, pad: any): (number, number, number)
	local angle = (index - (count + 1) / 2) * pad.SpotStep
	local radians = math.rad(angle)
	return math.sin(radians) * pad.SpotRadius, pad.Z + math.cos(radians) * pad.SpotRadius, angle
end

-- Bas de l'étage `floor` (1 : le premier)
function WorldLayout.floorBase(floor: number, machine: any): number
	return machine.Foot + (floor - 1) * machine.FloorHeight
end

-- Secondes de marche entre l'apparition devant la base et la marque du joueur
function WorldLayout.walkSeconds(index: number, world: any): number
	local plots = world.Plots
	local x, z = WorldLayout.spot(index, plots.Count, world.Pad)
	local dx = WorldLayout.plotX(index, plots) - x
	local dz = plots.FrontZ - plots.SpawnFront - z
	return math.sqrt(dx * dx + dz * dz) / world.WalkSpeed
end

return WorldLayout
