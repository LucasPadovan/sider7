# Lua 5.1 Compatibility Guide

## The Problem

The original `PlayerHeadingSetter.lua` used bitwise operators that are only available in Lua 5.3+:

```lua
-- ❌ Lua 5.3+ syntax (NOT compatible with Lua 5.1)
local heading = (byte_val >> BIT_START) & BIT_MASK
byte_val = byte_val & (~BIT_MASK)
byte_val = byte_val | (clamped_value & BIT_MASK)
```

**Error message:**
```
unexpected symbol near '>'
```

Most game modding frameworks (including PES 2021 modding tools) use **Lua 5.1**, which doesn't have native bitwise operators.

## Solutions

### Solution 1: Inline Math Operations (Simple)

Replace bitwise operators with mathematical equivalents:

```lua
-- ✅ Lua 5.1 compatible

-- Right shift: value >> n
-- Equivalent: math.floor(value / (2^n))
local shifted = math.floor(byte_val / (2^BIT_START))

-- Bitwise AND with mask: value & mask
-- Equivalent: value % (2^num_bits)
local masked = shifted % (2^BIT_LENGTH)

-- Combined extraction:
local heading = math.floor(byte_val / (2^BIT_START)) % (2^BIT_LENGTH)
```

**For writing bits:**
```lua
-- Clear bits 0-6
local current_value = math.floor(byte_val / (2^BIT_START)) % (2^BIT_LENGTH)
byte_val = byte_val - (current_value * (2^BIT_START))

-- Set new value
byte_val = byte_val + (new_value * (2^BIT_START))
```

### Solution 2: Bit Operations Module (Reusable)

Use the `BitOps_Lua51.lua` module for cleaner code:

```lua
local bit = require("BitOps_Lua51")

-- Extract bits
local heading = bit.extract(byte_val, BIT_START, BIT_LENGTH)

-- Replace bits
byte_val = bit.replace(byte_val, new_value, BIT_START, BIT_LENGTH)
```

### Solution 3: LuaJIT BitOp (If Available)

Some frameworks include LuaJIT which has a `bit` library:

```lua
-- Check if bit library is available
local has_bit, bit = pcall(require, "bit")

if has_bit then
    -- Use LuaJIT bit operations
    local heading = bit.band(bit.rshift(byte_val, BIT_START), BIT_MASK)
else
    -- Fallback to math operations
    local heading = math.floor(byte_val / (2^BIT_START)) % (2^BIT_LENGTH)
end
```

## Comparison Table

| Operation | Lua 5.3+ | Lua 5.1 Math | BitOps Module | LuaJIT bit |
|-----------|----------|--------------|---------------|------------|
| **AND** | `a & b` | Custom loop | `bit.band(a, b)` | `bit.band(a, b)` |
| **OR** | `a \| b` | Custom loop | `bit.bor(a, b)` | `bit.bor(a, b)` |
| **XOR** | `a ~ b` | Custom loop | `bit.bxor(a, b)` | `bit.bxor(a, b)` |
| **NOT** | `~a` | `(2^n - 1) - a` | `bit.bnot(a, n)` | `bit.bnot(a)` |
| **Left Shift** | `a << n` | `a * (2^n)` | `bit.lshift(a, n)` | `bit.lshift(a, n)` |
| **Right Shift** | `a >> n` | `math.floor(a / (2^n))` | `bit.rshift(a, n)` | `bit.rshift(a, n)` |
| **Extract Bits** | `(a >> s) & m` | `math.floor(a / (2^s)) % (2^n)` | `bit.extract(a, s, n)` | `bit.band(bit.rshift(a, s), m)` |

## Updated Files

### PlayerHeadingSetter.lua (Fixed)
Uses inline math operations - **no dependencies required**

