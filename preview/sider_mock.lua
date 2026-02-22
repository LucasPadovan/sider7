-- sider_mock.lua
-- Mock environment for Sider 7 Lua modules

local mockup = {}

-- Global log function
_G.log = function(msg)
    print("[LOG] " .. tostring(msg))
end

-- Memory API mock
_G.memory = {
    _buffer = {}, -- Mock memory space
    
    read = function(addr, size)
        local out = ""
        for i = 0, size - 1 do
            local val = memory._buffer[addr + i] or 0
            out = out .. string.char(val)
        end
        return out
    end,
    
    write = function(addr, data)
        for i = 1, #data do
            memory._buffer[addr + i - 1] = string.byte(data, i)
        end
    end,
    
    pack = function(format, ...)
        -- Simple pack implementation for u8, u16, u64
        local args = {...}
        local val = args[1]
        if format == "u8" then
            return string.char(val % 256)
        elseif format == "u16" then
            return string.char(val % 256, math.floor(val / 256) % 256)
        elseif format == "u64" then
            local out = ""
            for i = 1, 8 do
                out = out .. string.char(val % 256)
                val = math.floor(val / 256)
            end
            return out
        end
        return ""
    end,
    
    unpack = function(format, data)
        -- Simple unpack implementation
        if format == "u8" then
            return string.byte(data, 1)
        elseif format == "u16" then
            return string.byte(data, 1) + string.byte(data, 2) * 256
        elseif format == "u64" then
            local val = 0
            local mult = 1
            for i = 1, 8 do
                val = val + string.byte(data, i) * mult
                mult = mult * 256
            end
            return val
        end
        return 0
    end,
    
    search_process = function(pattern)
        log("Mock: searching process for pattern")
        return 0x1000 -- Mock address
    end,
    
    allocate_codecave = function(size)
        log("Mock: allocating codecave of size " .. size)
        return 0x2000 -- Mock address
    end,
    
    hex = function(val)
        return string.format("0x%X", val)
    end
}

-- Other Sider globals
_G.zlib = {
    compress = function(data) return data end,
    uncompress = function(data) return data end
}

_G.audio = {
    new = function()
        return {
            play = function() end,
            stop = function() end,
            set_volume = function() end
        }
    end
}

-- FFI mock (minimal)
_G.ffi = {
    cdef = function() end,
    load = function() return {} end,
    new = function() return {} end,
    cast = function(t, v) return v end,
    string = function(v) return tostring(v) end
}

-- Context construction helper
function mockup.create_ctx()
    local ctx = {
        sider_dir = "/mock/sider/",
        events = {}
    }
    
    function ctx.register(event, callback)
        ctx.events[event] = callback
        log("Registered event: " .. event)
    end
    
    return ctx
end

return mockup
