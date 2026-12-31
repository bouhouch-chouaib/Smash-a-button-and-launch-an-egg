--!strict
-- Tirages (docs/05 §3) : rareté, animal, taille, mutation, cote. Module pur.

export type Weighted = { Weight: number, [string]: any }

local RollMath = {}

function RollMath.pick(weights: { number }, random: () -> number): number
	local total = 0
	for _, weight in weights do
		total += weight
	end
	local target = random() * total
	for index, weight in weights do
		target -= weight
		if target < 0 then
			return index
		end
	end
	-- Arrondi : dernier choix possible
	for index = #weights, 1, -1 do
		if weights[index] > 0 then
			return index
		end
	end
	return 1
end

-- Poids des cinq raretés pour une zone (1 basse, 2 milieu, 3 parfait) et une Chance
function RollMath.rarityWeights(rarities: { any }, zone: number, luck: number): { number }
	local weights = {}
	for index, rarity in rarities do
		weights[index] = rarity.Weights[zone] * luck ^ rarity.Exponent
	end
	return weights
end

-- Tailles et mutations : la première ligne (Normal, Aucune) ne profite pas de la Chance
function RollMath.bonusWeights(list: { any }, luck: number, exponent: number): { number }
	local weights = {}
	for index, entry in list do
		weights[index] = if index == 1 then entry.Weight else entry.Weight * luck ^ exponent
	end
	return weights
end

-- Rang de l'animal (1 à 8) dans la rareté tirée
function RollMath.pickRank(ranks: { any }, rarity: number, random: () -> number): number
	local weights = {}
	for index, rank in ranks do
		weights[index] = if rank.Rarity == rarity then rank.Share else 0
	end
	return RollMath.pick(weights, random)
end

local function share(list: { any }, index: number): number
	local total = 0
	for _, entry in list do
		total += entry.Weight
	end
	return list[index].Weight / total
end

-- Cote affichée : toujours à l'altitude du milieu et Chance 1, pour comparer entre joueurs
function RollMath.oneIn(cfg: any, rank: number, size: number, mutation: number): number
	local animal = cfg.Ranks[rank]
	local weights = RollMath.rarityWeights(cfg.Rarities, 2, 1)
	local total = 0
	for _, weight in weights do
		total += weight
	end
	local chance = weights[animal.Rarity] / total * animal.Share
	return 1 / (chance * share(cfg.Sizes, size) * share(cfg.Mutations, mutation))
end

return RollMath
