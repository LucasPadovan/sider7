# Extending to Other Player Attributes

This guide shows how to modify the PlayerHeadingSetter.lua to work with other player attributes.

## 📋 Common Player Attributes from Cheat Table

| Attribute | Offset | Bit Start | Bit Length | Max Value |
|-----------|--------|-----------|------------|-----------|
| **Height** | 0x00 | 0 | 8 | 255 |
| **Weight** | 0x01 | 0 | 8 | 255 |
| **Offensive Awareness** | 0x03 | 0 | 7 | 127 |
| **Ball Control** | 0x06 | 5 | 7 | 127 |
| **Dribbling** | 0x05 | 6 | 7 | 127 |
| **Tight Possession** | 0x08 | 0 | 7 | 127 |
| **Finishing** | 0x08 | 7 | 7 | 127 |
| **Heading** | 0x0C | 0 | 7 | 127 |
| **Low Pass** | 0x09 | 6 | 7 | 127 |
| **Lofted Pass** | 0x0A | 5 | 7 | 127 |

## 🔧 How to Modify for Different Attributes

### Step 1: Update Constants

```lua
-- Example: Changing from Heading to Ball Control
local OFFSET_ATTRIBUTE = 0x06  -- Changed from 0x0C
local BIT_START = 5            -- Changed from 0
local BIT_LENGTH = 7           -- Same
local BIT_MASK = 0x7F          -- Same (for 7-bit values)
local max_value = 127          -- Same
```

### Step 2: Calculate Bit Mask

For different bit lengths:

```lua
-- For 7-bit values (most attributes)
local BIT_MASK = 0x7F  -- 0111 1111

-- For 8-bit values (Height, Weight)
local BIT_MASK = 0xFF  -- 1111 1111

-- For 6-bit values (Age)
local BIT_MASK = 0x3F  -- 0011 1111

-- For 5-bit values
local BIT_MASK = 0x1F  -- 0001 1111

-- Formula: BIT_MASK = (1 << BIT_LENGTH) - 1
```

### Step 3: Update Read Function

```lua
local function read_attribute_value(player_addr)
    if not player_addr or player_addr == 0 then return 0 end
    
    local addr = player_addr + OFFSET_ATTRIBUTE
    local byte_val = memory.unpack("u8", memory.read(addr, 1))
    
    -- Extract bits
    local value = (byte_val >> BIT_START) & BIT_MASK
    return value
end
```

### Step 4: Update Write Function

```lua
local function write_attribute_value(player_addr, new_value)
    if not player_addr or player_addr == 0 then return end
    
    local addr = player_addr + OFFSET_ATTRIBUTE
    local byte_val = memory.unpack("u8", memory.read(addr, 1))
    
    -- Create mask to clear only the bits we're modifying
    local clear_mask = BIT_MASK << BIT_START
    byte_val = byte_val & (~clear_mask)
    
    -- Set the new value
    local clamped_value = math.max(min_value, math.min(max_value, new_value))
    byte_val = byte_val | ((clamped_value & BIT_MASK) << BIT_START)
    
    memory.write(addr, memory.pack("u8", byte_val))
end
```

## 📝 Complete Example: Ball Control Modifier

```lua
-- Memory offset for Ball Control attribute
local OFFSET_BALL_CONTROL = 0x06

-- Bit manipulation constants for Ball Control (7 bits starting at bit 5)
local BIT_START = 5
local BIT_LENGTH = 7
local BIT_MASK = 0x7F  -- 0111 1111

local function read_ball_control(player_addr)
    if not player_addr or player_addr == 0 then return 0 end
    
    local addr = player_addr + OFFSET_BALL_CONTROL
    local byte_val = memory.unpack("u8", memory.read(addr, 1))
    
    -- Extract 7 bits starting from bit 5
    local ball_control = (byte_val >> BIT_START) & BIT_MASK
    return ball_control
end

local function write_ball_control(player_addr, new_value)
    if not player_addr or player_addr == 0 then return end
    
    local addr = player_addr + OFFSET_BALL_CONTROL
    local byte_val = memory.unpack("u8", memory.read(addr, 1))
    
    -- Clear bits 5-11 (wraps to next byte)
    -- For simplicity, read 2 bytes if bits span across bytes
    local clear_mask = BIT_MASK << BIT_START
    byte_val = byte_val & (~clear_mask)
    
    -- Set new value
    local clamped_value = math.max(0, math.min(127, new_value))
    byte_val = byte_val | ((clamped_value & BIT_MASK) << BIT_START)
    
    memory.write(addr, memory.pack("u8", byte_val))
end
```

