--!strict
-- Jauge : l'aiguille monte puis redescend, `period` secondes par trajet. Module pur, partagé client et serveur.

export type Config = { Period: number, Middle: number, Perfect: number }

local GaugeMath = {}

-- Position de l'aiguille, 0 = tout en bas, 1 = tout en haut
function GaugeMath.positionAt(elapsed: number, cfg: Config): number
	local t = math.max(elapsed, 0) % (2 * cfg.Period)
	if t > cfg.Period then
		t = 2 * cfg.Period - t
	end
	return t / cfg.Period
end

-- 1 basse, 2 milieu, 3 PARFAIT
function GaugeMath.zoneAt(position: number, cfg: Config): number
	if position >= cfg.Perfect then
		return 3
	elseif position >= cfg.Middle then
		return 2
	end
	return 1
end

return GaugeMath
