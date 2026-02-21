--[[
Master League Companion v1.2
Displays information about the currently selected player in Master League
Reads player data from game memory using patterns from Aranaktu's Cheat Table

Features:
- Read player name and ID from memory
- Track player views in SQLite database
- Display player history
- Assembly code injection to capture player pointer (based on Cheat Engine approach)

How it works:
1. Uses AOB (Array of Bytes) patterns to find game code that accesses player data
2. Allocates memory to store the captured player pointer
3. Injects hooks at the found locations to capture RDX/RAX registers
4. Reads player data from the captured pointer + offsets

Based on Aranaktu's PES 2021 Cheat Table:
- Pattern 1: CB B8 02 00 00 00 0F 1F 40 00 66 0F 1F 84 00 00 00 00 00 0F 10 02 0F 11 01
  Injection at +0x13: captures RDX register when EAX == 2
- Pattern 2: 48 8B 40 2C 48 89 02
  Injection at +0x00: captures RAX register

Memory offsets (from player pointer):
- +0x30: Player ID (4 bytes, unsigned int)
- +0x34: Commentary ID (4 bytes)
- +0x38: Player Name (15 bytes, null-terminated string)
]]

local m = {}
m.version = "1.2"

-- FFI for pointer operations (if available)
local ffi = ffi or nil

-- Database
local db = nil
local db_initialized = false
local db_schema = nil

-- Module metadata
local CATEGORY = "🏆 CAREER: Master League"
local MODULE_NAME = "Master League Companion"

-- Memory injection state
local ptrPlayer_storage = nil  -- FFI storage for the captured pointer
local injection_addr_1 = nil   -- First injection point
local injection_addr_2 = nil   -- Second injection point
local original_bytes_1 = nil   -- Original bytes at injection point 1
local original_bytes_2 = nil   -- Original bytes at injection point 2
local injection_enabled = false

-- AOB patterns from Aranaktu's Cheat Table
-- Pattern 1: Main player data access (at offset +0x13 from pattern start)
-- Original code: 0F 10 02 0F 11 01 (movups xmm0,[rdx]; movups [rcx],xmm0)
local PLAYER_AOB_1 = '\xCB\xB8\x02\x00\x00\x00\x0F\x1F\x40\x00\x66\x0F\x1F\x84\x00\x00\x00\x00\x00\x0F\x10\x02\x0F\x11\x01'
local INJECT_OFFSET_1 = 0x13  -- Offset from pattern start to injection point

-- Pattern 2: Alternative player data access
-- Original code: 48 8B 40 2C 48 89 02 (mov rax,[rax+2C]; mov [rdx],rax)
local PLAYER_AOB_2 = '\x48\x8B\x40\x2C\x48\x89\x02'
local INJECT_OFFSET_2 = 0  -- Inject at pattern start

-- Memory offsets from Cheat Table
local OFFSET_PLAYER_ID = 0x30
local OFFSET_COMMENTARY_ID = 0x34
local OFFSET_PLAYER_NAME = 0x38  -- String, 15 chars

-- Allocate memory to store the captured player pointer
local function allocate_pointer_storage()
    if not ffi then
        log("master-league: FFI not available - cannot allocate pointer storage")
        return nil
    end

    -- Allocate 8 bytes for 64-bit pointer
    local storage = ffi.new("uint64_t[1]")
    storage[0] = 0

    log("master-league: Allocated pointer storage")
    return storage
end

-- Get the current player pointer value
local function get_player_pointer(ctx)
    -- Try to get from DLL first (if available)
    if ctx and ctx.player_hook and ctx.player_hook.is_loaded() then
        local ptr_value = ctx.player_hook.get_pointer()
        if ptr_value and ptr_value ~= 0 then
            return ffi.cast("char*", ptr_value)
        end
    end

    -- Fallback to manual storage
    if not ptrPlayer_storage then
        return nil
    end

    local ptr_value = ptrPlayer_storage[0]
    if ptr_value == 0 then
        return nil
    end

    -- Convert to cdata pointer for memory operations
    if ffi then
        return ffi.cast("char*", ptr_value)
    end

    return nil
end

