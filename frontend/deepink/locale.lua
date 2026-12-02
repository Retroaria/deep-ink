--[[--
Deep Ink: on first start, use the Android system language for the UI
(KOReader starts in English until a language is chosen in the menu).

Portuguese without a country, or with any country other than Portugal,
becomes Brazilian Portuguese (old Android versions don't tell them apart).

@module deepink.locale
--]]

local Locale = {}

local function hasTranslation(code)
    local lfs = require("libs/libkoreader-lfs")
    return lfs.attributes("l10n/" .. code, "mode") == "directory"
end

local function androidLocale()
    local ok_android, android = pcall(require, "android")
    if not ok_android or not android.app or not android.app.config then return end
    local ffi = require("ffi")
    local lang = ffi.new("char[3]")
    local country = ffi.new("char[3]")
    local ok = pcall(function()
        android.lib.AConfiguration_getLanguage(android.app.config, lang)
        android.lib.AConfiguration_getCountry(android.app.config, country)
    end)
    if not ok then return end
    return ffi.string(lang, 2):lower(), ffi.string(country, 2):upper()
end

--- Picks the UI language from Android once, unless one was already chosen.
function Locale.apply(settings)
    if settings:readSetting("language") or settings:isTrue("deep_ink_locale_applied") then
        return
    end
    settings:makeTrue("deep_ink_locale_applied")
    local lang, country = androidLocale()
    if not lang or lang == "" or lang:byte(1) == 0 then return end
    local code
    if lang == "pt" then
        code = country == "PT" and "pt_PT" or "pt_BR"
    elseif lang == "zh" then
        code = (country == "TW" or country == "HK") and "zh_TW" or "zh_CN"
    elseif lang == "en" then
        return -- English is the default
    else
        local candidates = { lang .. "_" .. country, lang }
        for _, c in ipairs(candidates) do
            if hasTranslation(c) then code = c break end
        end
    end
    if code and hasTranslation(code) then
        settings:saveSetting("language", code)
    end
end

return Locale
