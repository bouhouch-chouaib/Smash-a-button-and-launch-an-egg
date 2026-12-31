--!strict
-- Tous les textes du jeu passent par ici. Anglais par défaut, français si la langue du compte commence par « fr ».

local LANGUAGES: { [string]: { [string]: string } } = { en = require(script.En), fr = require(script.Fr) }

local Strings = {}

function Strings.languageOf(localeId: string?): string
	local language = string.lower(string.sub(localeId or "", 1, 2))
	return if LANGUAGES[language] then language else "en"
end

function Strings.getIn(language: string, key: string): string
	return LANGUAGES[language][key] or LANGUAGES.en[key] or key
end

return Strings