```lua
local function read_heading_value(player_addr)
    local byte_val = memory.unpack("u8", memory.read(addr, 1))
    -- Extract 7 bits starting from bit 0
    return math.floor(byte_val / (2^BIT_START)) % (2^BIT_LENGTH)
end

local function write_heading_value(player_addr, new_value)
    local byte_val = memory.unpack("u8", memory.read(addr, 1))
    -- Clear and set bits
    local current = math.floor(byte_val / (2^BIT_START)) % (2^BIT_LENGTH)
    byte_val = byte_val - (current * (2^BIT_START))
    byte_val = byte_val + (new_value * (2^BIT_START))
    memory.write(addr, memory.pack("u8", byte_val))
end
```

### PlayerHeadingSetter_v2.lua (Enhanced)
Uses BitOps module with fallback - **optional dependency**

```lua
local bit_available, bit = pcall(require, "BitOps_Lua51")

local function read_heading_value(player_addr)
    local byte_val = memory.unpack("u8", memory.read(addr, 1))
    
    if bit_available then
        return bit.extract(byte_val, BIT_START, BIT_LENGTH)
    else
        return math.floor(byte_val / (2^BIT_START)) % (2^BIT_LENGTH)
    end
end
```

### BitOps_Lua51.lua (Library)
Reusable bit operations module for any Lua 5.1 project

## Which Version to Use?

| File | Pros | Cons | Use When |
|------|------|------|----------|
| **PlayerHeadingSetter.lua** | ✅ No dependencies<br>✅ Simple<br>✅ Fast | ❌ Less readable | Single script, quick fix |
| **PlayerHeadingSetter_v2.lua** | ✅ Clean code<br>✅ Fallback support<br>✅ Flexible | ⚠️ Optional dependency | Multiple scripts, better maintainability |
| **BitOps_Lua51.lua** | ✅ Reusable<br>✅ Well-tested<br>✅ Complete | ❌ Extra file | Building multiple modifiers |

## Testing Bit Operations

Use this test to verify your bit operations work correctly:

```lua
-- Test extraction
local byte_val = 0xAB  -- 10101011 in binary
local extracted = math.floor(byte_val / (2^2)) % (2^3)  -- Extract bits 2-4
print(extracted)  -- Should print: 2 (binary: 010)

-- Test replacement
local original = 0xAB  -- 10101011
local new_bits = 0x07  -- 111
local start_bit = 2
local num_bits = 3

-- Clear bits 2-4
local current = math.floor(original / (2^start_bit)) % (2^num_bits)
local cleared = original - (current * (2^start_bit))

-- Set new bits
local result = cleared + (new_bits * (2^start_bit))
print(string.format("0x%X", result))  -- Should print: 0xBF (10111111)
```

## Common Pitfalls

### ❌ Wrong: Using Lua 5.3 operators
```lua
local value = byte >> 3  -- Error in Lua 5.1
```

### ✅ Correct: Using math operations
```lua
local value = math.floor(byte / (2^3))
```

### ❌ Wrong: Forgetting to floor division
```lua
local value = (byte / 8) % 128  -- May give decimal results
```

### ✅ Correct: Always use math.floor
```lua
local value = math.floor(byte / 8) % 128
```

### ❌ Wrong: Bit position confusion
```lua
-- Bits are 0-indexed!
-- Bit 0 is the rightmost (LSB)
-- Bit 7 is the leftmost (MSB) for a byte
```

### ✅ Correct: Remember bit ordering
```lua
-- Byte: [7][6][5][4][3][2][1][0]
-- To extract bits 2-4: start_bit=2, num_bits=3
```

## Performance Notes

- **Math operations** are actually quite fast in Lua 5.1
- **Power of 2** calculations (`2^n`) are optimized by most Lua implementations
- For **single-use** bit operations, inline math is often faster than function calls
- For **repeated** operations, the BitOps module provides better code organization

## Recommendation

For the PES 2021 modding project:
- Use **PlayerHeadingSetter.lua** (the fixed version with inline math)
- It's simple, has no dependencies, and works everywhere
- If you plan to create many attribute modifiers, consider using **PlayerHeadingSetter_v2.lua** with the BitOps module

