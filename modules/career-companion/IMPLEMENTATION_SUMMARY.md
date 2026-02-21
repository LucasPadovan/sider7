# Implementation Summary: Player Heading Modifier

## ✅ What Was Created

### 1. **PlayerHeadingSetter.lua**
A complete Lua script that modifies the player's Heading attribute in real-time.

### 2. **PlayerHeadingSetter_README.md**
Comprehensive documentation explaining the technical implementation.

---

## 📊 Key Information from Cheat Table Analysis

### Cheat Entry Details (ID: 121)
```xml
<CheatEntry>
  <ID>121</ID>
  <Description>"Heading"</Description>
  <VariableType>Binary</VariableType>
  <BitStart>0</BitStart>
  <BitLength>7</BitLength>
  <ShowAsBinary>0</ShowAsBinary>
  <Address>ptrPlayer</Address>
  <Offsets>
    <Offset>C</Offset>
  </Offsets>
</CheatEntry>
```

### Memory Address Calculation
```
Final Address = ptrPlayer + 0xC
Value Type    = 7-bit binary field (bits 0-6)
Value Range   = 0 to 127
```

---

## 🔧 Functions Identified

### From Cheat Table Script

1. **INJECT_ptrPlayer** (First injection point)
   - Original bytes: `CB B8 02 00 00 00 0F 1F 40 00 66 0F 1F 84 00 00 00 00 00 0F 10 02 0F 11 01`
   - Saves RDX register to ptrPlayer
   - Used by: BudgetSetter.lua

2. **INJECT_ptrPlayerTwo** (Second injection point) ⭐ **USED BY OUR SCRIPT**
   - Original bytes: `48 8B 40 2C 48 89 02`
   - Saves RAX register to ptrPlayer
   - Assembly: `mov rax,[rax+2C]; mov [rdx],rax`
   - Location: PES2021.exe+730FFA7

### Our Implementation Functions

```lua
-- Core Functions
read_heading_value(player_addr)   -- Reads 7-bit heading value
write_heading_value(player_addr, new_value)  -- Writes with bit masking

-- Event Handlers
m.key_down(ctx, vkey)   -- Handles Page Up/Down input
m.key_up(ctx, vkey)     -- Resets acceleration timer
m.overlay_on(ctx)       -- Displays current heading value
m.init(ctx)             -- Sets up memory hook
```

---

## 🎮 Controls

| Key | Action |
|-----|--------|
| **Page Up** | Increase Heading (+1 to +10 based on hold time) |
| **Page Down** | Decrease Heading (-1 to -10 based on hold time) |

---

## 🧮 Bit Manipulation Logic

### Reading Heading Value
```lua
local byte_val = memory.read(player_addr + 0xC, 1)
local heading = (byte_val >> 0) & 0x7F  -- Extract bits 0-6
```

### Writing Heading Value
```lua
-- Preserve other bits in the byte
byte_val = byte_val & (~0x7F)           -- Clear bits 0-6
byte_val = byte_val | (new_value & 0x7F) -- Set new heading value
memory.write(player_addr + 0xC, byte_val)
```

### Bit Layout
```
Byte at offset 0xC:
┌───┬───┬───┬───┬───┬───┬───┬───┐
│ 7 │ 6 │ 5 │ 4 │ 3 │ 2 │ 1 │ 0 │
└───┴───┴───┴───┴───┴───┴───┴───┘
  │   └───────────────────────┘
  │         Heading (7 bits)
  └─ Other attribute bit
```

---

## 🔄 Code Cave Architecture

### Memory Layout
```
Code Cave (128 bytes allocated):
├─ 0x00: ASM_SAVE_RAX (7 bytes)
├─ 0x07: Original instructions (7 bytes)
├─ 0x0E: ASM_JMP_ABS (6 bytes)
├─ 0x14: Return address (8 bytes)
└─ 0x30: Data storage (RAX register value)
```

### Hook Flow
```
1. Game executes → Original code location
2. Jump redirected → Code cave
3. Save RAX → data_addr (ptrPlayer pointer)
4. Execute → Original instructions
5. Jump back → Continue game execution
6. Lua reads → data_addr to access player data
```

---

## ⚙️ Assembly Instructions Explained

| Constant | Hex Bytes | Assembly | Purpose |
|----------|-----------|----------|---------|
| ASM_SAVE_RAX | `48 89 05 29 00 00 00` | `mov [rip+0x29], rax` | Save player pointer |
| ASM_JMP_ABS | `FF 25 00 00 00 00` | `jmp [rip+0]` | Jump back to game |
| ASM_HOOK_JMP | `FF 25 00 00 00 00` | `jmp [rip+0]` | Jump to code cave |

---

## 🆚 Differences from BudgetSetter

| Aspect | BudgetSetter | PlayerHeadingSetter |
|--------|--------------|---------------------|
| **Hook Point** | INJECT_ptrPlayer | INJECT_ptrPlayerTwo |
| **Register Used** | RDI | RAX |
| **Original Bytes** | 17 bytes | 7 bytes |
| **Data Type** | 32-bit integer | 7-bit binary field |
| **Bit Manipulation** | ❌ No | ✅ Yes |
| **Max Value** | 1,000,000,000 | 127 |
| **Attributes** | 2 (Transfer/Salary) | 1 (Heading) |
| **Can Run Together** | ✅ Yes (different hooks) | ✅ Yes |

---

## 📝 Usage Instructions

1. **Enable ptrPlayer script** in Cheat Engine (from the .CT file)
2. **Load PlayerHeadingSetter.lua** in your mod loader
3. **Select a player** in-game
4. **Press Page Up/Down** to modify heading
5. **View overlay** to see current value

---

## ✨ Key Features

- ✅ Real-time modification
- ✅ Separate code cave (no conflicts with BudgetSetter)
- ✅ Proper bit manipulation (preserves other attributes)
- ✅ Accelerating input (hold for faster changes)
- ✅ On-screen display
- ✅ Value clamping (0-127 range)
- ✅ Clean, documented code

