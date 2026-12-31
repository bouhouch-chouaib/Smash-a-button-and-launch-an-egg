--!strict
-- Éclats et poussières : des blocs réutilisés, déplacés par calcul, sans physique ni particules.

local Fx = {}

type Bit = {
	part: BasePart,
	active: boolean,
	born: number,
	life: number,
	from: Vector3,
	velocity: Vector3,
	gravity: number,
	size: Vector3,
	turn: Vector3,
}
export type Burst = {
	kind: string?, -- "Block" (défaut) ou "Shard"
	count: number,
	at: Vector3,
	area: Vector3?, -- demi-tailles de la zone de départ
	color: Color3,
	speed: number,
	lift: number?, -- vitesse vers le haut
	flat: boolean?, -- part en anneau, au ras du sol
	size: number,
	life: number,
	gravity: number?,
	neon: boolean?,
}

local PARKED = CFrame.new(0, -160, 0)
local POOLS = { Block = 72, Shard = 24 }
local pools: { [string]: { Bit } } = {}
local cursor: { [string]: number } = {}
local clock = 0
local random = Random.new()

function Fx.init(parent: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "Fx"
	folder.Parent = parent
	for kind, count in POOLS do
		local pool = {}
		for index = 1, count do
			local part: BasePart = if kind == "Shard" then Instance.new("WedgePart") else Instance.new("Part")
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.CFrame = PARKED
			part.Parent = folder
			pool[index] = {
				part = part,
				active = false,
				born = 0,
				life = 0,
				from = Vector3.zero,
				velocity = Vector3.zero,
				gravity = 0,
				size = Vector3.one,
				turn = Vector3.zero,
			}
		end
		pools[kind] = pool
		cursor[kind] = 0
	end
end

function Fx.burst(burst: Burst)
	local kind = burst.kind or "Block"
	local pool = pools[kind]
	local area = burst.area or Vector3.zero
	for index = 1, burst.count do
		cursor[kind] = cursor[kind] % #pool + 1
		local bit = pool[cursor[kind]]
		local angle = index / burst.count * math.pi * 2 + random:NextNumber(-0.2, 0.2)
		local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local force = burst.speed * random:NextNumber(0.6, 1.1)
		bit.velocity = if burst.flat
			then out * force + Vector3.new(0, (burst.lift or 0) * random:NextNumber(0.5, 1), 0)
			else (out + Vector3.new(0, random:NextNumber(-0.7, 1), 0)).Unit * force + Vector3.new(
				0,
				burst.lift or 0,
				0
			)
		bit.from = burst.at
			+ Vector3.new(
				area.X * random:NextNumber(-1, 1),
				area.Y * random:NextNumber(-1, 1),
				area.Z * random:NextNumber(-1, 1)
			)
		local size = burst.size * random:NextNumber(0.6, 1.2)
		bit.size = if kind == "Shard"
			then Vector3.new(size * 0.25, size, size * random:NextNumber(0.7, 1.4))
			else Vector3.one * size
		bit.gravity = burst.gravity or 90
		bit.turn = Vector3.new(random:NextNumber(-9, 9), random:NextNumber(-9, 9), random:NextNumber(-9, 9))
		bit.born = clock
		bit.life = burst.life * random:NextNumber(0.75, 1)
		bit.active = true
		bit.part.Color = burst.color
		bit.part.Material = if burst.neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
		bit.part.Transparency = if kind == "Shard" then 0.25 else 0
	end
end

function Fx.update(dt: number)
	clock += dt
	for _, pool in pools do
		for _, bit in pool do
			if bit.active then
				local age = clock - bit.born
				if age >= bit.life then
					bit.active = false
					bit.part.CFrame = PARKED
				else
					local place = bit.from + bit.velocity * age - Vector3.new(0, bit.gravity * age * age / 2, 0)
					-- Les blocs rétrécissent à la fin au lieu de devenir transparents
					local shrink = math.min(1, (bit.life - age) / (bit.life * 0.4))
					bit.part.Size = bit.size * math.max(shrink, 0.05)
					bit.part.CFrame = CFrame.new(place)
						* CFrame.Angles(bit.turn.X * age, bit.turn.Y * age, bit.turn.Z * age)
				end
			end
		end
	end
end

function Fx.clear()
	for _, pool in pools do
		for _, bit in pool do
			bit.active = false
			bit.part.CFrame = PARKED
		end
	end
end

return Fx
