local m = {}

local KEY_PAGEUP   = 0x21
local KEY_PAGEDOWN = 0x22

local base_step = 1
local min_value = 0
local max_value = 127  -- 7-bit value maximum

-- Memory offset for Heading attribute (from ptrPlayer base)
local OFFSET_HEADING = 0x0C

-- Bit manipulation constants for Heading (7 bits starting at bit 0)
local BIT_START = 0
local BIT_MASK = 0x7F  -- 0111 1111 (7 bits)

-- Variable to hold real time (seconds) instead of FPS
local press_start_time = 0
local last_logged_id = 0
local last_logged_addr = 0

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

-- NOP padding to fill remaining bytes after hook jump
local ASM_NOP_PADDING = ""  -- Not needed as we replace exactly 14 bytes

local function read_heading_value(player_addr)
    if not player_addr or player_addr == 0 then return 0 end

    local addr = player_addr + OFFSET_HEADING
    local byte_val = memory.unpack("u8", memory.read(addr, 1))

    -- Extract 7 bits starting from bit 0
    local heading = bit.band(bit.rshift(byte_val, BIT_START), BIT_MASK)
    return heading
end

local function write_heading_value(player_addr, new_value)
    if not player_addr or player_addr == 0 then return end

    local addr = player_addr + OFFSET_HEADING
    local byte_val = memory.unpack("u8", memory.read(addr, 1))

    -- Clear the 7 bits for heading (bits 0-6)
    byte_val = bit.band(byte_val, bit.bnot(BIT_MASK))

    -- Set the new value (ensure it's within 7 bits)
    local clamped_value = math.max(min_value, math.min(max_value, new_value))
    byte_val = bit.bor(byte_val, bit.band(clamped_value, BIT_MASK))

    memory.write(addr, memory.pack("u8", byte_val))
end

function m.key_down(ctx, vkey)
    if data_addr then
        local r_data = memory.read(data_addr, 8)
        if r_data and #r_data == 8 then
            local player_addr = memory.unpack("u64", r_data)
            if player_addr and player_addr > 0 then

                -- Record the time when the key is FIRST pressed
                if press_start_time == 0 then
                    press_start_time = os.clock()
                end

                -- Find the DURATION the key has been held (in seconds)
                local held_seconds = os.clock() - press_start_time

                local multiplier = 1

                -- Accelerating multiplier based on hold duration
                if held_seconds > 5.0 then
                    multiplier = 10
                elseif held_seconds > 3.0 then
                    multiplier = 5
                elseif held_seconds > 1.0 then
                    multiplier = 2
                end

                local step = base_step * multiplier

                if vkey == KEY_PAGEUP or vkey == KEY_PAGEDOWN then
                    local current_val = read_heading_value(player_addr)
                    local new_val = current_val

                    if vkey == KEY_PAGEUP then
                        new_val = math.min(max_value, current_val + step)
                    else
                        new_val = math.max(min_value, current_val - step)
                    end

                    write_heading_value(player_addr, new_val)
                end
            end
        end
    end
end

function m.key_up(ctx, vkey)
    -- Timer resets when key is released
    press_start_time = 0
end

function m.overlay_on(ctx)
    local heading_val = 0
    local player_id = 0
    local player_addr = 0
    local raw_hex = "N/A"

    if data_addr then
        local r_data = memory.read(data_addr, 8)
        if r_data and #r_data == 8 then
            player_addr = memory.unpack("u64", r_data)
            if player_addr and player_addr > 0 then
                heading_val = read_heading_value(player_addr)
                
                -- Read Player ID for debugging (offset 0x30)
                local id_bytes = memory.read(player_addr + 0x30, 4)
                if id_bytes then
                    player_id = memory.unpack("u32", id_bytes)
                end

                -- Read Hex value at Heading offset for debugging
                local hex_bytes = memory.read(player_addr + OFFSET_HEADING, 1)
                if hex_bytes then
                    raw_hex = string.format("0x%02X", memory.unpack("u8", hex_bytes))
                end

                -- Log debug info to sider.log if player changed
                if player_addr ~= last_logged_addr or player_id ~= last_logged_id then
                    log(string.format("[PlayerHeadingSetter] SELECTED PLAYER: Addr=%s, ID=%s, Hex=%s", 
                        tostring(player_addr), tostring(player_id), tostring(raw_hex)))
                    last_logged_addr = player_addr
                    last_logged_id = player_id
                end
            end
        end
    end

    local display = string.format(
        "Player Heading Modifier\n" ..
        "----------------------\n" ..
        "Heading: %d / %d\n\n" ..
        "[Page Up/Down] : +/- Heading\n\n" ..
        "DEBUG INFO:\n" ..
        "Addr: %s\n" ..
        "ID  : %s\n" ..
        "Hex : %s",
        heading_val, max_value,
        tostring(player_addr), tostring(player_id), tostring(raw_hex)
    )
    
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