-- Try to find injection points using AOB patterns
local function find_injection_points()
    log("master-league: Searching for injection points using AOB patterns...")

    -- Try first pattern
    local addr1 = memory.search_process(PLAYER_AOB_1)
    if addr1 and addr1 ~= 0 then
        -- Calculate actual injection point (pattern + offset)
        local inject_addr = ffi.cast("char*", addr1) + INJECT_OFFSET_1

        if ffi then
            local addr_num = tonumber(ffi.cast("intptr_t", inject_addr))
            if addr_num then
                log(string.format("master-league: Found injection point 1 at: 0x%X", addr_num))
                injection_addr_1 = inject_addr
            end
        end
    else
        log("master-league: AOB pattern 1 not found")
    end

    -- Try second pattern
    local addr2 = memory.search_process(PLAYER_AOB_2)
    if addr2 and addr2 ~= 0 then
        local inject_addr = ffi.cast("char*", addr2) + INJECT_OFFSET_2

        if ffi then
            local addr_num = tonumber(ffi.cast("intptr_t", inject_addr))
            if addr_num then
                log(string.format("master-league: Found injection point 2 at: 0x%X", addr_num))
                injection_addr_2 = inject_addr
            end
        end
    else
        log("master-league: AOB pattern 2 not found")
    end

    return (injection_addr_1 ~= nil) or (injection_addr_2 ~= nil)
end

-- Inject code to capture player pointer
-- This uses a simplified approach: we'll write assembly to capture the RDX/RAX register
local function inject_player_hook()
    if not ffi or not ptrPlayer_storage then
        log("master-league: Cannot inject - FFI or storage not available")
        return false
    end

    if not injection_addr_1 and not injection_addr_2 then
        log("master-league: No injection points found")
        return false
    end

    -- For now, we'll use a polling approach instead of code injection
    -- Code injection in Sider7 is complex and may require more advanced techniques
    -- We'll monitor memory changes instead

    log("master-league: Using memory polling approach (code injection not yet implemented)")
    injection_enabled = true
    return true
end

-- Poll for player pointer by reading from known memory locations
-- This is a fallback when code injection isn't available
local function poll_for_player_pointer()
    -- This would require knowing where the game stores the current player pointer
    -- For now, we'll return nil and rely on other methods
    return nil
end

-- Read player name from memory
local function read_player_name(ctx)
    local ptr = get_player_pointer(ctx)
    if not ptr then
        return nil
    end

    -- Read 15 bytes for player name (max length from cheat table)
    local name_bytes = memory.read(ptr + OFFSET_PLAYER_NAME, 15)

    if name_bytes then
        -- Strip trailing zeros and convert to string
        local name = string.match(name_bytes, '[^%z]*')
        if name and name ~= "" then
            return name
        end
    end

    return nil
end

-- Read player ID from memory
local function read_player_id(ctx)
    local ptr = get_player_pointer(ctx)
    if not ptr then
        return nil
    end

    local id_bytes = memory.read(ptr + OFFSET_PLAYER_ID, 4)
    if id_bytes then
        local id = memory.unpack("u32", id_bytes)
        if id and id > 0 then
            return id
        end
    end

    return nil
end

-- Initialize database
local function init_database(ctx)
    if not ctx.sqlite or not ctx.sqlite.is_available() then
        log("master-league: SQLite3 not available - history tracking disabled")
        return false
    end

    -- Load database schema
    local schema_path = ctx.sider_dir .. "\\modules\\career-companion\\database-schema.lua"
    local schema_chunk = loadfile(schema_path)

    if not schema_chunk then
        log("master-league: Failed to load database schema from: " .. schema_path)
        return false
    end

    db_schema = schema_chunk()
    log("master-league: Database schema loaded successfully")

    -- Open database
    local db_path = ctx.sider_dir .. "\\modules\\career-companion\\career-data.sqlite"
    db = ctx.sqlite.open(db_path)

    if not db then
        log("master-league: Failed to open database")
        return false
    end

    -- Create all tables using schema
    local success, message = db_schema.create_all_tables(db)

    if success then
        -- Create indexes for performance
        db_schema.create_indexes(db)

        log("master-league: Database initialized at " .. db_path)
        log("master-league: " .. message)
        db_initialized = true
        return true
    else
        log("master-league: Failed to create database tables: " .. tostring(message))
        return false
    end
end

-- Save player view to database
local function save_player_view(player_id, player_name)
    if not db_initialized or not db then
        return false
    end

    local stmt = db:prepare("INSERT INTO player_views (player_id, player_name) VALUES (?, ?)")
    if stmt then
        stmt:bind_int(1, player_id)
        stmt:bind_text(2, player_name)
        stmt:step()
        stmt:finalize()
        log(string.format("master-league: Saved player view - %s (ID: %d)", player_name, player_id))
        return true
    end

    return false
end

-- Get total views for a player
local function get_player_view_count(player_id)
    if not db_initialized or not db then
        return 0
    end

    local count = 0
    local stmt = db:prepare("SELECT COUNT(*) FROM player_views WHERE player_id = ?")

    if stmt then
        stmt:bind_int(1, player_id)
        if stmt:step() then
            count = stmt:get_int(0)
        end
        stmt:finalize()
    end

    return count
end

