--!strict
-- La frappe, seconde par seconde (docs/07 §1) : durées et trajectoire de l'œuf. Module pur.
-- Les hauteurs partent du bas du tube.

export type Timeline = {
	Launch: number, -- l'œuf quitte la coupelle
	Climb: number, -- débuts de chaque moment
	Apex: number,
	Reveal: number,
	Fall: number,
	Hatch: number,
	Finish: number,
	BreachAt: number?, -- l'œuf bute contre le plafond qu'il va percer pour la première fois
	Height: number, -- altitude au sommet
	Speed: number, -- vitesse de montée
	ClimbTime: number, -- montée sans la percée
	Bounces: number,
}

local StrikeMath = {}

function StrikeMath.apexHeight(cfg: any, floorHeight: number, floor: number, zone: number, radius: number): number
	local base = (floor - 1) * floorHeight
	if zone == 3 then
		return base + floorHeight - radius - cfg.CeilingGap -- l'œuf vient toucher le plafond
	end
	return base + floorHeight * cfg.Altitude[zone]
end

-- Temps de montée jusqu'à une hauteur, freinage compris
local function elapsedAt(cfg: any, speed: number, climbTime: number, height: number): number
	local cruise = speed * climbTime
	if height <= cruise then
		return height / speed
	end
	-- Pendant le freinage : v·(b − b²/2B) = reste
	local rest = (height - cruise) / speed
	return climbTime + cfg.Brake * (1 - math.sqrt(math.max(1 - 2 * rest / cfg.Brake, 0)))
end

function StrikeMath.timeline(
	cfg: any,
	floorHeight: number,
	floor: number,
	zone: number,
	size: number,
	mutated: boolean,
	breaks: boolean
): Timeline
	local radius = cfg.EggSize / 2
	local height = StrikeMath.apexHeight(cfg, floorHeight, floor, zone, radius)
	local climbTime = cfg.Climb + cfg.ClimbPerFloor * (floor - 1)
	-- Vitesse constante pendant la montée, puis freinage régulier au sommet : elle ne saute jamais
	local speed = height / (climbTime + cfg.Brake / 2)
	local climb = cfg.Strike
	local breachAt: number? = nil
	local apex = climb + climbTime
	if breaks and floor > 1 then
		breachAt = climb + elapsedAt(cfg, speed, climbTime, (floor - 1) * floorHeight - radius)
		apex += cfg.Breach
	end
	local reveal = apex + cfg.Apex
	local fall = reveal + cfg.Reveal
	local hatch = fall + cfg.Fall + cfg.FallPerSize * (size - 1)
	return {
		Launch = cfg.Impact + (if zone == 3 then cfg.FreezePerfect else cfg.Freeze),
		Climb = climb,
		Apex = apex,
		Reveal = reveal,
		Fall = fall,
		Hatch = hatch,
		Finish = hatch + cfg.Hatch + (if mutated then cfg.HatchMutation else 0),
		BreachAt = breachAt,
		Height = height,
		Speed = speed,
		ClimbTime = climbTime,
		Bounces = size,
	}
end

-- Hauteur de l'œuf à l'instant t, du début de la montée à la révélation
function StrikeMath.heightAt(cfg: any, line: Timeline, t: number): number
	local breach = line.BreachAt
	if breach and t > breach then
		t = math.max(breach, t - cfg.Breach)
	end
	local elapsed = math.max(t - line.Climb, 0)
	if elapsed <= line.ClimbTime then
		return line.Speed * elapsed
	end
	local brake = math.min(elapsed - line.ClimbTime, cfg.Brake)
	return line.Speed * line.ClimbTime + line.Speed * (brake - brake * brake / (2 * cfg.Brake))
end

-- Instant où l'œuf brise le plafond `ceiling` (le 1er sépare les étages 1 et 2)
function StrikeMath.ceilingTime(cfg: any, floorHeight: number, line: Timeline, ceiling: number): number
	local contact = ceiling * floorHeight - cfg.EggSize / 2
	local t = line.Climb + elapsedAt(cfg, line.Speed, line.ClimbTime, contact)
	local breach = line.BreachAt
	if breach and t >= breach - 1e-6 then
		t += cfg.Breach
	end
	return t
end

-- Instants des rebonds. Le premier ne change pas la taille, chaque suivant en ajoute une.
function StrikeMath.bounceTime(cfg: any, line: Timeline, bounce: number): number
	local rolling = line.Hatch - line.Fall - cfg.LastLeg
	return line.Fall + rolling * (bounce / line.Bounces) ^ cfg.BounceRush
end

-- Taille montrée (1 à 7) à l'instant t : jamais plus que la taille tirée
function StrikeMath.sizeAt(cfg: any, line: Timeline, t: number): number
	local size = 1
	for bounce = 2, line.Bounces do
		if t >= StrikeMath.bounceTime(cfg, line, bounce) then
			size = bounce
		end
	end
	return size
end

-- Chute : écart sur le côté (−1 à 1, touche la paroi à ±1), hauteur, et avancée vers le joueur (0 à 1)
function StrikeMath.fallAt(cfg: any, line: Timeline, t: number): (number, number, number)
	local count = line.Bounces
	local fromTime = line.Fall
	local fromSide, fromHeight = 0, line.Height
	for bounce = 1, count do
		local time = StrikeMath.bounceTime(cfg, line, bounce)
		local side = if bounce % 2 == 1 then 1 else -1
		local height = line.Height * (1 - bounce / count)
		if t < time then
			local s = math.clamp((t - fromTime) / (time - fromTime), 0, 1)
			if bounce == 1 then
				return fromSide + (side - fromSide) * s, fromHeight + (height - fromHeight) * s * s, 0
			end
			local hop = cfg.BounceHop * 4 * s * (1 - s)
			return fromSide + (side - fromSide) * s, fromHeight + (height - fromHeight) * s + hop, 0
		end
		fromTime, fromSide, fromHeight = time, side, height
	end
	local s = math.clamp((t - fromTime) / (line.Hatch - fromTime), 0, 1)
	return fromSide * (1 - s), 0, s
end

return StrikeMath
