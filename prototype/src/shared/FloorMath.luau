--!strict
-- Étage atteint et fissures du plafond, d'après la Force. Module pur.

export type Floor = { Force: number, [string]: any }

local FloorMath = {}

-- Étage le plus haut dont la Force demandée est atteinte
function FloorMath.floorFor(force: number, floors: { Floor }): number
	local reached = 1
	for index, floor in floors do
		if force >= floor.Force then
			reached = index
		end
	end
	return reached
end

-- Force demandée pour quitter cet étage (le dernier vise l'étage pas encore construit)
function FloorMath.nextForce(floor: number, floors: { Floor }, beyond: number): number
	local nextFloor = floors[floor + 1]
	return if nextFloor then nextFloor.Force else beyond
end

-- Part de la Force demandée, de 0 à 1
function FloorMath.progress(force: number, floors: { Floor }, beyond: number): number
	return math.clamp(force / FloorMath.nextForce(FloorMath.floorFor(force, floors), floors, beyond), 0, 1)
end

-- État des fissures : 0 (intact), puis 1 à 4 à 20, 40, 60 et 80 %
function FloorMath.crackLevel(progress: number): number
	return math.clamp(math.floor(progress / 0.2 + 1e-6), 0, 4)
end

return FloorMath
