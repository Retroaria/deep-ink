--[[--
Deep Ink welcome screen: shown instead of an empty bookshelves list.

A bookshelf is a folder: the user picks a folder, its name becomes the
bookshelf's name and its books are on it.

@module koplugin.deepink.welcome
--]]

local Blitbuffer = require("ffi/blitbuffer")
local Button = require("ui/widget/button")
local CenterContainer = require("ui/widget/container/centercontainer")
local Device = require("device")
local Font = require("ui/font")
local FrameContainer = require("ui/widget/container/framecontainer")
local Geom = require("ui/geometry")
local ImageWidget = require("ui/widget/imagewidget")
local InputContainer = require("ui/widget/container/inputcontainer")
local TextBoxWidget = require("ui/widget/textboxwidget")
local UIManager = require("ui/uimanager")
local VerticalGroup = require("ui/widget/verticalgroup")
local VerticalSpan = require("ui/widget/verticalspan")
local Screen = Device.screen

local function isPortuguese()
    local lang = G_reader_settings:readSetting("language") or os.getenv("LANGUAGE") or os.getenv("LANG") or ""
    return lang:sub(1, 2) == "pt"
end

local TEXT = {
    en = {
        title = "Welcome to Deep Ink",
        body = "Each bookshelf is a folder on your device.\n\nPut your books in folders, one folder per bookshelf (for example “Portuguese”, “English”). Choose a folder and it becomes a bookshelf with the same name and all its books.\n\nTo add a book later, just copy it into the folder.",
        button = "Create your first bookshelf",
        note = "Tip: Deep Ink starts at 300 ppi. For the feel of the first Kindles and older e-ink screens, lower the resolution in the Deep Ink tab (the first icon of the top menu).",
    },
    pt = {
        title = "Bem-vindo ao Deep Ink",
        body = "Cada estante é uma pasta do seu aparelho.\n\nColoque seus livros em pastas, uma pasta para cada estante (por exemplo “Português”, “Inglês”). Escolha uma pasta e ela vira uma estante com o mesmo nome e todos os livros dela.\n\nPara adicionar um livro depois, é só copiá-lo para a pasta.",
        button = "Criar a primeira estante",
        note = "Dica: o Deep Ink começa em 300 ppi. Para a sensação dos primeiros Kindles e das telas e-ink antigas, diminua a resolução na aba Deep Ink (o primeiro ícone do menu de cima).",
    },
}

local Welcome = InputContainer:extend{
    name = "DeepInkWelcome",
    covers_fullscreen = true,
    logo_path = nil,
    on_create = nil, -- function(): pick a folder and create the bookshelf
    on_exit = nil,   -- function(): leave the app
}

function Welcome:init()
    local t = isPortuguese() and TEXT.pt or TEXT.en
    local w, h = Screen:getWidth(), Screen:getHeight()
    local content_w = math.floor(w * 0.84)
    self.dimen = Geom:new{ x = 0, y = 0, w = w, h = h }
    if Device:hasKeys() then
        self.key_events = { Close = { { Device.input.group.Back } } }
    end

    local group = VerticalGroup:new{ align = "center" }
    if self.logo_path then
        local logo_w = math.floor(w * 0.66)
        table.insert(group, ImageWidget:new{
            file = self.logo_path,
            width = logo_w,
            height = math.floor(logo_w * 0.25),
            scale_factor = 0,
            alpha = true,
        })
        table.insert(group, VerticalSpan:new{ width = Screen:scaleBySize(28) })
    end
    table.insert(group, TextBoxWidget:new{
        text = t.title,
        face = Font:getFace("tfont", 24),
        width = content_w,
        alignment = "center",
    })
    table.insert(group, VerticalSpan:new{ width = Screen:scaleBySize(20) })
    table.insert(group, TextBoxWidget:new{
        text = t.body,
        face = Font:getFace("infofont", 18),
        width = content_w,
        alignment = "center",
    })
    table.insert(group, VerticalSpan:new{ width = Screen:scaleBySize(32) })
    table.insert(group, Button:new{
        text = t.button,
        width = content_w,
        text_font_size = 20,
        callback = function()
            if self.on_create then self.on_create() end
        end,
    })
    table.insert(group, VerticalSpan:new{ width = Screen:scaleBySize(28) })
    table.insert(group, FrameContainer:new{
        bordersize = Screen:scaleBySize(1),
        radius = Screen:scaleBySize(6),
        padding = Screen:scaleBySize(10),
        background = Blitbuffer.COLOR_LIGHT_GRAY,
        TextBoxWidget:new{
            text = t.note,
            face = Font:getFace("infofont", 16),
            width = content_w - Screen:scaleBySize(22),
            alignment = "center",
        },
    })

    self[1] = FrameContainer:new{
        background = Blitbuffer.COLOR_WHITE,
        bordersize = 0,
        padding = 0,
        margin = 0,
        width = w,
        height = h,
        CenterContainer:new{
            dimen = Geom:new{ w = w, h = h },
            group,
        },
    }
end

function Welcome:onShow()
    UIManager:setDirty(self, "full")
    return true
end

function Welcome:onClose()
    UIManager:close(self)
    if self.on_exit then self.on_exit() end
    return true
end

return Welcome