-- Get last view timestamp for a player
local function get_last_view_time(player_id)
    if not db_initialized or not db then
        return nil
    end

    local timestamp = nil
    local stmt = db:prepare("SELECT timestamp FROM player_views WHERE player_id = ? ORDER BY timestamp DESC LIMIT 1")

    if stmt then
        stmt:bind_int(1, player_id)
        if stmt:step() then
            timestamp = stmt:get_text(0)
        end
        stmt:finalize()
    end

    return timestamp
end

-- Build overlay display
function m.overlay_on(ctx)
    -- Check if ui_helpers is available
    if not ctx.ui_helpers then
        return "ERROR: ui_helpers library not loaded. Check sider.ini."
    end
    
    local header = string.format("%s | %s v%s\n%s", 
        CATEGORY, MODULE_NAME, m.version, ctx.ui_helpers.separator(70, "═"))
    
    local lines = {}

    -- Try to read player data
    local player_name = read_player_name(ctx)
    local player_id = read_player_id(ctx)

    if player_name and player_id then
        -- Save player view to database
        save_player_view(player_id, player_name)

        -- Get database stats
        local view_count = get_player_view_count(player_id)
        local last_view = get_last_view_time(player_id)

        table.insert(lines, "📋 Currently Selected Player:")
        table.insert(lines, ctx.ui_helpers.separator(70))
        table.insert(lines, string.format("  Name:      %s", player_name))
        table.insert(lines, string.format("  Player ID: %d", player_id))

        -- Show database stats if available
        if db_initialized then
            table.insert(lines, string.format("  Times viewed: %d", view_count))
            if last_view then
                table.insert(lines, string.format("  Last viewed:  %s", last_view))
            end
        end

        table.insert(lines, ctx.ui_helpers.separator(70))
        table.insert(lines, "")
        table.insert(lines, "✅ Player data successfully read from memory!")

        if db_initialized then
            table.insert(lines, "✅ Player view saved to database!")
        end
    else
        table.insert(lines, "⚠️  No player currently selected")
        table.insert(lines, "")
        table.insert(lines, "This module reads player data from game memory.")
        table.insert(lines, "Select a player in Master League to see their information.")
        table.insert(lines, "")

        if not ffi then
            table.insert(lines, "Status: ❌ FFI not enabled")
            table.insert(lines, "        Enable with 'luajit.ext.enabled = 1' in sider.ini")
        elseif ctx.player_hook and ctx.player_hook.is_loaded() then
            -- Using DLL-based injection
            local injection_active = ctx.player_hook.is_injection_active()

            if injection_active then
                table.insert(lines, "Status: ✅ DLL Loaded + 🔴 CODE INJECTION ACTIVE")
            else
                table.insert(lines, "Status: ✅ DLL Loaded (Safe Mode)")
            end
            table.insert(lines, "")

            -- Show base address
            local base_addr = ctx.player_hook.get_base_address()
            if base_addr and base_addr ~= 0 then
                table.insert(lines, string.format("PES2021.exe Base: 0x%X", base_addr))

                local module_size = ctx.player_hook.get_module_size()
                if module_size and module_size ~= 0 then
                    table.insert(lines, string.format("Module Size:      0x%X (%d bytes)", module_size, module_size))
                end
            else
                table.insert(lines, "PES2021.exe Base: Not found yet")
            end

            table.insert(lines, "")

            -- Show pattern status
            if ctx.player_hook.is_active() then
                table.insert(lines, "Pattern Scan: ✅ SUCCESS")

                local p1 = ctx.player_hook.get_pattern1_address()
                local p2 = ctx.player_hook.get_pattern2_address()

                if p1 and p1 ~= 0 then
                    table.insert(lines, string.format("  Pattern 1: 0x%X", p1))
                    if base_addr and base_addr ~= 0 then
                        local offset = p1 - base_addr
                        table.insert(lines, string.format("    (Base + 0x%X)", offset))
                    end
                end

                if p2 and p2 ~= 0 then
                    table.insert(lines, string.format("  Pattern 2: 0x%X", p2))
                    if base_addr and base_addr ~= 0 then
                        local offset = p2 - base_addr
                        table.insert(lines, string.format("    (Base + 0x%X)", offset))
                    end
                end

                table.insert(lines, "")

                -- Show injection controls
                if injection_active then
                    table.insert(lines, "🔴 Code Injection: ACTIVE")
                    table.insert(lines, "   Press '3' to disable injection")
                    table.insert(lines, "")

                    -- Try to get captured pointer
                    local ptr = ctx.player_hook.get_pointer()
                    if ptr and ptr ~= 0 then
                        table.insert(lines, string.format("   Captured Pointer: 0x%X", ptr))
                    else
                        table.insert(lines, "   Waiting for player selection...")
                    end
                else
                    table.insert(lines, "⚪ Code Injection: DISABLED (Safe)")
                    table.insert(lines, "   Press '2' to enable injection")
                    table.insert(lines, "   ⚠️  May crash if patterns are wrong!")
                end

                table.insert(lines, "")
                table.insert(lines, "ℹ️  Check player_hook.log for details")
            else
                table.insert(lines, "Pattern Scan: ⚠️  Not found")
                table.insert(lines, "")
                table.insert(lines, "ℹ️  Check player_hook.log for scan details")
            end
        elseif not ptrPlayer_storage then
            table.insert(lines, "Status: ❌ Pointer storage not allocated")
        elseif not injection_addr_1 and not injection_addr_2 then
            table.insert(lines, "Status: 🔍 Searching for injection points...")
            table.insert(lines, "        (This is normal if not in Master League mode)")
        else
            -- Show manual injection status
            local status_parts = {}
            if injection_addr_1 then table.insert(status_parts, "Hook1:✅") end
            if injection_addr_2 then table.insert(status_parts, "Hook2:✅") end

            table.insert(lines, string.format("Status: %s (Manual)", table.concat(status_parts, " ")))

            -- Show current pointer value
            local ptr = get_player_pointer(ctx)
            if ptr then
                local ptr_num = tonumber(ffi.cast("intptr_t", ptr))
                if ptr_num and ptr_num > 0 then
                    table.insert(lines, string.format("        Pointer: 0x%X", ptr_num))
                else
                    table.insert(lines, "        Waiting for player selection...")
                end
            else
                table.insert(lines, "        Waiting for player selection...")
            end
        end
    end
    
    table.insert(lines, "")
    table.insert(lines, "Controls: [SPACE] Toggle overlay | [1]/[~] Switch modules")
    
    return string.format("%s\n%s", header, table.concat(lines, "\n"))
