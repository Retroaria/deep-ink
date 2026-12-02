--[[--
Deep Ink start-up: the Deep Ink splash (logo on e-ink paper, the same picture
Android shows while the app loads), a Kindle-like negative/positive blink,
then the first screen appears with the e-ink page transition.

@module deepink.boot
--]]

local Blitbuffer = require("ffi/blitbuffer")
local CenterContainer = require("ui/widget/container/centercontainer")
local Device = require("device")
local FrameContainer = require("ui/widget/container/framecontainer")
local Geom = require("ui/geometry")
local ImageWidget = require("ui/widget/imagewidget")
local InputContainer = require("ui/widget/container/inputcontainer")
local UIManager = require("ui/uimanager")
local logger = require("logger")

local Boot = {}

local LOGO = "plugins/deepink.koplugin/deepink-logo.png"

local Splash = InputContainer:extend{
    name = "DeepInkBootSplash",
    covers_fullscreen = true,
}

function Splash:init()
    local screen = Device.screen
    local w, h = screen:getWidth(), screen:getHeight()
    self.dimen = Geom:new{ x = 0, y = 0, w = w, h = h }
    local logo_w = math.floor(math.min(w, h) * 0.62)
    self[1] = FrameContainer:new{
        background = Blitbuffer.COLOR_WHITE,
        bordersize = 0, padding = 0, margin = 0,
        width = w, height = h,
        CenterContainer:new{
            dimen = Geom:new{ w = w, h = h },
            ImageWidget:new{
                file = LOGO,
                width = logo_w,
                height = math.floor(logo_w * 0.25),
                scale_factor = 0,
                alpha = true,
            },
        },
    }
end

function Boot.run()
    if not Device:isAndroid() then return end
    local ok, Immersion = pcall(require, "deepink/immersion")
    if not ok or not Immersion:isEnabled() then return end
    local splash = Splash:new{}
    UIManager:show(splash)
    UIManager:forceRePaint()
    UIManager:scheduleIn(0.15, function()
        local done, err = pcall(function() Immersion:bootBlink() end)
        if not done then logger.warn("Deep Ink: boot blink failed:", err) end
        -- The first screen comes in with the e-ink page transition.
        Immersion:notePageTurn()
        UIManager:close(splash)
        UIManager:setDirty(nil, "full")
    end)
end

return Boot
