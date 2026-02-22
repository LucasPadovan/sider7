local m = {}

-- CONTROL KEYS
local KEY_PAGEUP, KEY_PAGEDOWN = 0x21, 0x22
local KEY_HOME, KEY_END = 0x24, 0x23

local hook_addr, cave_addr, data_addr = nil, nil, nil
local aob_v1 = "\x48\x8B\x40\x2C\x48\x89\x02\x48\x89\xD0\xC3"
local aob_v2 = "\x48\x8B\x40\x2C\x48\x89\x02\x48\x8B\xC2\xC3"

-- NAME MAPS
local p_style_names = {[0]="-", [1]="Goal Poacher", [2]="Dummy Runner", [3]="Fox in the Box", [4]="Prolific Winger", [5]="Classic No. 10", [6]="Hole Player", [7]="Box-to-Box", [8]="Anchor Man", [9]="The Destroyer", [10]="Extra Frontman", [11]="Off. Full-back", [12]="Def. Full-back", [13]="Target Man", [14]="Creative Playmaker", [15]="Build Up", [16]="Off. GK", [17]="Def. GK", [18]="Roaming Flank", [19]="Cross Specialist", [20]="Orchestrator", [21]="Full-back Finisher"}
local foot_names = {[0]="Right", [1]="Left"}

