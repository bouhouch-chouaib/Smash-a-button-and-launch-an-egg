--!strict
-- Tous les chiffres du prototype. Sources : docs/05 (tirages, étages), docs/07 §1 (durées), docs/03 (échelle, couleurs).

local Config = {}

Config.FloorHeight = 60
Config.BeyondForce = 8000 -- Force du 4e étage : pas construit, son plafond se fissure mais tient

Config.Floors = {
	{
		Name = "PRAIRIE",
		Force = 0,
		Income = 1,
		Light = Color3.fromHex("6BEA4F"),
		Dark = Color3.fromHex("5DD944"),
		Tint = Color3.fromRGB(255, 255, 246),
		Animals = {
			"Poussin",
			"Lapin",
			"Mouton",
			"Cochon",
			"Renard",
			"Poney",
			"Blaireau à lanterne",
			"Taureau de foire",
		},
	},
	{
		Name = "SAVANE",
		Force = 10,
		Income = 25,
		Light = Color3.fromHex("F2C14E"),
		Dark = Color3.fromHex("E6B03E"),
		Tint = Color3.fromRGB(255, 236, 205),
		Animals = {
			"Phacochère",
			"Zèbre",
			"Autruche",
			"Girafe",
			"Rhinocéros",
			"Éléphant",
			"Hyène rieuse",
			"Lion de cuivre",
		},
	},
	{
		Name = "JUNGLE",
		Force = 1000,
		Income = 625,
		Light = Color3.fromHex("3FBF4A"),
		Dark = Color3.fromHex("2A8A38"),
		Tint = Color3.fromRGB(214, 255, 220),
		Animals = {
			"Toucan",
			"Paresseux",
			"Singe",
			"Tapir",
			"Panthère noire",
			"Tigre",
			"Caïman totem",
			"Gorille cogneur",
		},
	},
}

Config.Gauge = { Period = 1.2, Middle = 0.5, Perfect = 0.88 }

-- Enclume du prototype : sans argent, elle se renforce toute seule à chaque étage ouvert
Config.Anvil = {
	Interval = 0.5,
	Gain = { 1, 5, 25 }, -- Force par coup, selon l'étage atteint
	Radius = 9,
	StrikeSeconds = { 6, 11, 18 }, -- une frappe vaut ce temps d'entraînement, selon la zone
}

Config.Luck = { Hammer = 1, Perfect = 2, BonusExponent = 0.25 }

Config.Rarities = {
	{ Name = "COMMUN", Color = Color3.fromHex("C9CED6"), Scale = 1, Weights = { 62, 55, 40 }, Exponent = 0 },
	{ Name = "PEU COMMUN", Color = Color3.fromHex("4CE05A"), Scale = 1.1, Weights = { 27, 27, 32 }, Exponent = 0.15 },
	{ Name = "RARE", Color = Color3.fromHex("2E9BFF"), Scale = 1.25, Weights = { 9, 12.5, 19 }, Exponent = 0.3 },
	{ Name = "ÉPIQUE", Color = Color3.fromHex("A24BFF"), Scale = 1.45, Weights = { 2, 4.5, 7 }, Exponent = 0.45 },
	{ Name = "LÉGENDAIRE", Color = Color3.fromHex("FFC21A"), Scale = 1.7, Weights = { 0, 1, 2 }, Exponent = 0.6 },
}

Config.Ranks = {
	{ Rarity = 1, Share = 0.6, Income = 1, Color = Color3.fromHex("FFD84A") },
	{ Rarity = 1, Share = 0.4, Income = 1.5, Color = Color3.fromHex("F3E3CF") },
	{ Rarity = 2, Share = 0.6, Income = 2.2, Color = Color3.fromHex("8FD3FF") },
	{ Rarity = 2, Share = 0.4, Income = 3, Color = Color3.fromHex("FF9EC4") },
	{ Rarity = 3, Share = 0.55, Income = 5, Color = Color3.fromHex("FF8A3C") },
	{ Rarity = 3, Share = 0.45, Income = 7, Color = Color3.fromHex("2FC2B0") },
	{ Rarity = 4, Share = 1, Income = 12, Color = Color3.fromHex("7A4BD8") },
	{ Rarity = 5, Share = 1, Income = 40, Color = Color3.fromHex("3A3F55") },
}

