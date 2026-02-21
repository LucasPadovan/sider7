--[[
=========================
CommentaryServer module original idea: nesa24 (Configurado para mis Mods Viper12)
Game research and programming: juce, nesa24, predator002
Requires: sider.dll 7.0.2.0+
Requires: GameVersion 1.3.0
Enhanced with Random Commentary Selection
=========================
--]]

local m = { version = "v1.0" }

local patterns = {
    "sound\\awb\\00_TEAM.awb",
    "sound\\awb\\10_PLAYER.awb",
    "sound\\awb\\20_MAIN.awb",
    "sound\\awb\\30_MAIN.awb",
    "sound\\awb\\40_MAIN.awb",
    --"sound\\awb\\50_MAIN.awb",  -- Commented out: file not present in commentary packs
    "sound\\awb\\60_ADD.awb",
    "sound\\acb\\00_TEAM.acb",
    "sound\\acb\\10_PLAYER.acb",
    "sound\\acb\\20_MAIN.acb",
    "sound\\acb\\30_MAIN.acb",
    "sound\\acb\\40_MAIN.acb",
    --"sound\\acb\\50_MAIN.acb",  -- Commented out: file not present in commentary packs
    "sound\\acb\\60_ADD.acb",
    "sound\\config\\Rc\\rc_config.bin",
    "sound\\config\\Control\\ng_list.xml",
    "sound\\config\\Control\\tree_control.xml",
}

local language_codes = {
    ["eng"] = 0,      -- English
    ["fra"] = 1,      -- French
    ["ger"] = 2,      -- German
    ["ita"] = 3,      -- Italian
    ["spa"] = 4,      -- Spanish
    ["jpn"] = 5,      -- Japanese
    ["kor"] = 6,      -- Korean
    ["chi"] = 7,      -- Traditional Chinese
    ["use"] = 8,      -- US English
    ["pol"] = 9,      -- Polish
    ["por"] = 0x0a,   -- Portuguese
    ["mex"] = 0x0b,   -- Mexican Spanish
    ["rus"] = 0x0c,   -- Russian
    ["gre"] = 0x0d,   -- Greek
    ["swe"] = 0x0e,   -- Swedish
    ["nld"] = 0x0f,   -- Dutch
    ["bra"] = 0x10,   -- Brazilian Portuguese
    ["tur"] = 0x11,   -- Turkish
    ["zha"] = 0x12,   -- Simplified Chinese
    ["ara"] = 0x13,   -- Arabic
    ["ags"] = 0x14,   -- Argentine Spanish
    ["chl"] = 0x15,   -- Chilean Spanish
    ["man"] = 0x16,   -- Mandarin Chinese
    ["can"] = 0x17,   -- Cantonese Chinese
}

local content_root
local sider_dir
local curr_lang
local user_lang
local last_loaded
local structure_addr
local read_language_addr
local patched

local map_teams = {}
local map_competitions = {}

-- Random mode variables
local random_folder_lang_code = nil  -- Store the language code of the selected random folder

-- map priority: the order in which the maps are used to select language.
-- if teams_first is set to false, then: first look in map_competitions, then in map_teams
-- if teams_first is set to true, then: first look in map_teams, then in map_competitions
-- (if entry is not found in the first map, only then the second map is checked.)
local teams_first = false

-- Commentary configuration
local config = {
    mode = "random-match",  -- "random-match", "random-session", "competition", "manual"
    exclude_folders = {},
    overlay_control = true  -- Allow overlay control
}
local commentary_packs = {}  -- Map of folder_name -> language_code
local available_folders = {}  -- List of available folder names
local selected_folder = nil  -- Currently selected folder (for random/manual modes)
local selected_lang_code = nil  -- Language code for selected folder
local session_folder = nil  -- Folder selected for session mode
local session_lang_code = nil  -- Language code for session mode
local manual_index = 1  -- Current index for manual mode
local overlay_state = "normal"  -- "normal", "main_menu", "mode_menu"


local function trim(s)
    return s:gsub("^%s*(.-)%s*$", "%1")
end