-- COMPLETE LIBRARY (9 PAGES - PERFECT MAPPED FROM CT FILE)
local pages = {
    { name = "MAIN ATTRIBUTES 1", items = {
        {name="Off.Aware", off=0x03, s=0, l=7, max=99, min=40}, {name="Ball Ctrl",  off=0x06, s=5, l=7, max=99, min=40},
        {name="Dribbling", off=0x05, s=6, l=7, max=99, min=40}, {name="Tight Pos", off=0x08, s=0, l=7, max=99, min=40},
        {name="Low Pass",  off=0x09, s=6, l=7, max=99, min=40}, {name="Loft Pass", off=0x0A, s=5, l=7, max=99, min=40},
        {name="Finishing", off=0x08, s=7, l=7, max=99, min=40}, {name="Heading",   off=0x0C, s=0, l=7, max=99, min=40},
        {name="Plc Kick",  off=0x0E, s=5, l=7, max=99, min=40}, {name="Curl",      off=0x10, s=0, l=7, max=99, min=40}
    }},
    { name = "MAIN ATTRIBUTES 2", items = {
        {name="Speed",     off=0x14, s=7, l=7, max=99, min=40}, {name="Accel.",   off=0x18, s=7, l=7, max=99, min=40},
        {name="Kick Pwr",  off=0x18, s=0, l=7, max=99, min=40}, {name="Jump",      off=0x19, s=6, l=7, max=99, min=40},
        {name="Phy.Cont",  off=0x15, s=6, l=7, max=99, min=40}, {name="Balance",   off=0x16, s=5, l=7, max=99, min=40},
        {name="Stamina",   off=0x1A, s=5, l=7, max=99, min=40}, {name="Def.Aware", off=0x04, s=0, l=7, max=99, min=40},
        {name="Ball Win",  off=0x0C, s=7, l=7, max=99, min=40}, {name="Aggress.",  off=0x0D, s=6, l=7, max=99, min=40}
    }},
    { name = "GK STATS & FORM", items = {
        {name="GK Aware",  off=0x04, s=7, l=7, max=99, min=40}, {name="GK Catch",  off=0x10, s=7, l=7, max=99, min=40},
        {name="GK Clearing",off=0x11, s=6, l=7, max=99, min=40}, {name="GK Reflex", off=0x12, s=5, l=7, max=99, min=40},
        {name="GK Reach",  off=0x14, s=0, l=7, max=99, min=40}, {name="Form",      off=0x17, s=4, l=3, max=7, d=1},
        {name="Inj.Res",   off=0x22, s=6, l=2, max=2,   d=1}, {name="W.F.Usage", off=0x23, s=0, l=2, max=3, d=1},
        {name="W.F.Acc",   off=0x22, s=4, l=2, max=3,   d=1}
    }},
    { name = "SKILLS 1", items = {
        {name="Scissors Feint", off=0x24, s=3, l=1, max=1}, {name="Double Touch",   off=0x29, s=0, l=1, max=1},
        {name="Flip Flap",      off=0x24, s=4, l=1, max=1}, {name="Marseille Turn", off=0x24, s=5, l=1, max=1},
        {name="Sombrero",       off=0x24, s=6, l=1, max=1}, {name="Cross Over Turn",off=0x29, s=1, l=1, max=1},
        {name="Cut Behind",     off=0x24, s=7, l=1, max=1}, {name="Scotch Move",    off=0x25, s=0, l=1, max=1},
        {name="Step On Skill",  off=0x28, s=3, l=1, max=1}, {name="Heading Skill",  off=0x25, s=1, l=1, max=1}
    }},
    { name = "SKILLS 2", items = {
        {name="Long Range Drv", off=0x25, s=2, l=1, max=1}, {name="Chip Shot Ctrl", off=0x28, s=2, l=1, max=1},
        {name="Long Range Sht", off=0x29, s=2, l=1, max=1}, {name="Knuckle Shot",   off=0x25, s=3, l=1, max=1},
        {name="Dipping Shot",   off=0x28, s=4, l=1, max=1}, {name="Rising Shots",   off=0x28, s=5, l=1, max=1},
        {name="Acrobatic Fin.", off=0x25, s=4, l=1, max=1}, {name="Heel Trick",     off=0x25, s=5, l=1, max=1},
        {name="First-time Sht", off=0x25, s=6, l=1, max=1}, {name="One-touch Pass", off=0x25, s=7, l=1, max=1}
    }},
    { name = "SKILLS 3", items = {
        {name="Through Pass",   off=0x29, s=3, l=1, max=1}, {name="Weighted Pass",  off=0x26, s=0, l=1, max=1},
        {name="Pinpoint Cross", off=0x26, s=1, l=1, max=1}, {name="Outside Curler", off=0x26, s=2, l=1, max=1},
        {name="Rabona",         off=0x26, s=3, l=1, max=1}, {name="No Look Pass",   off=0x27, s=7, l=1, max=1},
        {name="Low Loft Pass",  off=0x26, s=4, l=1, max=1}, {name="Penalty Spec.",  off=0x28, s=0, l=1, max=1},
        {name="Gamesmanship",   off=0x27, s=0, l=1, max=1}, {name="Man Marking",    off=0x27, s=1, l=1, max=1}
    }},
    { name = "SKILLS 4", items = {
        {name="Track Back",     off=0x27, s=2, l=1, max=1}, {name="Interception",   off=0x28, s=7, l=1, max=1},
        {name="Acrobatic Clear",off=0x27, s=3, l=1, max=1}, {name="Captaincy",      off=0x27, s=4, l=1, max=1},
        {name="Super-Sub",      off=0x27, s=5, l=1, max=1}, {name="Fighting Spirit",off=0x27, s=6, l=1, max=1},
        {name="GK Low Punt",    off=0x26, s=5, l=1, max=1}, {name="GK High Punt",   off=0x28, s=6, l=1, max=1},
        {name="Long Throw",     off=0x26, s=6, l=1, max=1}, {name="GK Long Throw",  off=0x26, s=7, l=1, max=1},
        {name="GK Penalty Sav", off=0x28, s=1, l=1, max=1}
    }},
    { name = "COM PLAYING STYLES", items = {
        {name="Trickster",     off=0x1B, s=7, l=1, max=1}, {name="Mazing Run",    off=0x1F, s=7, l=1, max=1},
        {name="Speed Bullet",  off=0x23, s=6, l=1, max=1}, {name="Incisive Run",  off=0x23, s=7, l=1, max=1},
        {name="Long Ball Exp.",off=0x24, s=0, l=1, max=1}, {name="Early Cross",   off=0x24, s=1, l=1, max=1},
        {name="Long Ranger",   off=0x24, s=2, l=1, max=1}
    }},
    { name = "PROFILE & IDENTITY", items = {
        {name="Age",           off=0x1C, s=0, l=6, max=63, min=15},
        {name="Height (cm)",   off=0x00, s=0, l=8, max=255, min=140},
        {name="Weight (kg)",   off=0x01, s=0, l=8, max=255, min=40},
        {name="Strong Foot",   off=0x03, s=7, l=1, max=1, is_foot=true},
        {name="Playing Style", off=0x1D, s=3, l=5, max=21, is_style=true}
    }}
}

