--!strict
-- Briques du décor : blocs à tenons ancrés, disques, textes traduits, nuances. D'après Geometry et Kit de Slash.

local CollectionService = game:GetService("CollectionService")

local Kit = {}

export type Tone = string | Color3
type Props = { [string]: any }

-- Détail sans collision ni ombre, le plus léger
Kit.DECOR = { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
-- Sans collision, mais avec une ombre
Kit.SOFT = { CanCollide = false, CanQuery = false, CanTouch = false }

-- Posés par init avant la construction
Kit.Tags = {} :: any
Kit.Colors = {} :: any
Kit.Font = Enum.Font.FredokaOne
Kit.text = function(key: string): string
	return key
end

local YIELD_EVERY = 250 -- Studio reste réactif pendant une construction
local built = 0

function Kit.color(tone: Tone): Color3
	return if typeof(tone) == "string" then Color3.fromHex(tone) else tone
end

-- amount > 0 éclaircit, amount < 0 assombrit
function Kit.shade(tone: Tone, amount: number): Color3
	local target = if amount >= 0 then Color3.new(1, 1, 1) else Color3.new(0, 0, 0)
	return Kit.color(tone):Lerp(target, math.abs(amount))
end

function Kit.folder(parent: Instance, name: string): Folder
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

function Kit.model(parent: Instance, name: string): Model
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	return model
end

function Kit.box(parent: Instance, name: string, size: Vector3, cframe: CFrame, tone: Tone, props: Props?): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.CFrame = cframe
	part.Color = Kit.color(tone)
	part.Material = Enum.Material.Plastic
	if props then
		for key, value in props do
			(part :: any)[key] = value
		end
	end
	local studded = part.Material == Enum.Material.Plastic
		and part.Transparency < 1
		and part.Shape == Enum.PartType.Block
	for _, face in Enum.NormalId:GetEnumItems() do
		(part :: any)[face.Name .. "Surface"] = if studded then Enum.SurfaceType.Studs else Enum.SurfaceType.Smooth
	end
	part.Parent = parent
	built += 1
	if built % YIELD_EVERY == 0 then
		task.wait()
	end
	return part
end

-- Bloc donné par deux coins opposés
function Kit.span(parent: Instance, name: string, a: Vector3, b: Vector3, tone: Tone, props: Props?): Part
	return Kit.box(parent, name, (b - a):Abs(), CFrame.new((a + b) / 2), tone, props)
end

function Kit.invisible(parent: Instance, name: string, a: Vector3, b: Vector3, collide: boolean): Part
	return Kit.span(parent, name, a, b, "#FFFFFF", {
		Transparency = 1,
		CanCollide = collide,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
	})
end

-- Liste de blocs dans le repère `cf` : { x, dessous, z, largeur, hauteur, profondeur, couleur, nom?, propriétés? }
function Kit.blocks(parent: Instance, cf: CFrame, list: { any }, props: Props?, scale: number?): { Part }
	local k = scale or 1
	local parts = {}
	for _, b in list do
		local place = cf * CFrame.new(b[1] * k, (b[2] + b[5] / 2) * k, b[3] * k)
		table.insert(
			parts,
			Kit.box(parent, b[8] or "Block", Vector3.new(b[4], b[5], b[6]) * k, place, b[7], b[9] or props)
		)
	end
	return parts
end

-- Disque posé à plat : `at` est le milieu de son dessous
function Kit.disc(
	parent: Instance,
	name: string,
	radius: number,
	height: number,
	at: CFrame,
	tone: Tone,
	props: Props?
): Part
	local all: Props = if props then table.clone(props) else {}
	all.Shape = Enum.PartType.Cylinder
	all.Material = Enum.Material.SmoothPlastic
	local size = Vector3.new(height, radius * 2, radius * 2)
	return Kit.box(parent, name, size, at * CFrame.new(0, height / 2, 0) * CFrame.Angles(0, 0, math.pi / 2), tone, all)
end

-- Ampoule : DecorController les allume l'une après l'autre dans l'ordre de `phase`
function Kit.bulb(parent: Instance, at: Vector3, size: number, phase: number)
	local part = Kit.box(parent, "Bulb", Vector3.one * size, CFrame.new(at), Kit.Colors.Bulb, {
		Shape = Enum.PartType.Ball,
		Material = Enum.Material.Neon,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
	})
	part:SetAttribute("Phase", phase)
	CollectionService:AddTag(part, Kit.Tags.Bulb)
end

local function textLabel(key: string, tone: Tone): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = "Text"
	label.Size = UDim2.fromScale(0.92, 0.84)
	label.Position = UDim2.fromScale(0.04, 0.08)
	label.BackgroundTransparency = 1
	label.Font = Kit.Font
	label.TextScaled = true
	label.TextColor3 = Kit.color(tone)
	label.Text = Kit.text(key)
	label:SetAttribute("TextKey", key)
	local outline = Instance.new("UIStroke")
	outline.Color = Kit.color(Kit.Colors.Ink)
	outline.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize -- le contour garde sa proportion de loin
	outline.Thickness = 0.07
	outline.Parent = label
	CollectionService:AddTag(label, Kit.Tags.Text)
	return label
end

-- Texte sur une face d'un bloc
function Kit.sign(part: BasePart, face: Enum.NormalId, key: string, tone: Tone): TextLabel
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Sign"
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	-- TextScaled s'arrête à 100 pixels de haut : un grand panneau a donc moins de pixels par stud
	local size = part.Size
	local height = if face == Enum.NormalId.Top then math.min(size.X, size.Z) else size.Y
	gui.PixelsPerStud = math.min(30, 110 / height)
	gui.LightInfluence = 0
	gui.MaxDistance = 1000
	local label = textLabel(key, tone)
	label.Parent = gui
	gui.Parent = part
	return label
end

-- Texte flottant, toujours tourné vers la caméra ; taille en studs
function Kit.floating(parent: Instance, at: Vector3, width: number, height: number, key: string, tone: Tone)
	local anchor = Kit.invisible(parent, "Label", at - Vector3.one / 2, at + Vector3.one / 2, false)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Sign"
	gui.Size = UDim2.fromScale(width, height)
	gui.LightInfluence = 0
	gui.MaxDistance = 400
	textLabel(key, tone).Parent = gui
	gui.Parent = anchor
end

return Kit
