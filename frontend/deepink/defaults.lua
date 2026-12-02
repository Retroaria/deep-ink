--[[--
Deep Ink: defaults applied once at startup (from reader.lua), so they also
reach people who already had KOReader/Deep Ink settings.

@module deepink.defaults
--]]

local Defaults = {}

function Defaults.apply(settings)
    -- Books converted with fixed line heights (e.g. "line-height: 14.4pt")
    -- overlap their lines when the font is made bigger: ignore publisher
    -- line heights, so the reader's own line spacing is used.
    if not settings:isTrue("deep_ink_default_lineheight") then
        local tweaks = settings:readSetting("style_tweaks")
        if not tweaks then
            tweaks = {}
            local CssTweaks = require("ui/data/css_tweaks")
            for k, v in pairs(CssTweaks.DEFAULT_GLOBAL_STYLE_TWEAKS) do tweaks[k] = v end
        end
        tweaks["lineheight_all_inherit"] = true
        settings:saveSetting("style_tweaks", tweaks)
        settings:makeTrue("deep_ink_default_lineheight")
    end

    -- Folder navigation: the Android back button goes to the parent folder,
    -- and browsing can't go above the home folder (into Android's system
    -- folders), which was confusing.
    if not settings:isTrue("deep_ink_default_folders") then
        if settings:readSetting("back_in_filemanager") == nil then
            settings:saveSetting("back_in_filemanager", "parent_folder")
        end
        if settings:readSetting("lock_home_folder") == nil then
            settings:makeTrue("lock_home_folder")
        end
        settings:makeTrue("deep_ink_default_folders")
    end

    -- Book settings (.sdr) are kept in the app's own storage, not next to
    -- the books, so nothing is left in the book folders.
    if settings:readSetting("document_metadata_folder") == nil then
        settings:saveSetting("document_metadata_folder", "dir")
    end

    -- Back button in a book: close it and return to its bookshelf (no
    -- "Location history is empty", no "Exit KOReader?").
    if not settings:isTrue("deep_ink_default_back") then
        settings:saveSetting("back_in_reader", "filebrowser")
        settings:makeTrue("deep_ink_default_back")
    end

    -- Start where the user left off (book, bookshelf or file browser).
    if not settings:isTrue("deep_ink_default_start") then
        local start_with = settings:readSetting("start_with")
        if start_with == nil or start_with == "filemanager" then
            settings:saveSetting("start_with", "deepink_resume")
        end
        settings:makeTrue("deep_ink_default_start")
    end
end

--- Remembers where the user is, for "deepink_resume".
function Defaults.setPlace(place, shelf)
    G_reader_settings:saveSetting("deep_ink_last_place", place)
    if shelf then
        G_reader_settings:saveSetting("deep_ink_last_shelf", shelf)
    end
end

return Defaults
