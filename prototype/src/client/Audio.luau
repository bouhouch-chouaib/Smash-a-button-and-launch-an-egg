--!strict
-- Sons provisoires, tirés de la banque déjà mesurée pour Slash (sons gratuits de Roblox).

local ContentProvider = game:GetService("ContentProvider")

local Audio = {}

-- Peak : force mesurée (dB). From : début utile du fichier (s).
local SOURCES: { [string]: { Id: number, Peak: number, From: number? } } = {
	Tick = { Id = 9043367891, Peak = -12, From = 0.055 },
	Knock = { Id = 9043367153, Peak = -6, From = 0.055 },
	Kick = { Id = 9043367283, Peak = -2, From = 0.055 },
	Clang = { Id = 9119072660, Peak = -3 },
	Edge = { Id = 9113449244, Peak = -10 },
	Bang = { Id = 9125370141, Peak = -6, From = 0.17 },
	Deep = { Id = 1843025542, Peak = -6, From = 0.01 },
	Sine = { Id = 9043341776, Peak = -4, From = 0.07 },
	Swish = { Id = 9119749145, Peak = -10, From = 0.03 },
	Airy = { Id = 9126229255, Peak = -7, From = 0.1 },
	Whip = { Id = 9126229488, Peak = -8, From = 0.115 },
	Sonic = { Id = 9120769331, Peak = -2, From = 0.27 },
	Ice = { Id = 9125611419, Peak = -5, From = 0.33 },
	IceBits = { Id = 9114863352, Peak = -15, From = 0.06 },
	RockCrack = { Id = 9125869495, Peak = -22 },
	Bell = { Id = 1835336539, Peak = -14 },
	SmallBell = { Id = 9113583531, Peak = -15, From = 0.15 },
	Poof = { Id = 9125640290, Peak = -17, From = 0.035 },
	Pop = { Id = 9113263649, Peak = -7 },
	Shimmer = { Id = 1841209502, Peak = -12, From = 0.035 },
	Spell = { Id = 9116384485, Peak = -6, From = 0.115 },
	Bloom = { Id = 9116420641, Peak = -15, From = 1.2 },
	Orchestra = { Id = 1843035156, Peak = -8, From = 0.03 },
	Win = { Id = 1846251238, Peak = -13, From = 0.265 },
	BigWin = { Id = 1846251223, Peak = -9, From = 0.435 },
	Triumph = { Id = 1842059783, Peak = -11, From = 0.035 },
	Egg = { Id = 9113959343, Peak = -19, From = 0.18 },
	Thud = { Id = 9114036511, Peak = -3, From = 0.15 },
	Rubble = { Id = 9114221862, Peak = -17, From = 0.095 },
	Wind = { Id = 15675021174, Peak = -19 },
}

type Layer = { any } -- { source, niveau, vitesse? }
local CUES: { [string]: { Layer } } = {
	gauge_stop_low = { { "Knock", 0.6, 0.8 } },
	gauge_stop_mid = { { "Knock", 0.7, 1 }, { "SmallBell", 0.4, 1 } },
	gauge_stop_perfect = { { "Knock", 0.8, 1.25 }, { "SmallBell", 0.8, 1.5 }, { "Shimmer", 0.5, 1.2 } },
	hammer_whoosh = { { "Whip", 0.7, 0.8 } },
	strike_hit = { { "Deep", 1, 1 }, { "Bang", 0.7, 0.9 }, { "Kick", 0.9, 0.8 } },
	strike_perfect = { { "Orchestra", 0.7, 1.1 }, { "Bell", 0.7, 1.5 } },
	egg_launch = { { "Sonic", 0.5, 1.2 }, { "Pop", 0.5, 0.8 } },
	glass = { { "Ice", 0.75, 1.1 }, { "IceBits", 0.6, 1 } },
	shell_swap = { { "Poof", 0.8, 1.2 } },
	apex_tap = { { "SmallBell", 0.35, 2.2 }, { "IceBits", 0.35, 1.5 } },
	rarity_1 = { { "Pop", 0.8, 1 }, { "SmallBell", 0.4, 1 } },
	rarity_2 = { { "Pop", 0.8, 1.1 }, { "SmallBell", 0.7, 1.25 }, { "Shimmer", 0.4, 1 } },
	rarity_3 = { { "Spell", 0.6, 1 }, { "Bell", 0.8, 1.25 }, { "Shimmer", 0.6, 1.1 } },
	rarity_4 = { { "Spell", 0.8, 0.9 }, { "Orchestra", 0.7, 1 }, { "Win", 0.6, 1 }, { "Sine", 0.6, 1 } },
	rarity_5 = { { "Orchestra", 1, 0.9 }, { "Triumph", 1, 1 }, { "Bloom", 0.8, 1 }, { "Deep", 0.8, 0.8 } },
	egg_drop = { { "Airy", 0.7, 0.8 } },
	egg_land = { { "Thud", 0.9, 1 }, { "Rubble", 0.5, 1 } },
	egg_land_big = { { "Deep", 1, 0.8 }, { "Bang", 0.8, 0.7 }, { "Rubble", 1, 0.8 } },
	egg_tense = { { "Egg", 0.9, 1 }, { "RockCrack", 0.8, 1.2 } },
	hatch_blast = { { "Pop", 1, 0.7 }, { "Kick", 0.9, 1 }, { "Spell", 0.5, 1.2 } },
	reveal_common = { { "Win", 0.5, 1.1 } },
	reveal_big = { { "BigWin", 0.8, 1 } },
	mutation = { { "Shimmer", 0.9, 0.9 }, { "Bell", 0.6, 1.8 } },
	card_in = { { "Swish", 0.4, 1.3 } },
	ceiling_crack = { { "RockCrack", 1, 0.9 }, { "Ice", 0.35, 1.6 } },
	ceiling_break = { { "Ice", 1, 0.8 }, { "Orchestra", 0.8, 1 }, { "Deep", 0.8, 1 }, { "IceBits", 1, 0.8 } },
	anvil = { { "Edge", 0.45, 1 }, { "Clang", 0.25, 1.2 } },
}