-- Egg : grosseur de l'œuf en tombant. Scale : échelle de l'animal.
Config.Sizes = {
	{ Name = "NORMAL", Weight = 44.65, Income = 1, Scale = 1, Egg = 1 },
	{ Name = "BIG", Weight = 27, Income = 1.5, Scale = 1.25, Egg = 1.2 },
	{ Name = "LARGE", Weight = 16, Income = 2, Scale = 1.5, Egg = 1.4 },
	{ Name = "HUGE", Weight = 8, Income = 3, Scale = 1.8, Egg = 1.7 },
	{ Name = "MASSIVE", Weight = 3, Income = 6, Scale = 3, Egg = 2.1 },
	{ Name = "GIGANTIC", Weight = 1.1, Income = 12, Scale = 5, Egg = 2.6 },
	{ Name = "COLOSSAL", Weight = 0.25, Income = 25, Scale = 8, Egg = 3.2 },
}

Config.Mutations = {
	{ Name = "", Weight = 71.5, Income = 1, Color = Color3.fromHex("FFF8EC") },
	{ Name = "ARGENT", Weight = 17, Income = 1.5, Color = Color3.fromHex("D8DEE9") },
	{ Name = "OR", Weight = 8, Income = 3, Color = Color3.fromHex("FFD23F") },
	{ Name = "RUBIS", Weight = 2.4, Income = 6, Color = Color3.fromHex("FF2E63") },
	{ Name = "ARC-EN-CIEL", Weight = 0.9, Income = 12, Color = Color3.fromHex("FF7BE5") },
	{ Name = "DIAMANT", Weight = 0.2, Income = 30, Color = Color3.fromHex("CDEFFF") },
}

Config.Strike = {
	Strike = 1, -- durées des moments (docs/07 §1)
	Climb = 1.2,
	ClimbPerFloor = 0.15,
	Apex = 0.9,
	Reveal = 0.5,
	Fall = 1,
	FallPerSize = 0.3,
	Hatch = 1.5,
	HatchMutation = 0.4,
	Breach = 2, -- première percée d'un étage, en plus

	Hush = 0.25, -- le marteau s'arrête en haut
	Drop = 0.37, -- il tombe
	Impact = 0.5,
	Freeze = 0.07,
	FreezePerfect = 0.12,
	Brake = 0.45, -- freinage au sommet
	RevealBurst = 0.1, -- la rareté éclate, dans la révélation
	SkipFrom = 0.35, -- PASSER apparaît, dans la révélation
	LastLeg = 0.3, -- du dernier rebond au sol
	BounceRush = 0.9, -- sous 1, les rebonds s'accélèrent
	BounceHop = 4,
	Burst = 0.65, -- l'animal jaillit, dans l'éclosion
	Crack = 0.5,
	Card = 1.1,

	EggSize = 5,
	Altitude = { 0.3, 0.58 }, -- part de l'étage ; un PARFAIT touche le plafond
	CeilingGap = 0.4,
	MinDelay = 3, -- entre deux frappes, côté serveur
	MaxLag = 0.5,
	CardStay = 2,
}

-- Repère : le centre du tube est en (0, y, 0), le joueur regarde vers −Z
Config.World = {
	Foot = 14, -- hauteur du pied, sous le tube
	Half = 22, -- demi-largeur du tube
	Hole = 17, -- demi-largeur de l'ouverture entre deux étages
	Pad = Vector3.new(0, 0, 57),
	PadRadius = 6,
	Button = Vector3.new(0, 0, 52),
	Cup = Vector3.new(6.5, 3.2, 52),
	LandEdge = 47, -- le bord de l'œuf et de l'animal ne dépasse jamais cette ligne
	Exit = Vector3.new(0, 3.5, 70),
	Anvil = Vector3.new(-36, 0, 74),
	Spawn = Vector3.new(0, 0.5, 92),
}

Config.Colors = {
	Signature = Color3.fromHex("FFC93C"),
	Structure = Color3.fromHex("1FA7B8"),
	StructureDark = Color3.fromHex("14737F"),
	Brass = Color3.fromHex("E0A83A"),
	BrassDark = Color3.fromHex("A87420"),
	Wood = Color3.fromHex("B9793F"),
	WoodDark = Color3.fromHex("7E4C24"),
	Glass = Color3.fromHex("CFF3FF"),
	Cream = Color3.fromHex("FFF3DC"),
	Red = Color3.fromHex("E8455A"),
	White = Color3.fromHex("FFF8EC"),
	Ink = Color3.fromHex("0B0E1A"),
	Force = Color3.fromHex("FF9A2E"),
	Cash = Color3.fromHex("3BE36B"),
	Window = Color3.fromHex("22304A"),
	Grey = Color3.fromHex("9AA0AC"),
	GreyDark = Color3.fromHex("6F7683"),
	BulbOff = Color3.fromHex("8A6A2A"),
}

return Config