## ⚠️ Special Cases

### Attributes Spanning Multiple Bytes

Some attributes start at a high bit position and may span into the next byte:

```lua
-- Example: Ball Control starts at bit 5 of byte 0x06
-- Bits 5-7 of byte 0x06 + bits 0-3 of byte 0x07

local function read_spanning_attribute(player_addr, offset, bit_start, bit_length)
    local addr = player_addr + offset
    
    -- Read 2 bytes to handle spanning
    local bytes = memory.read(addr, 2)
    local word = memory.unpack("u16", bytes)
    
    -- Extract the bits
    local value = (word >> bit_start) & ((1 << bit_length) - 1)
    return value
end
```

### Boolean Attributes (1-bit)

```lua
-- Example: Stronger Foot (0=Right, 1=Left)
local OFFSET_STRONGER_FOOT = 0x03
local BIT_START = 7
local BIT_MASK = 0x01  -- Single bit

local function toggle_stronger_foot(player_addr)
    local addr = player_addr + OFFSET_STRONGER_FOOT
    local byte_val = memory.unpack("u8", memory.read(addr, 1))
    
    -- Toggle the bit
    byte_val = byte_val ~ (1 << BIT_START)
    
    memory.write(addr, memory.pack("u8", byte_val))
end
```

## 🎯 Quick Reference: Bit Manipulation

### Extract Bits
```lua
value = (byte >> start_bit) & mask
```

### Set Bits
```lua
byte = (byte & ~(mask << start_bit)) | ((value & mask) << start_bit)
```

### Toggle Bit
```lua
byte = byte ~ (1 << bit_position)
```

### Check Bit
```lua
is_set = (byte & (1 << bit_position)) ~= 0
```

## 📊 Visualization Tool

Use this to understand bit positions:

```
Byte value: 0xAB (171 in decimal)
Binary: 1010 1011

Bit positions:
┌───┬───┬───┬───┬───┬───┬───┬───┐
│ 7 │ 6 │ 5 │ 4 │ 3 │ 2 │ 1 │ 0 │
├───┼───┼───┼───┼───┼───┼───┼───┤
│ 1 │ 0 │ 1 │ 0 │ 1 │ 0 │ 1 │ 1 │
└───┴───┴───┴───┴───┴───┴───┴───┘

Extract bits 2-4 (3 bits):
  Mask: 0x07 (0000 0111)
  Shift: 2
  Result: (0xAB >> 2) & 0x07 = 0x02
```

## 🚀 Creating a Multi-Attribute Modifier

You can extend the script to modify multiple attributes with different keys:

```lua
-- Define multiple attributes
local ATTRS = {
    heading = {offset = 0x0C, bit_start = 0, bit_length = 7},
    ball_control = {offset = 0x06, bit_start = 5, bit_length = 7},
    finishing = {offset = 0x08, bit_start = 7, bit_length = 7},
}

-- Generic read/write functions
local function read_attr(player_addr, attr_def)
    -- Implementation
end

local function write_attr(player_addr, attr_def, value)
    -- Implementation
end

-- Key mapping
function m.key_down(ctx, vkey)
    if vkey == KEY_PAGEUP or vkey == KEY_PAGEDOWN then
        -- Modify heading
    elseif vkey == KEY_HOME or vkey == KEY_END then
        -- Modify ball control
    end
end
```

