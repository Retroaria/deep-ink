--[[--
Deep Ink: calls KOReader's "collections" bookshelves, in every language
where it matters (English and Portuguese).

Installed right after the UI language is set (reader.lua), it post-processes
the strings returned by gettext, so menus, dialogs and messages all say
"Bookshelf/Bookshelves" (English) or "Estante/Estantes" (Portuguese).
Both "coleção" and "estante" are feminine, so Portuguese grammar still fits.

@module deepink.terms
--]]

local Terms = {}

local REPLACEMENTS = {
    -- order matters: plurals before singulars
    { "Collections", "Bookshelves" },
    { "collections", "bookshelves" },
    { "Collection", "Bookshelf" },
    { "collection", "bookshelf" },
    { "Coleções", "Estantes" },
    { "coleções", "estantes" },
    { "Coleção", "Estante" },
    { "coleção", "estante" },
    -- European Portuguese (pre-reform spelling)
    { "Colecções", "Estantes" },
    { "colecções", "estantes" },
    { "Colecção", "Estante" },
    { "colecção", "estante" },
}

local function rewrite(s)
    if type(s) ~= "string" then return s end
    if not (s:find("ollection", 1, true) or s:find("oleç", 1, true) or s:find("olecç", 1, true)) then
        return s
    end
    for i = 1, #REPLACEMENTS do
        local from, to = REPLACEMENTS[i][1], REPLACEMENTS[i][2]
        s = s:gsub(from, to)
    end
    return s
end
Terms.rewrite = rewrite

function Terms.install(gettext)
    if Terms.installed then return end
    local mt = getmetatable(gettext)
    if not mt or not mt.__call then return end
    local orig_call = mt.__call
    mt.__call = function(g, msgid)
        return rewrite(orig_call(g, msgid))
    end
    local index = mt.__index
    if type(index) == "table" then
        for _, name in ipairs({ "ngettext", "pgettext", "npgettext" }) do
            local orig = index[name]
            if type(orig) == "function" then
                index[name] = function(...)
                    return rewrite(orig(...))
                end
            end
        end
    end
    Terms.installed = true
end

return Terms
