-- Attribute Manager for PES 2021 Career Companion
-- Handles memory reading/writing for player attributes and skills
-- Part of the Career Companion suite

local m = {}

-- Bit manipulation helpers
function m.extract_bits(value, start_bit, num_bits)
    return math.floor(value / (2^start_bit)) % (2^num_bits)
end

function m.replace_bits(original, new_value, start_bit, num_bits)
    local current = m.extract_bits(original, start_bit, num_bits)
    local cleared = original - (current * (2^start_bit))
    local clamped = new_value % (2^num_bits)
    return cleared + (clamped * (2^start_bit))
end

-- Read player name from memory (offset 0x38 from player base)
function m.read_player_name(player_addr)
    if not player_addr or player_addr == 0 then return "Unknown" end
    local name_bytes = memory.read(player_addr + 0x38, 15)
    if not name_bytes then return "Unknown" end
    local name = string.match(name_bytes, '[^%z]*')
    return (name and name ~= "") and name or "Unknown"
end

-- Read attribute based on definition mapping
function m.read_attribute(player_addr, attr_def)
    if not player_addr or player_addr == 0 then return 0 end
    local addr = player_addr + attr_def.offset

    if attr_def.type == "string" then
        local bytes = memory.read(addr, attr_def.length or 15)
        return string.match(bytes or "", '[^%z]*') or ""
    end

    local value = 0
    local bytes_needed = math.ceil((attr_def.bit_start + attr_def.bit_length) / 8)
    local data = memory.read(addr, math.max(bytes_needed, 4)) -- Read at least 4 for u32
    if not data then return 0 end

    if bytes_needed == 1 then
        value = memory.unpack("u8", data:sub(1,1))
    elseif bytes_needed == 2 then
        value = memory.unpack("u16", data:sub(1,2))
    else
        value = memory.unpack("u32", data:sub(1,4))
    end

    local extracted = m.extract_bits(value, attr_def.bit_start, attr_def.bit_length)

    if attr_def.signed then
        local max_val = 2^attr_def.bit_length
        if extracted >= max_val / 2 then
            extracted = extracted - max_val
        end
    end

    return extracted
end

-- Write attribute based on definition mapping
function m.write_attribute(player_addr, attr_def, new_value)
    if not player_addr or player_addr == 0 then return end
    if attr_def.type == "string" then return end -- Strings are read-only for now

    local addr = player_addr + attr_def.offset
    local min_val = attr_def.min or 0
    local max_val = attr_def.max or (2^attr_def.bit_length - 1)
    
    if attr_def.signed then
        min_val = -(2^(attr_def.bit_length-1))
        max_val = 2^(attr_def.bit_length-1) - 1
    end
    
    local clamped_value = math.max(min_val, math.min(max_val, new_value))
    local store_value = clamped_value
    if attr_def.signed and store_value < 0 then
        store_value = store_value + 2^attr_def.bit_length
    end

    local bytes_needed = math.ceil((attr_def.bit_start + attr_def.bit_length) / 8)
    if bytes_needed == 1 then
        local byte_val = memory.unpack("u8", memory.read(addr, 1))
        byte_val = m.replace_bits(byte_val, store_value, attr_def.bit_start, attr_def.bit_length)
        memory.write(addr, memory.pack("u8", byte_val))
    elseif bytes_needed == 2 then
        local word_val = memory.unpack("u16", memory.read(addr, 2))
        word_val = m.replace_bits(word_val, store_value, attr_def.bit_start, attr_def.bit_length)
        memory.write(addr, memory.pack("u16", word_val))
    else
        local dword_val = memory.unpack("u32", memory.read(addr, 4))
        dword_val = m.replace_bits(dword_val, store_value, attr_def.bit_start, attr_def.bit_length)
        memory.write(addr, memory.pack("u32", dword_val))
    end
end

return m