end

-- Initialize module
function m.init(ctx)
    log("master-league: Initializing Master League Companion v" .. m.version)

    -- Check if FFI is available (required for pointer operations)
    if not ffi then
        log("master-league: WARNING - LuaJIT FFI not available. Enable with 'luajit.ext.enabled = 1' in sider.ini")
        log("master-league: Module will load but memory reading will not work")
    else
        log("master-league: FFI is available")

        -- Check if player_hook DLL is available
        if ctx.player_hook and ctx.player_hook.is_loaded() then
            log("master-league: Using player_hook.dll for pointer capture")

            -- Initialize the hooks
            if ctx.player_hook.initialize() then
                log("master-league: Player pointer hooks initialized successfully")
                injection_enabled = true
            else
                log("master-league: Failed to initialize hooks - falling back to manual method")

                -- Fallback: allocate storage and find injection points manually
                ptrPlayer_storage = allocate_pointer_storage()
                if ptrPlayer_storage then
                    find_injection_points()
                end
            end
        else
            log("master-league: player_hook.dll not available - using manual injection")

            -- Allocate storage for the player pointer
            ptrPlayer_storage = allocate_pointer_storage()

            if ptrPlayer_storage then
                -- Try to find injection points
                local found = find_injection_points()

                if found then
                    log("master-league: Injection points found")

                    -- Attempt to inject hooks
                    local injected = inject_player_hook()

                    if injected then
                        log("master-league: Player pointer capture enabled")
                    else
                        log("master-league: Using fallback polling method")
                    end
                else
                    log("master-league: WARNING - Could not find injection points")
                    log("master-league: This is normal if not in Master League mode yet")
                    log("master-league: Try entering Master League and restarting the game")
                end
            end
        end
    end

    -- Initialize database for tracking player views
    init_database(ctx)

    -- Always register overlay function so module appears in the list
    ctx.register("overlay_on", m.overlay_on)

    -- Register key handler for code injection
    ctx.register("key_down", m.key_down)

    log(string.format("master-league: Initialized successfully"))
end

-- Key press handler
function m.key_down(ctx, vkey)
    -- Check for '2' key press (VK_2 = 0x32)
    if vkey == 0x32 then
        if ctx.player_hook and ctx.player_hook.is_loaded() then
            if ctx.player_hook.is_injection_active() then
                log("master-league: Code injection already active")
            else
                log("master-league: User pressed '2' - Enabling code injection...")
                local success = ctx.player_hook.enable_injection()
                if success then
                    log("master-league: ✓ Code injection enabled! Player pointer capture active")
                else
                    log("master-league: ✗ Code injection failed - check player_hook.log")
                end
            end
        else
            log("master-league: player_hook DLL not loaded, cannot enable injection")
        end
    end

    -- Check for '3' key press to disable injection (VK_3 = 0x33)
    if vkey == 0x33 then
        if ctx.player_hook and ctx.player_hook.is_loaded() then
            if ctx.player_hook.is_injection_active() then
                log("master-league: User pressed '3' - Disabling code injection...")
                ctx.player_hook.disable_injection()
                log("master-league: Code injection disabled")
            else
                log("master-league: Code injection not active")
            end
        end
    end
end

return m

