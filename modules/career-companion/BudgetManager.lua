local m = {}
m.version = "1.0"
m.author = "JamesHoward333"

-- Module metadata
local CATEGORY = "💰 CAREER: Companion"
local MODULE_NAME = "Budget Manager"

local KEY_PAGEUP   = 0x21
local KEY_PAGEDOWN = 0x22
local KEY_HOME     = 0x24
local KEY_END      = 0x23

local base_step = 5000
local max_limit = 1000000000

-- Memory offsets for budget values, got from cheat-table
local OFFSET_TRANSFER_BUDGET = 0x016ECBF4
local OFFSET_SALARY_BUDGET = 0x016ECC08

-- Variable to hold real time (seconds) instead of FPS
local press_start_time = 0

local hook_addr, cave_addr, data_addr = nil, nil, nil

-- Original game code bytes to search for and restore in the code cave
local orig_bytes = "\x8B\x87\xF4\xCB\x6E\x01\x89\x45\xC4\x48\x8D\x55\xC4\x48\x8D\x4D\xD0"

-- Assembly instruction: mov [rip+0x29], rdi
-- Saves the RDI register (team budget pointer) to data_addr for later access
local ASM_SAVE_RDI = "\x48\x89\x3D\x29\x00\x00\x00"

-- Assembly instruction: jmp [rip+0]
-- Absolute indirect jump back to original game code after hook execution
local ASM_JMP_ABS = "\xFF\x25\x00\x00\x00\x00"

-- Assembly instruction: jmp [rip+0] + 64-bit address
-- Used to redirect game execution to our code cave
local ASM_HOOK_JMP = "\xFF\x25\x00\x00\x00\x00"

-- NOP padding to fill remaining bytes after hook jump
local ASM_NOP_PADDING = "\x90\x90\x90"

-- For some reason the salary value needs to be adjusted by -29 757 300
-- Since the calculations are done multiplied by 100, it is recomended to first substract this value before continuing.
-- This value is constant, so it is safe to use it as a base value. 
-- More investigation is needed, maybe this value is adjusted per team.
local BASE_SALARY_ADJUST = -297573 -- this is the value multipied by 10 later

local function format_money(val, is_salary)
    if val == nil then return "N/A" end
    local display_val = val
    if is_salary then
        display_val = display_val + BASE_SALARY_ADJUST
    end

    display_val = display_val * 100
    local formatted = tostring(display_val)
    while true do
        formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", '%1.%2')
        if (k==0) then break end
    end
    return formatted .. " EUR"
end

local function adjust_budget(rdi_val, offset, vkey_increase, vkey_decrease, step)
    local addr = rdi_val + offset
    local val = memory.unpack("u32", memory.read(addr, 4))
    if vkey_increase then
        val = math.min(max_limit, val + step)
    else
        val = math.max(0, val - step)
    end
    memory.write(addr, memory.pack("u32", val))
end

function m.key_down(ctx, vkey)
    if data_addr then
        local r_data = memory.read(data_addr, 8)
        if r_data and #r_data == 8 then
            local rdi_val = memory.unpack("u64", r_data)
            if rdi_val and rdi_val > 0 then

                -- Record the time when the key is FIRST pressed
                if press_start_time == 0 then
                    press_start_time = os.clock()
                end

                -- Find the DURATION the key has been held (in seconds)
                local held_seconds = os.clock() - press_start_time

                local multiplier = 1

                -- PERFECT GEARS RECALCULATED EVERY 3 SECONDS
                if held_seconds > 21.0 then
                    multiplier = 3000
                elseif held_seconds > 14.0 then
                    multiplier = 1200
                elseif held_seconds > 12.0 then
                    multiplier = 500
                elseif held_seconds > 10.0 then
                    multiplier = 200
                elseif held_seconds > 7.0 then
                    multiplier = 80
                elseif held_seconds > 6.0 then
                    multiplier = 30
                elseif held_seconds > 3.0 then
                    multiplier = 10
                end

                local step = base_step * multiplier

                if vkey == KEY_PAGEUP or vkey == KEY_PAGEDOWN then
                    adjust_budget(rdi_val, OFFSET_TRANSFER_BUDGET, vkey == KEY_PAGEUP, vkey == KEY_PAGEDOWN, step)
                end

                if vkey == KEY_HOME or vkey == KEY_END then
                    adjust_budget(rdi_val, OFFSET_SALARY_BUDGET, vkey == KEY_HOME, vkey == KEY_END, step)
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
    local t_val, s_val = nil, nil
    if data_addr then
        local r_data = memory.read(data_addr, 8)
        if r_data and #r_data == 8 then
            local rdi_val = memory.unpack("u64", r_data)
            if rdi_val and rdi_val > 0 then
                t_val = memory.unpack("u32", memory.read(rdi_val + OFFSET_TRANSFER_BUDGET, 4))
                s_val = memory.unpack("u32", memory.read(rdi_val + OFFSET_SALARY_BUDGET, 4))
            end
        end
    end

    local separator_fn = (ctx.ui_helpers and ctx.ui_helpers.separator) or function(len) return string.rep("-", len) end
    local header_sep = (ctx.ui_helpers and ctx.ui_helpers.separator) and ctx.ui_helpers.separator(70, "═") or string.rep("=", 30)

    local header_text = string.format("%s | %s v%s", CATEGORY, MODULE_NAME, m.version)
    if m.author then
        header_text = header_text .. " by " .. m.author
    end
    local header = string.format("%s\n%s", header_text, header_sep)

    local lines = {}
    table.insert(lines, string.format("Transfer Budget: %s", format_money(t_val)))
    table.insert(lines, string.format("Salary Budget:   %s", format_money(s_val, true)))
    table.insert(lines, separator_fn(70))
    table.insert(lines, "")
    table.insert(lines, "Controls: [SPACE] Toggle overlay | [Page Up/Down] +/- Transfer | [Home/End] +/- Salary")

    return string.format("%s\n%s", header, table.concat(lines, "\n"))
end

function m.init(ctx)
    -- Find the location of original game code in memory
    hook_addr = memory.search_process(orig_bytes)
    if not hook_addr then return end

    -- Allocate 128 bytes for our code cave
    cave_addr = memory.allocate_codecave(128)

    -- Reserve space at offset 0x30 (48 bytes) to store the RDI register value
    data_addr = cave_addr + 0x30

    -- Calculate return address (original code location + 17 bytes we're replacing)
    local ret_addr = hook_addr + 17

    -- Build code cave: [Save RDI] + [Original Instructions] + [Jump Back]
    local cave_code = ASM_SAVE_RDI .. orig_bytes .. ASM_JMP_ABS .. memory.pack("u64", ret_addr)

    -- Write our code cave to allocated memory
    memory.write(cave_addr, cave_code)

    -- Overwrite original game code with jump to our cave + NOP padding
    memory.write(hook_addr, ASM_HOOK_JMP .. memory.pack("u64", cave_addr) .. ASM_NOP_PADDING)

    -- Register event handlers
    ctx.register("key_down", m.key_down)
    ctx.register("key_up", m.key_up)
    ctx.register("overlay_on", m.overlay_on)
end

return m
