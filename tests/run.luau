-- Tests des mesures du lobby. À lancer à la racine du dépôt : lune run tests/run

local process = require("@lune/process")

local World = require("../src/ReplicatedStorage/Config/World")
local Floors = require("../src/ReplicatedStorage/Config/Floors")
local Layout = require("../src/ReplicatedStorage/Shared/WorldLayout")
local En = require("../src/ReplicatedStorage/Shared/Strings/En")
local Fr = require("../src/ReplicatedStorage/Shared/Strings/Fr")

local passed, failed = 0, 0
local function check(name: string, ok: boolean)
	if ok then
		passed += 1
	else
		failed += 1
		print("ÉCHEC : " .. name)
	end
end

local plots, pad, lobby, machine = World.Plots, World.Pad, World.Lobby, World.Machine

for index = 1, plots.Count do
	local seconds = Layout.walkSeconds(index, World)
	check(`base {index} : {string.format("%.1f", seconds)} s de marche`, seconds <= plots.MaxWalkSeconds)
	local x = Layout.plotX(index, plots)
	check(`base {index} dans la cuvette`, math.abs(x) + plots.Size / 2 < lobby.HalfWidth - 4)
	local sx, sz = Layout.spot(index, plots.Count, pad)
	local fromCenter = math.sqrt(sx ^ 2 + (sz - pad.Z) ^ 2)
	check(
		`marque {index} sur le socle, hors du bouton`,
		fromCenter > pad.ButtonRadius + 3 and fromCenter < pad.Radius - 2
	)
	if index > 1 then
		local px, pz = Layout.spot(index - 1, plots.Count, pad)
		check(`marques {index - 1} et {index} assez écartées`, math.sqrt((sx - px) ^ 2 + (sz - pz) ^ 2) >= 4)
	end
end
check("bases qui ne se touchent pas", plots.Spacing > plots.Size)
check("bases devant la falaise du fond", plots.FrontZ + plots.Size < lobby.BackZ - 4)
check("socle devant la machine", pad.Z - pad.Radius > machine.Half)
check("coupelle devant la machine", pad.CupZ - 3 > machine.Half)
check("machine dans son renfoncement", World.Alcove.BackZ < -machine.Half and World.Alcove.HalfWidth > machine.Half)
check("trois étages, de 20 à 200 studs", Layout.floorBase(#Floors.List + 1, machine) == 200)
for _, floor in { Floors.List[1], Floors.List[2], Floors.List[3], Floors.Next } do
	check(`nom de l'étage {floor.Id}`, En["Floor." .. floor.Id] ~= nil)
end
for key in En do
	check(`texte français : {key}`, Fr[key] ~= nil)
end
for key in Fr do
	check(`texte anglais : {key}`, En[key] ~= nil)
end

print(`{passed} vérifications réussies, {failed} échec(s)`)
if failed > 0 then
	process.exit(1)
end
