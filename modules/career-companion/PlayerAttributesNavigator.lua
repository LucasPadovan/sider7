-- Player Attributes Navigator for PES 2021
-- Navigate through attributes with PgUp/PgDn, modify with Home/End
-- Lua 5.1 Compatible

local m = {}

-- Key definitions
local KEY_PAGEUP   = 0x21  -- Navigate to previous attribute
local KEY_PAGEDOWN = 0x22  -- Navigate to next attribute
local KEY_HOME     = 0x24  -- Increase current attribute
local KEY_END      = 0x23  -- Decrease current attribute

-- Complete attribute map with memory offsets and bit positions
-- All attributes are 7-bit values (0-127) unless otherwise noted
local ATTRIBUTE_MAP = {
    {id = "height",              name = "Height",              offset = 0x00, bit_start = 0, bit_length = 8, max = 255},
    {id = "weight",              name = "Weight",              offset = 0x01, bit_start = 0, bit_length = 8, max = 255},
    {id = "offensive_awareness", name = "Offensive Awareness", offset = 0x03, bit_start = 0, bit_length = 7, max = 127},
    {id = "speed",               name = "Speed",               offset = 0x04, bit_start = 1, bit_length = 7, max = 127},
    {id = "dribbling",           name = "Dribbling",           offset = 0x05, bit_start = 6, bit_length = 7, max = 127},
    {id = "ball_control",        name = "Ball Control",        offset = 0x06, bit_start = 5, bit_length = 7, max = 127},
    {id = "tight_possession",    name = "Tight Possession",    offset = 0x08, bit_start = 0, bit_length = 7, max = 127},
    {id = "finishing",           name = "Finishing",           offset = 0x08, bit_start = 7, bit_length = 7, max = 127},
    {id = "low_pass",            name = "Low Pass",            offset = 0x09, bit_start = 6, bit_length = 7, max = 127},
    {id = "lofted_pass",         name = "Lofted Pass",         offset = 0x0A, bit_start = 5, bit_length = 7, max = 127},
    {id = "heading",             name = "Heading",             offset = 0x0C, bit_start = 0, bit_length = 7, max = 127},
    {id = "defensive_awareness", name = "Defensive Awareness", offset = 0x0D, bit_start = 1, bit_length = 7, max = 127},
    {id = "ball_winning",        name = "Ball Winning",        offset = 0x0E, bit_start = 2, bit_length = 7, max = 127},
    {id = "kicking_power",       name = "Kicking Power",       offset = 0x0F, bit_start = 3, bit_length = 7, max = 127},
    {id = "acceleration",        name = "Acceleration",        offset = 0x11, bit_start = 5, bit_length = 7, max = 127},
    {id = "body_control",        name = "Body Control",        offset = 0x12, bit_start = 6, bit_length = 7, max = 127},
    {id = "physical_contact",    name = "Physical Contact",    offset = 0x13, bit_start = 7, bit_length = 7, max = 127},
    {id = "jump",                name = "Jump",                offset = 0x14, bit_start = 0, bit_length = 7, max = 127},
    {id = "stamina",             name = "Stamina",             offset = 0x16, bit_start = 2, bit_length = 7, max = 127},
}

local base_step = 1
local press_start_time = 0
local current_index = 1  -- Currently selected attribute index (1-based)

local hook_addr, cave_addr, data_addr = nil, nil, nil

-- Assembly instruction: cmp eax, 2; jne skip; mov [rip+0x24], rdx
-- Only saves the player pointer if EAX is 2 (filter for player data access)
local ASM_SAVE_RDX_SAFE = "\x83\xF8\x02\x75\x07\x48\x89\x15\x24\x00\x00\x00"

-- Assembly instruction: jmp [rip+0]
-- Absolute indirect jump back to original game code after hook execution
local ASM_JMP_ABS = "\xFF\x25\x00\x00\x00\x00"

-- Assembly instruction: jmp [rip+0] + 64-bit address
-- Used to redirect game execution to our code cave
local ASM_HOOK_JMP = "\xFF\x25\x00\x00\x00\x00"

-- Lua 5.1 compatible bit operations
local function extract_bits(value, start_bit, num_bits)
    return math.floor(value / (2^start_bit)) % (2^num_bits)
end

local function replace_bits(original, new_value, start_bit, num_bits)
    local current = extract_bits(original, start_bit, num_bits)
    local cleared = original - (current * (2^start_bit))
    local clamped = new_value % (2^num_bits)
    return cleared + (clamped * (2^start_bit))
end

-- Read attribute value from memory
local function read_attribute(player_addr, attr_def)
    if not player_addr or player_addr == 0 then return 0 end

    local addr = player_addr + attr_def.offset
    local bytes_needed = math.ceil((attr_def.bit_start + attr_def.bit_length) / 8)

    if bytes_needed == 1 then
        local byte_val = memory.unpack("u8", memory.read(addr, 1))
        return extract_bits(byte_val, attr_def.bit_start, attr_def.bit_length)
    else
        local word_val = memory.unpack("u16", memory.read(addr, 2))
        return extract_bits(word_val, attr_def.bit_start, attr_def.bit_length)
    end
end