local VOICES = 3
local voices: { [string]: { AudioPlayer } } = {}
local cursor: { [string]: number } = {}
local wind: AudioPlayer

local function volume(source: string, level: number): number
	return math.min(level * 10 ^ ((-12 - SOURCES[source].Peak) / 20), 3)
end

function Audio.init(parent: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "Audio"
	folder.Parent = parent
	local limiter = Instance.new("AudioLimiter")
	limiter.MaxLevel = -2
	limiter.Parent = folder
	local output = Instance.new("AudioDeviceOutput")
	output.Parent = folder
	local function wire(from: Instance, to: Instance)
		local cable = Instance.new("Wire")
		cable.SourceInstance = from
		cable.TargetInstance = to
		cable.Parent = to
	end
	wire(limiter, output)
	local all = {}
	for name, source in SOURCES do
		voices[name] = {}
		cursor[name] = 0
		for index = 1, VOICES do
			local player = Instance.new("AudioPlayer")
			player.Name = name
			player.Asset = `rbxassetid://{source.Id}`
			player.Parent = folder
			wire(player, limiter)
			voices[name][index] = player
			table.insert(all, player)
		end
	end
	wind = voices.Wind[1]
	wind.Looping = true
	task.spawn(function()
		ContentProvider:PreloadAsync(all)
	end)
end

local function start(source: string, level: number, speed: number)
	cursor[source] = cursor[source] % VOICES + 1
	local player = voices[source][cursor[source]]
	player:Stop()
	player.TimePosition = SOURCES[source].From or 0
	player.PlaybackSpeed = speed
	player.Volume = volume(source, level)
	player:Play()
end

function Audio.play(cue: string, pitch: number?)
	for _, layer in CUES[cue] do
		start(layer[1], layer[2], (layer[3] or 1) * (pitch or 1))
	end
end

-- Gamme majeure : chaque plafond joue la note suivante
local SCALE = { 0, 2, 4, 5, 7, 9, 11, 12, 14, 16, 17 }
function Audio.note(index: number)
	local pitch = 2 ^ (SCALE[math.clamp(index, 1, #SCALE)] / 12)
	start("Bell", 1, pitch)
	start("SmallBell", 0.6, pitch)
end

-- Rebond : le son monte à chaque fois
function Audio.bounce(index: number)
	local pitch = 2 ^ (SCALE[math.clamp(index, 1, #SCALE)] / 12)
	start("Kick", 0.7, 0.9 + index * 0.05)
	start("SmallBell", 0.9, pitch)
end

function Audio.windTo(level: number)
	if level <= 0 then
		wind:Stop()
	else
		wind.Volume = volume("Wind", level)
		if not wind.IsPlaying then
			wind:Play()
		end
	end
end

-- Silence : tout s'arrête net
function Audio.hush()
	for _, list in voices do
		for _, player in list do
			if player.IsPlaying then
				player:Stop()
			end
		end
	end
end

return Audio