local function split(s, inSplitPattern)
    local outResults = {}
    local theCommentStart = string.find( s, "#", 1 )
    local data = s
    if theCommentStart ~= nil then
        data = string.sub(s, 1, theCommentStart-1)
    end

    local theStart = 1
    local theSplitStart, theSplitEnd = string.find( data, inSplitPattern, theStart )
    while theSplitStart do
        outResults[#outResults+1] = trim(string.sub( data, theStart, theSplitStart-1 ))
        theStart = theSplitEnd + 1
        theSplitStart, theSplitEnd = string.find( data, inSplitPattern, theStart )
    end
    outResults[#outResults+1] = trim(string.sub( data, theStart ))
    return outResults
end


local function len(map)
    local count = 0
    if map ~= nil then
        for k, _ in pairs(map) do
            count = count + 1
        end
    end
    return count
end


-- Load configuration from config.ini
local function load_config()
    local config_file = content_root .. "config.ini"
    local f = io.open(config_file)
    if not f then
        log("INFO: config.ini not found, using default settings")
        return
    end

    local current_section = ""
    for line in f:lines() do
        line = trim(line)

        -- Check for section headers
        local section = line:match("^%[(.+)%]$")
        if section then
            current_section = section
            log(string.format("DEBUG: Reading config section: %s", section))
        elseif line ~= "" and not line:match("^#") then
            local key, value = line:match("^([^=]+)=(.*)$")
            if key and value then
                key = trim(key)
                value = trim(value)

                -- Parse based on section
                if current_section == "Commentary Packs" then
                    -- Add to commentary_packs map
                    commentary_packs[key] = value
                    log(string.format("DEBUG: Commentary pack: %s -> %s", key, value))
                else
                    -- Parse Commentary Settings
                    if key == "mode" then
                        if value == "random-match" or value == "random-session" or value == "competition" or value == "manual" then
                            config.mode = value
                        else
                            log(string.format("WARN: Invalid mode '%s', using default 'random-match'", value))
                            config.mode = "random-match"
                        end
                    elseif key == "overlay_control" then
                        config.overlay_control = (value:lower() == "true" or value == "1")
                    elseif key == "exclude_folders" then
                        config.exclude_folders = {}
                        for folder in value:gmatch("([^,]+)") do
                            config.exclude_folders[trim(folder)] = true
                        end
                    end
                end
            end
        end
    end
    f:close()

    -- Build available_folders list from commentary_packs
    available_folders = {}
    for folder_name, lang_code in pairs(commentary_packs) do
        if not config.exclude_folders[folder_name] then
            table.insert(available_folders, folder_name)
        end
    end

    log(string.format("Config loaded: mode=%s, overlay_control=%s",
        config.mode, tostring(config.overlay_control)))
    log(string.format("Loaded %d commentary packs from config", len(commentary_packs)))
    log(string.format("Available folders: %s", table.concat(available_folders, ", ")))
end


-- Get language code for a commentary folder from config
local function get_language_for_folder(folder_name)
    local lang_code = commentary_packs[folder_name]
    if lang_code then
        log(string.format("DEBUG: Language for folder '%s': %s", folder_name, lang_code))
        return lang_code
    else
        log(string.format("WARN: No language code configured for folder: %s", folder_name))
        return nil
    end
end

-- Select random folder
local function select_random_folder()
    log(string.format("DEBUG: select_random_folder called, available folders: %d", #available_folders))
    if #available_folders == 0 then
        log("WARN: No commentary folders available for random selection")
        return nil, nil
    end

    math.randomseed(os.time())
    local index = math.random(#available_folders)
    local selected = available_folders[index]
    log(string.format("Random folder selected: %s (index %d of %d)", selected, index, #available_folders))

    -- Get the language code for this folder from config
    local lang_code = get_language_for_folder(selected)
    if not lang_code then
        log(string.format("ERROR: No language code configured for folder: %s", selected))
        return nil, nil
    end

    log(string.format("Random folder language from config: %s", lang_code))
    return selected, lang_code
end


-- Get current manual selection
local function get_manual_selection()
    if #available_folders == 0 then
        log("WARN: No commentary folders available for manual selection")
        return nil, nil
    end

    -- Ensure manual_index is within bounds
    if manual_index < 1 then
        manual_index = #available_folders
    elseif manual_index > #available_folders then
        manual_index = 1
    end

    local selected = available_folders[manual_index]
    local lang_code = get_language_for_folder(selected)
    log(string.format("Manual selection: %s (index %d of %d, lang: %s)", selected, manual_index, #available_folders, tostring(lang_code)))
    return selected, lang_code
end


-- Navigate manual selection
local function manual_next()
    manual_index = manual_index + 1
    if manual_index > #available_folders then
        manual_index = 1
    end
    log(string.format("Manual: Next -> %s (%d/%d)", available_folders[manual_index], manual_index, #available_folders))
end

local function manual_prev()
    manual_index = manual_index - 1
    if manual_index < 1 then
        manual_index = #available_folders
    end
    log(string.format("Manual: Previous -> %s (%d/%d)", available_folders[manual_index], manual_index, #available_folders))
end


-- Apply language override immediately (for overlay changes)
local function apply_language_override()
    if not structure_addr or not read_language_addr then
        log("WARN: Cannot apply language override - addresses not initialized")
        return
    end

    if not curr_lang then
        log("WARN: Cannot apply language override - no curr_lang set")
        return
    end

    -- Force ACB reload
    log("DEBUG: Forcing ACB reload for overlay change")
    local addr = memory.unpack("u64", memory.read(structure_addr, 8))
    memory.write(addr + 0x94, "\x08")

    -- Enforce language
    local lang_code = language_codes[curr_lang] or 0x18
    log(string.format("DEBUG: Applying language override: 0x%x for lang: %s", lang_code, curr_lang))
    memory.write(read_language_addr, "\x48\xb9" .. memory.pack("u8", lang_code) .. "\x00\x00\x00\x00\x00\x00\x00")

    patched = true
    log("DEBUG: Language override applied via overlay")
end


local function load_map_txt(map, filename)
    local delim = ","
    local full_path = content_root .. "\\" .. filename
    log(string.format("DEBUG: Loading map file: %s", full_path))
    local f = io.open(full_path)
    if not f then
        log("WARN: map file: " .. full_path .. " not found. Skipping")
        return
    end
    local count = 0
    for line in f:lines() do
        local fields = split(line, delim)
        if #fields > 1 then
            local key = tonumber(fields[1])
            if key ~= nil and fields[2] ~= nil and fields[2] ~= "" then
                map[key] = fields[2]
                count = count + 1
            end
        end
    end
    f:close()
    log(string.format("%s: %d entries loaded", filename, count))
end


function m.get_filepath(ctx, filename, key)
    -- log(string.format("DEBUG: get_filepath called with filename: %s", filename))
    for i,pattern in ipairs(patterns) do
        if string.match(filename, pattern) then
            log(string.format("DEBUG: Pattern matched: %s", pattern))
            last_loaded = filename
            if not patched and pattern == "sound\\acb\\00_TEAM.acb" then
                user_lang = filename:sub(1,3)
                log(string.format("new user_lang = %s", user_lang))
            end

            -- Apply folder redirection if a folder is selected (random or manual modes)
            if selected_folder then
                local redirected_path = selected_folder .. "\\" .. filename
                log(string.format("****** %s: redirecting to: %s", config.mode:upper(), redirected_path))
                log(string.format("DEBUG: Full path would be: %s%s", content_root, redirected_path))
                return redirected_path
            end

            log(string.format("****** using: %s", filename))
            if patched and pattern == "sound\\awb\\40_MAIN.awb" then
                log("DEBUG: Clearing patch after 40_MAIN.awb")
                m.clear_patch(ctx)
            end
            return
        end
    end
    -- log(string.format("DEBUG: No pattern matched for: %s", filename))
end


function m.set_teams(ctx, home, away)
    log(string.format("DEBUG: set_teams called - home: %s, away: %s, tournament_id: %s", tostring(home), tostring(away), tostring(ctx.tournament_id)))
    log(string.format("DEBUG: mode = %s", config.mode))

    -- Handle different modes
    if config.mode == "random-match" then
        -- Select new random folder for each match
        log("DEBUG: Mode: random-match - selecting new random folder")
        selected_folder, selected_lang_code = select_random_folder()
        if selected_folder and selected_lang_code then
            log(string.format("RANDOM-MATCH: Using folder '%s' with language '%s'", selected_folder, selected_lang_code))
            curr_lang = selected_lang_code
        else
            log("WARN: random-match mode but no folder/language selected!")
        end

    elseif config.mode == "random-session" then
        -- Select random folder once per session
        if not session_folder then
            log("DEBUG: Mode: random-session - selecting folder for session")
            session_folder, session_lang_code = select_random_folder()
        end
        if session_folder and session_lang_code then
            selected_folder = session_folder
            selected_lang_code = session_lang_code
            log(string.format("RANDOM-SESSION: Using folder '%s' with language '%s'", selected_folder, selected_lang_code))
            curr_lang = selected_lang_code
        else
            log("WARN: random-session mode but no folder/language selected!")
        end

    elseif config.mode == "manual" then
        -- Use manually selected folder
        log("DEBUG: Mode: manual - using manual selection")
        selected_folder, selected_lang_code = get_manual_selection()
        if selected_folder and selected_lang_code then
            log(string.format("MANUAL: Using folder '%s' with language '%s'", selected_folder, selected_lang_code))
            curr_lang = selected_lang_code
        else
            log("WARN: manual mode but no folder/language selected!")
        end

    elseif config.mode == "competition" then
        -- Use map_competitions.txt to determine language
        log("DEBUG: Mode: competition - using map_competitions.txt")
        if teams_first then
            -- map_teams has priority
            curr_lang = map_teams[home]
            curr_lang = curr_lang or map_competitions[ctx.tournament_id]
            log(string.format("DEBUG: teams_first mode - checking team %s first", tostring(home)))
        else
            -- map_competitions has priority
            curr_lang = map_competitions[ctx.tournament_id]
            curr_lang = curr_lang or map_teams[home]
            log(string.format("DEBUG: competitions_first mode - checking tournament %s first", tostring(ctx.tournament_id)))
        end
        selected_folder = nil  -- Clear selected folder in competition mode
        selected_lang_code = nil
    end

    log(string.format("user_lang = %s", tostring(user_lang)))
    log(string.format("curr_lang = %s", tostring(curr_lang)))

    -- force ACB reload
    log("DEBUG: Forcing ACB reload")
    local addr = memory.unpack("u64", memory.read(structure_addr, 8))
    memory.write(addr + 0x94, "\x08")

    -- enforce language - ALWAYS write to memory, whether random or mapped
    local lang_code = language_codes[curr_lang or user_lang] or 0x18
    log(string.format("DEBUG: Enforcing language code: 0x%x for lang: %s", lang_code, tostring(curr_lang or user_lang)))
    memory.write(read_language_addr, "\x48\xb9" .. memory.pack("u8", lang_code) .. "\x00\x00\x00\x00\x00\x00\x00")

    patched = true
    log("DEBUG: set_teams completed, patched = true")
end


function m.clear_patch(ctx)
    -- restore replaced code
    memory.write(read_language_addr, "\x48\x8b\x47\x70\x48\x8b\x00\x8b\x48\x18")
    log("replaced code for language reading restored")
    patched = false
end


-- Module metadata
local CATEGORY = "🎨 CONTENT: Audio"
local MODULE_NAME = "Commentary Server"

-- Handle overlay interactions and display
function m.overlay_on(ctx)
    local header = string.format("%s | %s %s\n%s", CATEGORY, MODULE_NAME, m.version, string.rep("─", 55))

    -- Build detailed info display
    local info_parts = {}
    table.insert(info_parts, string.format("Mode: %s", config.mode:upper()))
    table.insert(info_parts, string.format("User Lang: %s", user_lang or "?"))
    table.insert(info_parts, string.format("Override Lang: %s", curr_lang or "none"))

    if selected_folder then
        table.insert(info_parts, string.format("Selected: %s (%s)", selected_folder, selected_lang_code or "?"))
    elseif config.mode == "competition" then
        table.insert(info_parts, "Selected: (from map)")
    end

    local base_info = table.concat(info_parts, " | ")
    local content

    if overlay_state == "main_menu" then
        if config.mode == "manual" then
            local current = selected_folder or (available_folders[manual_index] or "?")
            local current_lang = selected_lang_code or get_language_for_folder(available_folders[manual_index])
            content = string.format("%s\nMANUAL MENU: %s (%s) [%d/%d]\nF1=Prev | F2=Next | F3=Change Mode | F4=Exit",
                base_info, current, current_lang or "?", manual_index, #available_folders)
        elseif config.mode == "random-match" or config.mode == "random-session" then
            content = string.format("%s\nRANDOM MENU: %s\nF1=Re-Roll Random | F3=Change Mode | F4=Exit",
                base_info, config.mode:upper())
        else
            content = string.format("%s\nMENU: %s\nF3=Change Mode | F4=Exit",
                base_info, config.mode:upper())
        end
    elseif overlay_state == "mode_menu" then
        content = string.format("%s\nMODE SELECTION:\nF1=random-match | F2=random-session | F3=competition | F4=manual | ESC=Back", base_info)
    else
        -- Normal display
        if config.overlay_control then
            content = base_info .. " | F10=Menu"
        else
            content = base_info
        end
    end

    return string.format("%s\n%s", header, content)
end


-- Handle key presses for overlay menu navigation
function m.key_down(ctx, vkey)
    if not config.overlay_control then
        return
    end

    if overlay_state == "normal" then
        if vkey == 0x79 then  -- F10 key - Open Main Menu
            overlay_state = "main_menu"
            log("OVERLAY: Opened main menu")
            return
        end

    elseif overlay_state == "main_menu" then
        if vkey == 0x70 then  -- F1 key
            if config.mode == "manual" then
                -- Manual mode: Previous pack
                manual_prev()
                selected_folder, selected_lang_code = get_manual_selection()
                if selected_lang_code then
                    curr_lang = selected_lang_code
                    apply_language_override()
                end
                log(string.format("OVERLAY: Manual previous -> %s (%s)", selected_folder or "?", selected_lang_code or "?"))
            elseif config.mode == "random-match" or config.mode == "random-session" then
                -- Random modes: Re-roll random selection
                local new_folder, new_lang = select_random_folder()
                if new_folder and new_lang then
                    if config.mode == "random-session" then
                        session_folder = new_folder
                        session_lang_code = new_lang
                        selected_folder = new_folder
                        selected_lang_code = new_lang
                    else
                        selected_folder = new_folder
                        selected_lang_code = new_lang
                    end
                    curr_lang = new_lang
                    apply_language_override()
                    log(string.format("OVERLAY: Re-rolled %s -> %s (%s)", config.mode, new_folder, new_lang))
                end
            end
            return
        elseif vkey == 0x71 then  -- F2 key - Next (manual mode only)
            if config.mode == "manual" then
                manual_next()
                selected_folder, selected_lang_code = get_manual_selection()
                if selected_lang_code then
                    curr_lang = selected_lang_code
                    apply_language_override()
                end
                log(string.format("OVERLAY: Manual next -> %s (%s)", selected_folder or "?", selected_lang_code or "?"))
            end
            return
        elseif vkey == 0x72 then  -- F3 key - Change Mode
            overlay_state = "mode_menu"
            log("OVERLAY: Opened mode menu")
            return
        elseif vkey == 0x73 then  -- F4 key - Exit Menu
            overlay_state = "normal"
            log("OVERLAY: Closed main menu")
            return
        end
    elseif overlay_state == "mode_menu" then
        if vkey == 0x70 then  -- F1 key - random-match
            config.mode = "random-match"
            session_folder = nil
            session_lang_code = nil
            selected_folder = nil
            selected_lang_code = nil
            overlay_state = "main_menu"
            log("MODE: Changed to random-match")
            return
        elseif vkey == 0x71 then  -- F2 key - random-session
            config.mode = "random-session"
            session_folder = nil
            session_lang_code = nil
            selected_folder = nil
            selected_lang_code = nil
            overlay_state = "main_menu"
            log("MODE: Changed to random-session")
            return
        elseif vkey == 0x72 then  -- F3 key - competition
            config.mode = "competition"
            session_folder = nil
            session_lang_code = nil
            selected_folder = nil
            selected_lang_code = nil
            overlay_state = "main_menu"
            log("MODE: Changed to competition")
            return
        elseif vkey == 0x73 then  -- F4 key - manual
            config.mode = "manual"
            session_folder = nil
            session_lang_code = nil
            -- Initialize manual selection
            selected_folder, selected_lang_code = get_manual_selection()
            overlay_state = "main_menu"
            log(string.format("MODE: Changed to manual - selected: %s", selected_folder or "?"))
            return
        elseif vkey == 0x1B then  -- ESC key - Back
            overlay_state = "main_menu"
            log("OVERLAY: Back to main menu")
            return
        end
    end
end


function m.init(ctx)
    sider_dir = ctx.sider_dir                                                  -- store sider directory
    content_root = sider_dir .. "content\\commentary-server\\"                 -- set root folder
    log(string.format("DEBUG: Initializing commentary-server module"))
    log(string.format("DEBUG: content_root = %s", content_root))
    log(string.format("DEBUG: sider_dir = %s", sider_dir))

    -- Load configuration (this also loads commentary packs from config.ini)
    log("DEBUG: Loading configuration...")
    load_config()

    log("DEBUG: Loading map files...")
    load_map_txt(map_competitions, "map_competitions.txt")                     -- load competitions map
    load_map_txt(map_teams, "map_teams.txt")                                   -- load team map
    log(string.format("teams_first: %s", teams_first))

    log("DEBUG: Registering callbacks...")
    ctx.register("set_teams", m.set_teams)                                     -- set check team map procedure
    ctx.register("livecpk_get_filepath", m.get_filepath)                       -- check file loads
    ctx.register("overlay_on", m.overlay_on)
    ctx.register("key_down", m.key_down)                                       -- handle key presses for confirmation
    log("DEBUG: Callbacks registered successfully")

    --[[
    0000000140C5672D | 45:0FB6F6                | movzx r14d,r14b                            |
    0000000140C56731 | 83F8 13                  | cmp eax,13                                 |
    0000000140C56734 | 45:0F44F4                | cmove r14d,r12d                            |
    0000000140C56738 | 48:8B0D 5198AA02         | mov rcx,qword ptr ds:[1436FFF90]           |
    --]]
    log("DEBUG: Searching for data-structure address in memory...")
    local pos = memory.search_process("\x45\x0f\xb6\xf6\x83\xf8\x13\x45\x0f\x44\xf4\x48\x8b\x0d")
    if not pos then
        log("ERROR: unable to find data-structure address")
        error("unable to find data-structure address")
    end
    pos = pos + 14
    local offset = memory.unpack("i32", memory.read(pos, 4))
    structure_addr = pos + 4 + offset
    log(string.format("structure address: %s", memory.hex(structure_addr)))

    --[[
    0000000140EA1468 | 48:8B47 70                      | mov rax,qword ptr ds:[rdi+70]           | start reading new language
    0000000140EA146C | 48:8B00                         | mov rax,qword ptr ds:[rax]              |
    0000000140EA146F | 8B48 18                         | mov ecx,dword ptr ds:[rax+18]           |
    0000000140EA1472 | E8 B9560300                     | call pes2021.140ED6B30                  |
    --]]
    log("DEBUG: Searching for read-language address in memory...")
    read_language_addr = memory.search_process("\x48\x8b\x47\x70\x48\x8b\x00\x8b\x48\x18\xe8")
    if not read_language_addr then
        log("ERROR: unable to find code position for reading language")
        error("unable to find code position for reading language")
    end
    log(string.format("read-language address: %s", memory.hex(read_language_addr)))
    log("DEBUG: commentary-server initialization complete!")
end

return m
