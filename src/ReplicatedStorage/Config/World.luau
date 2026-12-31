--!strict
-- Mesures du lobby et de la machine, en studs (docs/03 §3).
-- Repère : le centre du tube est en (0, y, 0), le sol du lobby en y = 0. Le joueur regarde vers −Z.

local World = {}

World.Tags = {
	Text = "LocalizedText", -- textes du décor (attribut TextKey) → WorldTextController
	Plot = "Plot", -- bases (attributs PlotIndex, OwnerUserId, OwnerName)
	Bulb = "Bulb", -- ampoules (attribut Phase) → DecorController
	Spin = "DecorSpin", -- modèles qui tournent autour du Z de leur pivot (attribut SpinSpeed, degrés/s)
	Pennant = "Pennant", -- fanions qui flottent (attribut Phase)
}

World.WalkSpeed = 24 -- Roblox : 16

World.Lobby = {
	HalfWidth = 132,
	FrontZ = 14, -- mur avant, de part et d'autre de la machine
	BackZ = 180,
	CliffHeight = 32,
	Plateau = 50, -- largeur du plateau derrière les falaises
	GroundThickness = 4,
	LawnTile = 12,
	Tone = 0.06, -- écart entre les deux tons d'une même couleur
	GuardHeight = 300, -- murs invisibles : personne ne sort de la cuvette
	Seed = 20261231,
}

-- Renfoncement où se dresse la machine ; le mur avant y descend par marches
World.Alcove = {
	HalfWidth = 36,
	BackZ = -34,
	Steps = { { Width = 8, Height = 16 }, { Width = 8, Height = 24 } },
}

World.Cliffs = {
	Column = 6.6, -- largeur d'un bloc de terre
	Rows = 5,
	Flat = 0.15,
	Relief = 0.5,
	GrassCap = 2,
	Drips = { 2, 5, 3, 7, 4 }, -- longueur des dents d'herbe
	DripDepth = 1.4,
	TipChance = 0.55,
	VineChance = 0.2,
	Horizon = 1000, -- la prairie autour, vue du haut du tube
}

-- Parvis en damier, au pied de la machine
World.Plaza = { HalfWidth = 48, FromZ = 24, ToZ = 96, Tile = 8, Corner = 2, Height = 0.2 }
-- Chemin devant les bases, relié au parvis
World.Path = { FromZ = 110, ToZ = 120, HalfWidth = 118, Link = 16, Tile = 8, Height = 0.12 }

World.Machine = {
	Half = 22, -- demi-largeur du tube
	Hole = 17, -- demi-largeur de l'ouverture entre deux étages
	Foot = 20, -- hauteur du pied
	FloorHeight = 60,
	OpeningHeight = 12, -- le pied est ouvert devant : l'œuf passe par là
	GlassTransparency = 0.82,
	BulbsPerFloor = 10, -- de chaque côté du tube
	NextHeight = 26, -- partie visible de l'étage suivant
}

-- Socle partagé (décision du 31/12/2026) : un seul bouton, six marques au sol, chacun voit son œuf
World.Pad = {
	Z = 50, -- centre du bouton
	Radius = 17,
	Height = 0.8,
	ButtonRadius = 4.6,
	CupZ = 36.5,
	CupHeight = 3.2,
	SpotRadius = 10.5,
	SpotStep = 25, -- degrés entre deux marques
}

World.Plots = {
	Count = 6, -- autant que de joueurs par serveur
	Spacing = 40,
	Size = 38,
	FrontZ = 125,
	GateWidth = 10,
	FenceHeight = 3.5,
	SpawnFront = 13, -- le joueur apparaît devant son portillon, face à la machine
	AnvilSpot = { X = 12, Front = 9 }, -- depuis le milieu du portillon, vers l'intérieur
	MaxWalkSeconds = 6, -- de la base au socle
}

World.Stands = {
	Forge = { X = 68, Z = 20 },
	Sell = { X = -68, Z = 20 },
	Width = 18,
	ZoneDepth = 8,
	ZoneHeight = 8,
}

World.Boards = { Z = { 44, 64, 84 }, Width = 14, Height = 17 }

World.Garland = {
	MastX = 54,
	MastZ = { 30, 63, 96 },
	MastHeight = 17,
	Sag = 4,
	Pieces = 10, -- par portée
}

World.Heights = {
	Trees = 74,
	TreeGap = 7,
	Tents = { -- sur les plateaux ; Yaw en degrés
		{ X = -96, Z = -14, Scale = 1.5, Yaw = 8 },
		{ X = 84, Z = -22, Scale = 1.8, Yaw = -14 },
		{ X = 155, Z = 70, Scale = 1.4, Yaw = 20 },
		{ X = -156, Z = 104, Scale = 1.6, Yaw = -6 },
	},
	-- Sur l'herbe, à gauche : une petite tente posée de travers
	LawnTent = { X = -108, Z = 66, Scale = 1, Yaw = 24 },
}

World.Decor = {
	BulbSeconds = 0.16, -- un pas de la course des ampoules
	BulbCycle = 4, -- une ampoule sur quatre est éteinte
	PennantRange = 170,
	PennantDegrees = 14,
	SpinRange = 420,
}

-- Soleil haut, face aux stands et à la machine
World.Lighting = {
	ClockTime = 12.7,
	GeographicLatitude = 52,
	Brightness = 2.5,
	Ambient = "#8E8A86",
	OutdoorAmbient = "#969492",
	Atmosphere = { Density = 0.2, Haze = 0.4, Color = "#BFDFFF", Offset = 0.25 },
	Bloom = { Intensity = 0.3, Size = 24, Threshold = 1.6 },
	ColorCorrection = { Saturation = 0.1, Contrast = 0.08, TintColor = "#FFFDF8" },
}

return World
