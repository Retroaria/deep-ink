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

-- Deep Ink's own strings in Portuguese (KOReader's translations don't have
-- them). Keyed by the English text, as passed to gettext.
local PT = {
    ["Press Back again to exit"] = "Toque Voltar mais uma vez para sair",
    ["Edge swipe, lower half: bookshelves"] = "Deslizar da borda, metade de baixo: estantes",
    ["Edge swipe, upper half: chapters"] = "Deslizar da borda, metade de cima: capítulos",
    ["Swipe from the left or right edge towards the center, in the lower half of the screen, to open your bookshelves, with the current book's bookshelf first."] = "Deslize da borda esquerda ou direita para o centro, na metade de baixo da tela, para abrir suas estantes, com a estante do livro atual em primeiro lugar.",
    ["While reading, swipe from the left or right edge towards the center, in the upper half of the screen, to open the book's chapters."] = "Durante a leitura, deslize da borda esquerda ou direita para o centro, na metade de cima da tela, para abrir os capítulos do livro.",
    ["%1 (darkest)"] = "%1 (mais escuro)",
    ["%1 (lightest)"] = "%1 (mais claro)",
    ["%1 gray levels"] = "%1 tons de cinza",
    ["%1 ppi"] = "%1 ppi",
    ["130 ppi (strong effect)"] = "130 ppi (efeito forte)",
    ["167 ppi (classic Kindle)"] = "167 ppi (Kindle clássico)",
    ["220 ppi (Xteink X4)"] = "220 ppi (Xteink X4)",
    ["300 ppi (Kindle Paperwhite)"] = "300 ppi (Kindle Paperwhite)",
    ["About Deep Ink"] = "Sobre o Deep Ink",
    ["Adds a subtle, static paper texture."] = "Acrescenta uma textura de papel sutil e fixa.",
    ["Applies the next time a bookshelf or folder is opened. Swipe left or right to turn pages."] = "Vale a partir da próxima vez que uma estante for aberta. Deslize para a esquerda ou para a direita para trocar de página.",
    ["Bookshelf \"%1\" already existed: %2 new books added from the folder.\n\nBooks added to this folder later will appear on it too."] = "A estante \"%1\" já existia: %2 livros novos acrescentados da pasta.\n\nLivros copiados para esta pasta depois também vão aparecer nela.",
    ["Bookshelf \"%1\" created with %2 books.\n\nBooks added to this folder later will appear on it too."] = "Estante \"%1\" criada com %2 livros.\n\nLivros copiados para esta pasta depois também vão aparecer nela.",
    ["Bookshelves"] = "Estantes",
    ["Carousel: 2 large covers"] = "Carrossel: 2 capas grandes",
    ["Choose the folder for the new bookshelf"] = "Escolha a pasta da nova estante",
    ["Covers per page"] = "Capas por página",
    ["Deep Immersion (DI)"] = "Deep Immersion (DI)",
    ["Deep Immersion off"] = "Deep Immersion desligado",
    ["Deep Immersion on"] = "Deep Immersion ligado",
    ["Deep Immersion"] = "Deep Immersion",
    ["Deep Ink (development build)"] = "Deep Ink (versão de desenvolvimento)",
    ["Deep Ink Beta %1"] = "Deep Ink Beta %1",
    ["Deep Ink lock screen"] = "Tela de bloqueio do Deep Ink",
    ["Dithering"] = "Pontilhado (dithering)",
    ["E-ink gray"] = "Cinza e-ink",
    ["Frequent (every 2-5 pages)"] = "Frequente (a cada 2–5 páginas)",
    ["Gray levels: %1"] = "Tons de cinza: %1",
    ["Grid: 3 × 3"] = "Grade: 3 × 3",
    ["If the buttons of a Bluetooth remote (e.g. AB Shutter) or the volume keys turn pages the wrong way, swap them here."] = "Se os botões de um controle Bluetooth (ex.: AB Shutter) ou as teclas de volume virarem a página no sentido errado, inverta-os aqui.",
    ["Ink spread"] = "Espalhamento da tinta",
    ["Makes letter edges slightly irregular, like ink absorbed by paper."] = "Deixa as bordas das letras levemente irregulares, como tinta absorvida pelo papel.",
    ["My bookshelves"] = "Minhas estantes",
    ["Native (no resolution change)"] = "Nativa (sem mudar a resolução)",
    ["Neutral"] = "Neutro",
    ["New bookshelf from folder"] = "Nova estante a partir de uma pasta",
    ["Normal (every 6-12 pages)"] = "Normal (a cada 6–12 páginas)",
    ["Off"] = "Desligado",
    ["Old and new letters dissolve into each other for a moment when the page turns, like e-ink."] = "Ao virar a página, as letras antigas e as novas se misturam por um instante, como no e-ink.",
    ["Page refresh flash: %1"] = "Piscada de atualização: %1",
    ["Page turn transition"] = "Transição ao virar a página",
    ["Paper grain"] = "Grão do papel",
    ["Paper shade: %1"] = "Tom do papel: %1",
    ["Paper tone: %1"] = "Cor do papel: %1",
    ["Physical keyboard shortcuts"] = "Atalhos de teclado físico",
    ["Pick a folder: it becomes a bookshelf with the same name and all its books."] = "Escolha uma pasta: ela vira uma estante com o mesmo nome e todos os livros dela.",
    ["Rare (every 12-20 pages)"] = "Rara (a cada 12–20 páginas)",
    ["Recently read"] = "Lidos recentemente",
    ["Reset Deep Immersion settings"] = "Restaurar ajustes do Deep Immersion",
    ["Shelf: 3 × 2"] = "Estante: 3 × 2",
    ["Simulated resolution: %1"] = "Resolução simulada: %1",
    ["Small: 4 × 4"] = "Pequena: 4 × 4",
    ["Swap page-turn buttons (remote control)"] = "Inverter botões de página (controle remoto)",
    ["Swipe from the left edge of the screen towards the right to open your bookshelves, with the current book's bookshelf first."] = "Deslize da borda esquerda da tela para o centro para abrir suas estantes, com a estante do livro atual em primeiro lugar.",
    ["Swipe from the left edge: bookshelves"] = "Deslizar da borda esquerda: estantes",
    ["Swipe from the right edge: chapters"] = "Deslizar da borda direita: capítulos",
    ["Toggle Deep Immersion"] = "Ligar/desligar Deep Immersion",
    ["Warm"] = "Quente",
    ["When the screen turns off while Deep Ink is open, the Deep Ink screen appears over Android's lock screen. Swipe to unlock and return to the book."] = "Ao apagar a tela com o Deep Ink aberto, a tela do Deep Ink aparece sobre o bloqueio do Android. Deslize para desbloquear e voltar ao livro.",
    ["While reading, swipe from the right edge of the screen towards the left to open the book's table of contents."] = "Durante a leitura, deslize da borda direita da tela para o centro para abrir o índice do livro.",
    ["Your bookshelves, with covers. Inside a bookshelf, open its menu to add a book or all books from a folder."] = "Suas estantes, com as capas. Cada estante mostra os livros da pasta dela.",
    ["native"] = "nativa",
    ["Deep Ink: simulates the look of an e-ink screen (resolution, gray levels, ink spread and paper grain) on regular Android displays."] = "Deep Ink: simula a aparência de uma tela e-ink (resolução, tons de cinza, espalhamento da tinta e grão do papel) em telas comuns de Android.",
    ["Deep Ink is based on KOReader. Deep Immersion (DI) simulates an e-ink screen: lower pixel density, few gray levels, ink spread on letter edges, paper grain and the occasional refresh flash.\n\nTip: assign \"Toggle Deep Immersion\" to a gesture (Settings → Taps and gestures → Gesture manager) to compare it with the normal screen in one tap."] = "O Deep Ink é baseado no KOReader. O Deep Immersion (DI) simula uma tela e-ink: menos pixels, poucos tons de cinza, tinta espalhada nas bordas das letras, grão do papel e uma piscada de atualização de vez em quando.\n\nDica: associe \"Ligar/desligar Deep Immersion\" a um gesto (Configurações → Toques e gestos → Gerenciador de gestos) para comparar com a tela normal num toque.",
    ["%1: %2 %"] = "%1: %2 %",
}
Terms.PT = PT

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
        local res = orig_call(g, msgid)
        if res == msgid and PT[msgid] then
            local lang = g.current_lang or ""
            if lang:sub(1, 2) == "pt" then return PT[msgid] end
        end
        return rewrite(res)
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
