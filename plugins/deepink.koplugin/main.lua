--[[--
Deep Ink: Deep Immersion (DI) menu and toggle.

The rendering itself lives in deepink/immersion.lua; this plugin installs the
screen hook, adds the menu entries and a dispatcher action, so DI can be
toggled from a gesture.

@module koplugin.deepink
--]]

local Device = require("device")

if not Device:isAndroid() then
    return { disabled = true, }
end

local Dispatcher = require("dispatcher")
local Immersion = require("deepink/immersion")
local SleepScreen = require("deepink_sleepscreen")
local Places = require("deepink/defaults")

local PLUGIN_DIR = debug.getinfo(1, "S").source:match("^@(.*)/[^/]*$") or "plugins/deepink.koplugin"
local LOGO = PLUGIN_DIR .. "/deepink-logo.png"
local newShelfFromFolder -- defined below; a bookshelf is always created from a folder
local welcome_widget

local function shelfCount()
    local ReadCollection = require("readcollection")
    local n = 0
    for name in pairs(ReadCollection.coll) do
        if name ~= ReadCollection.default_collection_name then n = n + 1 end
    end
    return n
end

-- Remember the last bookshelf opened, to reopen it at startup.
do
    local FMColl = require("apps/filemanager/filemanagercollection")
    if not FMColl._deepink_wrapped then
        local UIManager = require("ui/uimanager")
        local InfoMessage = require("ui/widget/infomessage")
        local _ = require("gettext")
        local GestureRange = require("ui/gesturerange")
        local Geom = require("ui/geometry")
        local function homeMode()
            return G_reader_settings:nilOrTrue("deep_ink_home_shelves")
        end
        -- The bookshelves replace the file browser: a swipe down from the top
        -- (or a tap on the title) opens the top menu, as in the file browser.
        local function addTopMenuGesture(menu_widget, ui)
            if not ui or not ui.menu or not ui.menu.onShowMenu then return end
            local screen = Device.screen
            local w, h = screen:getWidth(), screen:getHeight()
            local band = Geom:new{ x = math.floor(w * 0.18), y = 0, w = math.floor(w * 0.64), h = math.floor(h * 0.08) }
            menu_widget.ges_events = menu_widget.ges_events or {}
            menu_widget.ges_events.DeepInkTopTap = { GestureRange:new{ ges = "tap", range = band } }
            menu_widget.ges_events.DeepInkTopSwipe = { GestureRange:new{ ges = "swipe", range = band } }
            menu_widget.onDeepInkTopTap = function()
                ui.menu:onShowMenu()
                return true
            end
            menu_widget.onDeepInkTopSwipe = function(_self, _arg, ges)
                if ges.direction ~= "south" then return false end
                ui.menu:onShowMenu()
                return true
            end
        end

        local orig_show_coll = FMColl.onShowColl
        FMColl.onShowColl = function(coll_self, collection_name, ...)
            local ReadCollection = require("readcollection")
            Places.setPlace("shelf", collection_name or ReadCollection.default_collection_name)
            local ret = orig_show_coll(coll_self, collection_name, ...)
            local m = coll_self.booklist_menu
            if m and homeMode() then
                addTopMenuGesture(m, coll_self.ui)
                -- Closing a bookshelf goes back to the bookshelves, never to
                -- the folders. (Opening a book closes it differently.)
                local orig_close_all = m.onCloseAllMenus
                m.onCloseAllMenus = function(menu_self, ...)
                    local r = orig_close_all(menu_self, ...)
                    if not coll_self.coll_list then
                        coll_self:onShowCollList()
                    end
                    return r
                end
            end
            return ret
        end
        -- Creating a bookshelf always means choosing a folder (its name
        -- becomes the bookshelf's name): no empty, hand-named bookshelves.
        FMColl.addCollection = function(coll_self)
            newShelfFromFolder(coll_self.ui)
        end

        local orig_show_list = FMColl.onShowCollList
        FMColl.onShowCollList = function(coll_self, file_or_selected, ...)
            if file_or_selected == nil then Places.setPlace("shelves") end
            -- No bookshelf yet: a welcome screen instead of an empty list.
            if file_or_selected == nil and homeMode() and shelfCount() == 0 then
                if not welcome_widget then
                    local Welcome = require("deepink_welcome")
                    local ui = coll_self.ui
                    welcome_widget = Welcome:new{
                        logo_path = LOGO,
                        on_create = function() newShelfFromFolder(ui) end,
                        on_exit = function()
                            welcome_widget = nil
                            if ui and ui.onClose then ui:onClose() end
                        end,
                    }
                    addTopMenuGesture(welcome_widget, ui)
                    UIManager:show(welcome_widget)
                end
                return true
            end
            local ret = orig_show_list(coll_self, file_or_selected, ...)
            local m = coll_self.coll_list
            if m and file_or_selected == nil and homeMode() then
                addTopMenuGesture(m, coll_self.ui)
                -- The bookshelves are the root: leaving them leaves the app
                -- (like Android's back on any home screen), no file browser.
                m.onCloseAllMenus = function()
                    if coll_self.booklist_menu then
                        UIManager:close(m)
                        coll_self.coll_list = nil
                        return true
                    end
                    -- Back twice to leave, like Android apps: the first press
                    -- only says so.
                    local now = os.time()
                    if not m.deepink_exit_armed or now - m.deepink_exit_armed > 3 then
                        m.deepink_exit_armed = now
                        UIManager:show(InfoMessage:new{
                            text = _("Press Back again to exit"),
                            timeout = 2,
                        })
                        return true
                    end
                    local ui = coll_self.ui
                    UIManager:close(m)
                    coll_self.coll_list = nil
                    if ui and ui.onClose then ui:onClose() end
                    return true
                end
            end
            return ret
        end
        FMColl._deepink_wrapped = true
    end
    -- Bookshelves made from a folder mirror it: books deleted, renamed or
    -- moved out of the folder also leave the shelf (KOReader only adds).
    local ReadCollection = require("readcollection")
    if not ReadCollection._deepink_wrapped then
        local lfs = require("libs/libkoreader-lfs")
        local ffiUtil = require("ffi/util")
        local orig_update = ReadCollection.updateCollectionFromFolder
        ReadCollection.updateCollectionFromFolder = function(rc, name, folders, is_showing)
            local count = orig_update(rc, name, folders, is_showing)
            local settings = rc.coll_settings[name]
            local coll = rc.coll[name]
            if settings and settings.deepink_mirror and settings.folders and coll then
                local roots = {}
                for folder in pairs(settings.folders) do
                    table.insert(roots, (ffiUtil.realpath(folder) or folder):gsub("/*$", "") .. "/")
                end
                local removed = false
                for file in pairs(coll) do
                    local inside = false
                    for _i, root in ipairs(roots) do
                        if file:sub(1, #root) == root then inside = true break end
                    end
                    if not inside or lfs.attributes(file, "mode") ~= "file" then
                        coll[file] = nil
                        removed = true
                    end
                end
                if removed then rc:write({ [name] = true }) end
            end
            return count
        end
        ReadCollection._deepink_wrapped = true
    end
    -- The house icon of the file browser goes to the bookshelves: they are
    -- Deep Ink's home. (Hold it for the file browser's folder menu.)
    local FileManager = require("apps/filemanager/filemanager")
    if not FileManager._deepink_wrapped then
        local orig_home = FileManager.onHome
        FileManager.onHome = function(fm_self, ...)
            if fm_self.collections and G_reader_settings:nilOrTrue("deep_ink_home_shelves") then
                fm_self.collections:onShowCollList()
                return true
            end
            return orig_home(fm_self, ...)
        end
        FileManager._deepink_wrapped = true
    end
    -- Bookshelves and file lists: turning a page gets the e-ink transition too.
    local Menu = require("ui/widget/menu")
    if not Menu._deepink_wrapped then
        for _i, method in ipairs({ "onNextPage", "onPrevPage" }) do
            local orig = Menu[method]
            Menu[method] = function(menu_self, ...)
                local page = menu_self.page
                local ret = orig(menu_self, ...)
                if menu_self.page ~= page then
                    Immersion:notePageTurn()
                end
                return ret
            end
        end
        Menu._deepink_wrapped = true
    end
end
local InfoMessage = require("ui/widget/infomessage")
local SpinWidget = require("ui/widget/spinwidget")
local UIManager = require("ui/uimanager")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local _ = require("gettext")
local T = require("ffi/util").template

local DeepInk = WidgetContainer:extend{
    name = "deepink",
    is_doc_only = false,
}

local DPI_CHOICES = {
    { 300, _("300 ppi (Kindle Paperwhite)") },
    { 220, _("220 ppi (Xteink X4)") },
    { 167, _("167 ppi (classic Kindle)") },
    { 130, _("130 ppi (strong effect)") },
    { 0,   _("Native (no resolution change)") },
}

local LEVEL_CHOICES = { 4, 8, 16 }

local FLASH_CHOICES = {
    { "off",      _("Off") },
    { "rare",     _("Rare (every 12-20 pages)") },
    { "normal",   _("Normal (every 6-12 pages)") },
    { "frequent", _("Frequent (every 2-5 pages)") },
}

local PAPER_CHOICES = {
    { "eink",  _("E-ink gray") },
    { "light", _("Neutral") },
    { "warm",  _("Warm") },
}

-- "Deep Ink Beta 6", from version.txt written at build time.
local function deepInkVersion()
    local f = io.open(DeepInk.path .. "/version.txt", "r")
    local raw = f and f:read("*a") or ""
    if f then f:close() end
    local number = raw:match("(%d+)")
    if number then
        return T(_("Deep Ink Beta %1"), number)
    end
    return _("Deep Ink (development build)")
end

local function sleepScreenEnabled()
    return G_reader_settings:nilOrTrue("deep_ink_sleep_screen")
end

function DeepInk:init()
    Immersion:loadSettings()
    Immersion:install(Device.screen)
    SleepScreen:setShowWhenLocked(sleepScreenEnabled())
    -- Folder navigation is locked to the home folder (see deepink/defaults.lua):
    -- make sure there is one, the storage root on Android.
    if G_reader_settings:isTrue("lock_home_folder") and not G_reader_settings:readSetting("home_dir") then
        G_reader_settings:saveSetting("home_dir", Device.home_dir)
    end
    if not self.ui.document then
        -- Back from a book: return to its bookshelf (or the bookshelves),
        -- not to Android's folders. At app start, reader.lua decides.
        local coming_from_book = G_reader_settings:readSetting("deep_ink_last_place") == "book"
            and DeepInk.started
        if coming_from_book and G_reader_settings:nilOrTrue("deep_ink_home_shelves") then
            local ui = self.ui
            UIManager:nextTick(function()
                if not ui.collections then return end
                local ReadCollection = require("readcollection")
                local shelf = G_reader_settings:readSetting("deep_ink_last_shelf")
                if shelf and ReadCollection.coll[shelf] then
                    ui.collections:onShowColl(shelf)
                else
                    ui.collections:onShowCollList()
                end
            end)
        else
            Places.setPlace("filemanager")
        end
    end
    DeepInk.started = true
    self:onDispatcherRegisterActions()
    self.ui.menu:registerToMainMenu(self)
    self:registerEdgeSwipe()
end

function DeepInk:onDispatcherRegisterActions()
    Dispatcher:registerAction("deep_immersion_toggle", {
        category = "none",
        event = "ToggleDeepImmersion",
        title = _("Toggle Deep Immersion"),
        screen = true,
    })
end

local function redraw()
    UIManager:setDirty("all", "full")
end

function DeepInk:onReaderReady()
    Places.setPlace("book")
end

--[[--
Bookshelves quick panel: swipe from the left edge of the screen (towards the
right). Lists the bookshelves, the current book's own shelf first, so it's
one swipe and one tap from a book to its shelf.
--]]
function DeepInk:showShelvesPanel()
    local ButtonDialog = require("ui/widget/buttondialog")
    local ReadCollection = require("readcollection")
    local ui = self.ui
    if not ui.collections then return end
    local dialog
    local function open(name)
        UIManager:close(dialog)
        ui.collections:onShowColl(name)
    end

    local current = {}
    local file = ui.document and ui.document.file
    if file then
        current = ReadCollection:getCollectionsWithFile(file)
    end
    local names = {}
    for name in pairs(ReadCollection.coll) do
        table.insert(names, name)
    end
    table.sort(names, function(a, b)
        local oa = ReadCollection.coll_settings[a] and ReadCollection.coll_settings[a].order or 0
        local ob = ReadCollection.coll_settings[b] and ReadCollection.coll_settings[b].order or 0
        return oa < ob
    end)

    local buttons = {}
    -- the current book's shelves first
    for _i, name in ipairs(names) do
        if current[name] then
            table.insert(buttons, {{
                text = "▸ " .. ui.collections:getCollectionTitle(name),
                callback = function() open(name) end,
            }})
        end
    end
    for _i, name in ipairs(names) do
        if not current[name] then
            table.insert(buttons, {{
                text = ui.collections:getCollectionTitle(name),
                callback = function() open(name) end,
            }})
        end
    end
    table.insert(buttons, {
        {
            text = _("My bookshelves"),
            callback = function()
                UIManager:close(dialog)
                ui.collections:onShowCollList()
            end,
        },
        {
            text = _("Recently read"),
            callback = function()
                UIManager:close(dialog)
                if ui.history then ui.history:onShowHist() end
            end,
        },
    })
    dialog = ButtonDialog:new{
        title = _("Bookshelves"),
        title_align = "center",
        buttons = buttons,
    }
    UIManager:show(dialog)
end

-- Edge swipes, made for the thumb of the hand holding the phone, mirrored on
-- both sides: from the left edge towards the center, or from the right edge
-- towards the center. Upper half: the book's chapters. Lower half: the
-- bookshelves.
function DeepInk:registerEdgeSwipe()
    if not self.ui.registerTouchZones then return end
    local function chapters()
        if self.ui.toc and self.ui.document and G_reader_settings:nilOrTrue("deep_ink_edge_toc") then
            self.ui.toc:onShowToc()
            return true
        end
        return false
    end
    local function shelves()
        if G_reader_settings:nilOrTrue("deep_ink_edge_shelves") then
            self:showShelvesPanel()
            return true
        end
        return false
    end
    local zones = {}
    for _i, side in ipairs({ { x = 0, dir = "east" }, { x = 0.92, dir = "west" } }) do
        for _j, half in ipairs({ { y = 0.05, action = chapters, name = "toc" },
                                 { y = 0.5, action = shelves, name = "shelves" } }) do
            table.insert(zones, {
                id = "deepink_edge_" .. side.dir .. "_" .. half.name,
                ges = "swipe",
                screen_zone = { ratio_x = side.x, ratio_y = half.y, ratio_w = 0.08, ratio_h = 0.45 },
                overrides = { "paging_swipe", "rolling_swipe", "filemanager_swipe" },
                handler = function(ges)
                    if ges.direction ~= side.dir then return false end
                    return half.action()
                end,
            })
        end
    end
    self.ui:registerTouchZones(zones)
end

function DeepInk:onPageUpdate()
    Immersion:notePageTurn()
    -- don't consume the event, other modules need it
end

-- Screen turned off (or app left): show the sleep screen if it was the screen.
function DeepInk:onRequestSuspend()
    if sleepScreenEnabled() and not SleepScreen:isScreenOn() then
        SleepScreen:show(self.path .. "/deepink-logo.png")
    end
    -- don't consume the event
end

function DeepInk:onResume()
    if not sleepScreenEnabled() then return end
    -- Shown over the lock screen: never reveal the book before unlocking.
    -- If the sleep screen is already up, it stays until the user swipes.
    if SleepScreen:isLocked() then
        SleepScreen:show(self.path .. "/deepink-logo.png")
    else
        SleepScreen:onResume()
    end
end

function DeepInk:onToggleDeepImmersion()
    local on = not Immersion:isEnabled()
    Immersion:set("enabled", on)
    redraw()
    UIManager:show(InfoMessage:new{
        text = on and _("Deep Immersion on") or _("Deep Immersion off"),
        timeout = 1,
    })
    return true
end

-- Changes a setting and redraws, so the effect is visible right away.
local function setAndRedraw(key, value, touchmenu_instance)
    Immersion:set(key, value)
    if touchmenu_instance then touchmenu_instance:updateItems() end
    redraw()
end

local function percentItem(key, title, info)
    return {
        text_func = function()
            return T(_("%1: %2 %"), title, Immersion:get(key))
        end,
        enabled_func = function() return Immersion:isEnabled() end,
        keep_menu_open = true,
        callback = function(touchmenu_instance)
            UIManager:show(SpinWidget:new{
                title_text = title,
                info_text = info,
                value = Immersion:get(key),
                default_value = Immersion.DEFAULTS[key],
                value_min = 0,
                value_max = 100,
                value_step = 5,
                value_hold_step = 20,
                unit = "%",
                ok_always_enabled = true,
                callback = function(spin)
                    setAndRedraw(key, spin.value, touchmenu_instance)
                end,
            })
        end,
    }
end

function DeepInk:getMenu()
    local dpi_items = {}
    for idx = 1, #DPI_CHOICES do
        local choice = DPI_CHOICES[idx]
        table.insert(dpi_items, {
            text = choice[2],
            radio = true,
            checked_func = function() return Immersion:get("dpi") == choice[1] end,
            callback = function(touchmenu_instance)
                setAndRedraw("dpi", choice[1], touchmenu_instance)
            end,
        })
    end

    local level_items = {}
    for idx = 1, #LEVEL_CHOICES do
        local levels = LEVEL_CHOICES[idx]
        table.insert(level_items, {
            text = T(_("%1 gray levels"), levels),
            radio = true,
            checked_func = function() return Immersion:get("levels") == levels end,
            callback = function(touchmenu_instance)
                setAndRedraw("levels", levels, touchmenu_instance)
            end,
        })
    end

    local paper_items = {}
    for idx = 1, #PAPER_CHOICES do
        local choice = PAPER_CHOICES[idx]
        table.insert(paper_items, {
            text = choice[2],
            radio = true,
            checked_func = function() return Immersion:get("paper") == choice[1] end,
            callback = function(touchmenu_instance)
                setAndRedraw("paper", choice[1], touchmenu_instance)
            end,
        })
    end

    local shade_items = {}
    for shade = 1, #Immersion.SHADES do
        table.insert(shade_items, {
            text = shade == 1 and T(_("%1 (lightest)"), shade)
                or shade == #Immersion.SHADES and T(_("%1 (darkest)"), shade)
                or tostring(shade),
            radio = true,
            checked_func = function() return Immersion:get("shade") == shade end,
            callback = function(touchmenu_instance)
                setAndRedraw("shade", shade, touchmenu_instance)
            end,
        })
    end

    local flash_items = {}
    for idx = 1, #FLASH_CHOICES do
        local choice = FLASH_CHOICES[idx]
        table.insert(flash_items, {
            text = choice[2],
            radio = true,
            checked_func = function() return Immersion:get("flash") == choice[1] end,
            callback = function(touchmenu_instance)
                setAndRedraw("flash", choice[1], touchmenu_instance)
            end,
        })
    end

    local function flashLabel()
        local flash = Immersion:get("flash")
        for idx = 1, #FLASH_CHOICES do
            if FLASH_CHOICES[idx][1] == flash then
                return (FLASH_CHOICES[idx][2]:gsub(" %(.*%)", ""))
            end
        end
        return flash
    end

    local function dpiLabel()
        local dpi = Immersion:get("dpi")
        if not dpi or dpi == 0 then return _("native") end
        return T(_("%1 ppi"), dpi)
    end

    local function paperLabel()
        local paper = Immersion:get("paper")
        for idx = 1, #PAPER_CHOICES do
            local choice = PAPER_CHOICES[idx]
            if choice[1] == paper then return choice[2] end
        end
        return paper
    end

    local items = {}
    items.deepink_enable = {
        text = _("Deep Immersion (DI)"),
        checked_func = function() return Immersion:isEnabled() end,
        keep_menu_open = true,
        callback = function(touchmenu_instance)
            setAndRedraw("enabled", not Immersion:isEnabled(), touchmenu_instance)
        end,
    }
    items.deepink_resolution = {
        text_func = function() return T(_("Simulated resolution: %1"), dpiLabel()) end,
        enabled_func = function() return Immersion:isEnabled() end,
        sub_item_table = dpi_items,
    }
    items.deepink_levels = {
        text_func = function() return T(_("Gray levels: %1"), Immersion:get("levels")) end,
        enabled_func = function() return Immersion:isEnabled() end,
        sub_item_table = level_items,
    }
    items.deepink_dither = {
        text = _("Dithering"),
        enabled_func = function() return Immersion:isEnabled() end,
        checked_func = function() return Immersion:get("dither") end,
        keep_menu_open = true,
        callback = function(touchmenu_instance)
            setAndRedraw("dither", not Immersion:get("dither"), touchmenu_instance)
        end,
    }
    items.deepink_spread = percentItem("spread", _("Ink spread"),
        _("Makes letter edges slightly irregular, like ink absorbed by paper."))
    items.deepink_grain = percentItem("grain", _("Paper grain"),
        _("Adds a subtle, static paper texture."))
    items.deepink_shade = {
        text_func = function() return T(_("Paper shade: %1"), Immersion:get("shade")) end,
        enabled_func = function() return Immersion:isEnabled() end,
        sub_item_table = shade_items,
    }
    items.deepink_tone = {
        text_func = function() return T(_("Paper tone: %1"), paperLabel()) end,
        enabled_func = function() return Immersion:isEnabled() end,
        sub_item_table = paper_items,
    }
    items.deepink_flash = {
        text_func = function() return T(_("Page refresh flash: %1"), flashLabel()) end,
        enabled_func = function() return Immersion:isEnabled() end,
        sub_item_table = flash_items,
    }
    items.deepink_transition = {
        text = _("Page turn transition"),
        help_text = _("Old and new letters dissolve into each other for a moment when the page turns, like e-ink."),
        enabled_func = function() return Immersion:isEnabled() end,
        checked_func = function() return Immersion:get("transition") end,
        keep_menu_open = true,
        callback = function(touchmenu_instance)
            setAndRedraw("transition", not Immersion:get("transition"), touchmenu_instance)
        end,
    }
    items.deepink_sleep_screen = {
        text = _("Deep Ink lock screen"),
        help_text = _("When the screen turns off while Deep Ink is open, the Deep Ink screen appears over Android's lock screen. Swipe to unlock and return to the book."),
        checked_func = sleepScreenEnabled,
        keep_menu_open = true,
        callback = function(touchmenu_instance)
            local on = not sleepScreenEnabled()
            G_reader_settings:saveSetting("deep_ink_sleep_screen", on)
            SleepScreen:setShowWhenLocked(on)
            if touchmenu_instance then touchmenu_instance:updateItems() end
        end,
    }
    items.deepink_physical_keyboard = {
        text = _("Physical keyboard shortcuts"),
        help_text = _("Turn on only if you use a real Bluetooth/USB keyboard. Page turner remotes (e.g. AB Shutter) also identify as keyboards; with this off, they turn pages without making menus show keyboard shortcut letters. Restart Deep Ink after changing it."),
        checked_func = function() return G_reader_settings:isTrue("deep_ink_physical_keyboard") end,
        keep_menu_open = true,
        callback = function(touchmenu_instance)
            G_reader_settings:flipNilOrFalse("deep_ink_physical_keyboard")
            if touchmenu_instance then touchmenu_instance:updateItems() end
            UIManager:askForRestart()
        end,
    }
    items.deepink_swap_buttons = {
        text = _("Swap page-turn buttons (remote control)"),
        help_text = _("If the buttons of a Bluetooth remote (e.g. AB Shutter) or the volume keys turn pages the wrong way, swap them here."),
        checked_func = function() return G_reader_settings:isTrue("input_invert_page_turn_keys") end,
        keep_menu_open = true,
        callback = function(touchmenu_instance)
            local Event = require("ui/event")
            UIManager:broadcastEvent(Event:new("SwapPageTurnButtons"))
            if touchmenu_instance then touchmenu_instance:updateItems() end
        end,
    }
    items.deepink_reset = {
        text = _("Reset Deep Immersion settings"),
        keep_menu_open = true,
        callback = function(touchmenu_instance)
            Immersion:resetSettings()
            if touchmenu_instance then touchmenu_instance:updateItems() end
            redraw()
        end,
    }
    items.deepink_about = {
        text = _("About Deep Ink"),
        keep_menu_open = true,
        callback = function()
            UIManager:show(InfoMessage:new{
                text = deepInkVersion() .. "\n\n" .. _([[Deep Ink is based on KOReader. Deep Immersion (DI) simulates an e-ink screen: lower pixel density, few gray levels, ink spread on letter edges, paper grain and the occasional refresh flash.

Tip: assign "Toggle Deep Immersion" to a gesture (Settings → Taps and gestures → Gesture manager) to compare it with the normal screen in one tap.]]),
            })
        end,
    }
    return items
end

-- New bookshelf from a folder: the folder name becomes the bookshelf name,
-- all its books (subfolders included) are added, and the folder stays linked,
-- so books copied there later show up on the shelf too.
newShelfFromFolder = function(ui)
    local PathChooser = require("ui/widget/pathchooser")
    local ReadCollection = require("readcollection")
    UIManager:show(PathChooser:new{
        title = _("Choose the folder for the new bookshelf"),
        path = G_reader_settings:readSetting("home_dir"),
        select_file = false,
        onConfirm = function(folder)
            local name = folder:match("([^/]+)/*$") or folder
            -- A bookshelf with that name already exists: link the folder to it
            -- and bring in its books, instead of creating "Name (2)".
            local existed = ReadCollection.coll[name] ~= nil
            if not existed then
                ReadCollection:addCollection(name)
            end
            local settings = ReadCollection.coll_settings[name]
            settings.folders = settings.folders or {}
            settings.folders[folder] = { subfolders = true, scan_on_show = true }
            settings.deepink_mirror = true -- shelf shows exactly the folder's books
            local count = ReadCollection:updateCollectionFromFolder(name)
            ReadCollection:write({ [name] = true })
            UIManager:show(InfoMessage:new{
                text = existed
                    and T(_("Bookshelf \"%1\" already existed: %2 new books added from the folder.\n\nBooks added to this folder later will appear on it too."), name, count)
                    or T(_("Bookshelf \"%1\" created with %2 books.\n\nBooks added to this folder later will appear on it too."), name, count),
                timeout = 4,
            })
            if welcome_widget then
                UIManager:close(welcome_widget)
                welcome_widget = nil
            end
            if ui.collections then
                if ui.collections.coll_list then
                    ui.collections:updateCollListItemTable(true)
                end
                ui.collections:onShowColl(name)
            end
        end,
    })
end

-- Bookshelves: KOReader collections, shown with covers (mosaic).
function DeepInk:getShelvesMenu()
    local ui = self.ui
    return {
        deepink_shelves_new = {
            text = _("New bookshelf from folder"),
            help_text = _("Pick a folder: it becomes a bookshelf with the same name and all its books."),
            callback = function()
                newShelfFromFolder(ui)
            end,
        },
        deepink_shelves_open = {
            text = _("My bookshelves"),
            help_text = _("Your bookshelves, with covers. Inside a bookshelf, open its menu to add a book or all books from a folder."),
            callback = function()
                if ui.collections then ui.collections:onShowCollList() end
            end,
        },
        deepink_shelves_layout = {
            text = _("Covers per page"),
            sub_item_table_func = function()
                local BookInfoManager = require("bookinfomanager")
                local layouts = {
                    { 2, 1, _("Carousel: 2 large covers") },
                    { 3, 2, _("Shelf: 3 × 2") },
                    { 3, 3, _("Grid: 3 × 3") },
                    { 4, 4, _("Small: 4 × 4") },
                }
                local items = {}
                for idx = 1, #layouts do
                    local l = layouts[idx]
                    table.insert(items, {
                        text = l[3],
                        radio = true,
                        checked_func = function()
                            return (BookInfoManager:getSetting("nb_cols_portrait") or 3) == l[1]
                               and (BookInfoManager:getSetting("nb_rows_portrait") or 3) == l[2]
                        end,
                        callback = function()
                            BookInfoManager:saveSetting("nb_cols_portrait", l[1])
                            BookInfoManager:saveSetting("nb_rows_portrait", l[2])
                            UIManager:show(InfoMessage:new{
                                text = _("Applies the next time a bookshelf or folder is opened. Swipe left or right to turn pages."),
                                timeout = 3,
                            })
                        end,
                    })
                end
                return items
            end,
        },
        deepink_shelves_edge = {
            text = _("Edge swipe, lower half: bookshelves"),
            help_text = _("Swipe from the left or right edge towards the center, in the lower half of the screen, to open your bookshelves, with the current book's bookshelf first."),
            checked_func = function() return G_reader_settings:nilOrTrue("deep_ink_edge_shelves") end,
            callback = function()
                G_reader_settings:flipNilOrTrue("deep_ink_edge_shelves")
            end,
        },
        deepink_toc_edge = {
            text = _("Edge swipe, upper half: chapters"),
            help_text = _("While reading, swipe from the left or right edge towards the center, in the upper half of the screen, to open the book's chapters."),
            checked_func = function() return G_reader_settings:nilOrTrue("deep_ink_edge_toc") end,
            callback = function()
                G_reader_settings:flipNilOrTrue("deep_ink_edge_toc")
            end,
        },
        deepink_shelves_recent = {
            text = _("Recently read"),
            callback = function()
                if ui.history then ui.history:onShowHist() end
            end,
        },
    }
end

function DeepInk:addToMainMenu(menu_items)
    for key, item in pairs(self:getMenu()) do
        menu_items[key] = item
    end
    for key, item in pairs(self:getShelvesMenu()) do
        menu_items[key] = item
    end
end

return DeepInk