-- Write attribute value to memory
local function write_attribute(player_addr, attr_def, new_value)
    if not player_addr or player_addr == 0 then return end

    local addr = player_addr + attr_def.offset
    local clamped_value = math.max(0, math.min(attr_def.max, new_value))
    local bytes_needed = math.ceil((attr_def.bit_start + attr_def.bit_length) / 8)

    if bytes_needed == 1 then
        local byte_val = memory.unpack("u8", memory.read(addr, 1))
        byte_val = replace_bits(byte_val, clamped_value, attr_def.bit_start, attr_def.bit_length)
        memory.write(addr, memory.pack("u8", byte_val))
    else
        local word_val = memory.unpack("u16", memory.read(addr, 2))
        word_val = replace_bits(word_val, clamped_value, attr_def.bit_start, attr_def.bit_length)
        memory.write(addr, memory.pack("u16", word_val))
    end
end

function m.key_down(ctx, vkey)
    if data_addr then
        local r_data = memory.read(data_addr, 8)
        if r_data and #r_data == 8 then
            local player_addr = memory.unpack("u64", r_data)
            if player_addr and player_addr > 0 then

                -- Navigate through attributes with PgUp/PgDn
                if vkey == KEY_PAGEUP then
                    current_index = current_index - 1
                    if current_index < 1 then
                        current_index = #ATTRIBUTE_MAP
                    end
                    press_start_time = 0  -- Reset timer on navigation
                    return
                elseif vkey == KEY_PAGEDOWN then
                    current_index = current_index + 1
                    if current_index > #ATTRIBUTE_MAP then
                        current_index = 1
                    end
                    press_start_time = 0  -- Reset timer on navigation
                    return
                end

                -- Modify current attribute with Home/End
                if vkey == KEY_HOME or vkey == KEY_END then
                    local attr_def = ATTRIBUTE_MAP[current_index]

                    if press_start_time == 0 then
                        press_start_time = os.clock()
                    end

                    local held_seconds = os.clock() - press_start_time
                    local multiplier = 1

                    if held_seconds > 5.0 then
                        multiplier = 10
                    elseif held_seconds > 3.0 then
                        multiplier = 5
                    elseif held_seconds > 1.0 then
                        multiplier = 2
                    end

                    local step = base_step * multiplier
                    local current_val = read_attribute(player_addr, attr_def)
                    local new_val = current_val

                    if vkey == KEY_HOME then
                        new_val = math.min(attr_def.max, current_val + step)
                    else
                        new_val = math.max(0, current_val - step)
                    end

                    write_attribute(player_addr, attr_def, new_val)
                end
            end
        end
    end
end

function m.key_up(ctx, vkey)
    -- Reset timer when modification key is released
    if vkey == KEY_HOME or vkey == KEY_END then
        press_start_time = 0
    end
end

function m.overlay_on(ctx)
    local attr_values = {}

    if data_addr then
        local r_data = memory.read(data_addr, 8)
        if r_data and #r_data == 8 then
            local player_addr = memory.unpack("u64", r_data)
            if player_addr and player_addr > 0 then
                -- Read all attribute values
                for i, attr_def in ipairs(ATTRIBUTE_MAP) do
                    attr_values[i] = read_attribute(player_addr, attr_def)
                end
            end
        end
    end

    local display = "Player Attributes Navigator\n"
    display = display .. "============================\n\n"

    -- Show all attributes with current selection highlighted
    for i, attr_def in ipairs(ATTRIBUTE_MAP) do
        local value = attr_values[i] or 0
        local marker = (i == current_index) and " <--" or ""
        display = display .. string.format("%-22s: %3d / %3d%s\n",
            attr_def.name, value, attr_def.max, marker)
    end

    display = display .. "\n"
    display = display .. "Controls:\n"
    display = display .. "[Page Up/Down] : Navigate attributes\n"
    display = display .. "[Home/End]     : Increase/Decrease value\n"

    return display
end

function m.init(ctx)
    -- Pattern 1: Main player data access
    local PLAYER_AOB_1 = '\xCB\xB8\x02\x00\x00\x00\x0F\x1F\x40\x00\x66\x0F\x1F\x84\x00\x00\x00\x00\x00\x0F\x10\x02\x0F\x11\x01'
    local INJECT_OFFSET_1 = 0x13  -- Offset from pattern start to injection point

    -- Find the location of original game code in memory
    local addr1 = memory.search_process(PLAYER_AOB_1)
    if not addr1 then return end
    
    hook_addr = addr1 + INJECT_OFFSET_1

    -- Original instructions at this point (14 bytes):
    -- 0F 10 02       - movups xmm0,[rdx]
    -- 0F 11 01       - movups [rcx],xmm0
    -- 0F 10 4A 10    - movups xmm1,[rdx+10]
    -- 0F 11 49 10    - movups [rcx+10],xmm1
    local orig_bytes_14 = "\x0F\x10\x02\x0F\x11\x01\x0F\x10\x4A\x10\x0F\x11\x49\x10"

    -- Allocate 128 bytes for our code cave
    cave_addr = memory.allocate_codecave(128)

    -- Reserve space at offset 0x30 (48 bytes) to store the RDX register value
    data_addr = cave_addr + 0x30

    -- Calculate return address (original code location + 14 bytes we're replacing)
    local ret_addr = hook_addr + 14

    -- Build code cave: [Check EAX] + [Save RDX] + [Original Instructions] + [Jump Back]
    local cave_code = ASM_SAVE_RDX_SAFE .. orig_bytes_14 .. ASM_JMP_ABS .. memory.pack("u64", ret_addr)

    -- Write our code cave to allocated memory
    memory.write(cave_addr, cave_code)

    -- Overwrite original game code with jump to our cave
    memory.write(hook_addr, ASM_HOOK_JMP .. memory.pack("u64", cave_addr))

    -- Register event handlers
    ctx.register("key_down", m.key_down)
    ctx.register("key_up", m.key_up)
    ctx.register("overlay_on", m.overlay_on)
end

return m