local cur_page, cur_idx = 1, 1

local function get_stat(base, s)
    local data = memory.read(base + s.off, 4)
    if not data then return 0 end
    return math.floor(memory.unpack("u32", data) / (2^s.s)) % (2^s.l)
end

local function set_stat(base, s, val)
    local data = memory.read(base + s.off, 4)
    if not data then return end
    local cur = memory.unpack("u32", data)
    local low, high = 2^s.s, 2^(s.s + s.l)
    local final = (cur % low) + (math.floor(cur / high) * high) + ((val % (2^s.l)) * low)
    memory.write(base + s.off, memory.pack("u32", final))
end

function m.key_down(ctx, vkey)
    if data_addr then
        local p_base = memory.unpack("u64", memory.read(data_addr, 8))
        if p_base and p_base > 0 then
            if vkey == KEY_PAGEDOWN then
                cur_idx = cur_idx + 1
                if cur_idx > #pages[cur_page].items then cur_page = (cur_page % #pages) + 1; cur_idx = 1 end
            elseif vkey == KEY_PAGEUP then
                cur_idx = cur_idx - 1
                if cur_idx < 1 then cur_page = cur_page - 1; if cur_page < 1 then cur_page = #pages end; cur_idx = #pages[cur_page].items end
            elseif vkey == KEY_HOME or vkey == KEY_END then
                local s = pages[cur_page].items[cur_idx]
                local val = get_stat(p_base, s)
                if vkey == KEY_HOME then val = math.min(s.max, val + 1) else val = math.max(s.min or 0, val - 1) end
                set_stat(p_base, s, val)
            end
        end
    end
end

function m.overlay_on(ctx)
    local ui = ""
    local header = "JamesHoward333 Stat Editor v27.0\n" .. string.rep("-", 40)
    
    if data_addr then
        local p_base = memory.unpack("u64", memory.read(data_addr, 8))
        if p_base and p_base > 0 then
            local p = pages[cur_page]
            ui = string.format("PAGE %d/%d: %s\n---------------------------", cur_page, #pages, p.name)
            for i, s in ipairs(p.items) do
                local val = get_stat(p_base, s)
                local display = tostring(val + (s.d or 0))
                if s.is_style then display = p_style_names[val] or val
                elseif s.is_foot then display = foot_names[val] or val end
                ui = ui .. string.format("\n%s %-15s : %-12s %s", (i==cur_idx and ">>" or "  "), s.name, display, (i==cur_idx and "<<" or "  "))
            end
        else 
            ui = "\nWAITING FOR PLAYER...\n\n- Hover over a player in Game Plan\n- OR view Profile in Edit Menu\n\nCONTROLS:\n- [Page Down/Up]: Change Categories\n- [Home / End]  : Increase/Decrease Value"
        end
    end
    return header .. "\n" .. ui
end

function m.init(ctx)
    hook_addr = memory.search_process(aob_v1) or memory.search_process(aob_v2)
    if not hook_addr then return end
    cave_addr = memory.allocate_codecave(128)
    data_addr = cave_addr + 0x30
    local stolen = memory.read(hook_addr, 10)
    local cave_code = "\x48\x89\x05" .. memory.pack("i32", 0x30-7) .. stolen .. "\xFF\x25\x00\x00\x00\x00" .. memory.pack("u64", hook_addr + 14)
    memory.write(cave_addr, cave_code)
    memory.write(hook_addr, "\xFF\x25\x00\x00\x00\x00" .. memory.pack("u64", cave_addr) .. "\xC3")
    ctx.register("key_down", m.key_down); ctx.register("overlay_on", m.overlay_on)
end
return m