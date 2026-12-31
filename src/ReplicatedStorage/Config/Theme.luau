--!strict
-- Palette du jeu (docs/03 §2). Une couleur absente s'ajoute d'abord dans le document.

local Theme = {}

Theme.Font = Enum.Font.FredokaOne

Theme.Colors = {
	Signature = "#FFC93C", -- ampoules allumées
	Bulb = "#D98E1F", -- ampoule allumée : le Neon éclaircit beaucoup, on part plus foncé
	BulbOff = "#F0D9A8",
	Teal = "#1FA7B8",
	TealDark = "#14737F",
	Cream = "#FFF3DC",
	Red = "#E8455A", -- toile et bouton, jamais un effet de choc
	Brass = "#E0A83A",
	BrassDark = "#A87420",
	Wood = "#B9793F",
	WoodDark = "#7E4C24",
	Glass = "#CFF3FF",
	Ink = "#0B0E1A",
	White = "#FFF8EC",
	Window = "#22304A",
	Cash = "#3BE36B",
	Force = "#FF9A2E",
	-- Clairière
	Lawn = "#37962B",
	Grass = "#3E9F2F",
	Earth = "#8A5A3C",
	Leaf = "#2F9A35",
	Path = "#D8BC84",
	PlazaLight = "#E9D9B8", -- crème et bleu canard, assombris : le soleil tape à plat sur le sol
	PlazaDark = "#17808E",
	Iron = "#5C6472",
	Stone = "#9AA0AC",
	Cloud = "#FFFFFF",
}

return Theme
