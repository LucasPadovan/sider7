--[[
Player Hook Wrapper for Lua
Loads the player_hook.dll and provides a simple interface for capturing player pointers

Usage:
    local player_hook = ctx.player_hook
    
    if player_hook.initialize() then
        local ptr = player_hook.get_pointer()
        if ptr ~= 0 then
            -- Read player data
            local name = memory.read(ptr + 0x38, 15)
        end
    end
]]

local m = {}
m.version = "1.0"

local ffi = ffi or nil
local dll = nil
local dll_loaded = false

-- Try to load the DLL
local function load_dll(sider_dir)
    if not ffi then
        log("player-hook-wrapper: FFI not available")
        return false
    end
    
    -- Define the C functions we'll call
    ffi.cdef[[
        bool InitializeHooks();
        uint64_t GetPlayerPointer();
        bool IsActive();
        void Cleanup();
    ]]
    
    -- Try multiple possible locations for the DLL
    local dll_paths = {
        sider_dir .. "\\modules\\lib\\database\\player_hook.dll",
        sider_dir .. "\\modules\\lib\\player_hook.dll",
        sider_dir .. "\\player_hook.dll",
        "player_hook.dll"
    }
    
    for _, path in ipairs(dll_paths) do
        local success, result = pcall(function()
            return ffi.load(path)
        end)
        
        if success then
            dll = result
            dll_loaded = true
            log("player-hook-wrapper: Loaded player_hook.dll from: " .. path)
            return true
        end
    end
    
    log("player-hook-wrapper: Failed to load player_hook.dll")
    log("player-hook-wrapper: Make sure to build the DLL first (see modules/lib/player-hook/README.md)")
    return false
end

-- Initialize the hooks
function m.initialize()
    if not dll_loaded then
        return false
    end
    
    local success = dll.InitializeHooks()
    if success then
        log("player-hook-wrapper: Hooks initialized successfully")
    else
        log("player-hook-wrapper: Failed to initialize hooks (patterns not found)")
    end
    
    return success
end

-- Get the current player pointer
function m.get_pointer()
    if not dll_loaded then
        return 0
    end
    
    return dll.GetPlayerPointer()
end

-- Check if hooks are active
function m.is_active()
    if not dll_loaded then
        return false
    end
    
    return dll.IsActive()
end

-- Cleanup (called on module unload)
function m.cleanup()
    if dll_loaded and dll then
        dll.Cleanup()
        log("player-hook-wrapper: Hooks cleaned up")
    end
end

-- Check if DLL is loaded
function m.is_loaded()
    return dll_loaded
end

-- Initialize the wrapper
function m.init(ctx)
    log("player-hook-wrapper: Initializing v" .. m.version)
    
    if not ffi then
        log("player-hook-wrapper: FFI not available - enable with 'luajit.ext.enabled = 1'")
        return
    end
    
    -- Try to load the DLL
    if load_dll(ctx.sider_dir) then
        -- Expose to other modules via ctx
        ctx.player_hook = m
        log("player-hook-wrapper: Available as ctx.player_hook")
    else
        log("player-hook-wrapper: DLL not loaded - player pointer capture unavailable")
    end
end

return m

