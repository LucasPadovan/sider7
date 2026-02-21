# Player Heading Modifier for PES 2021

## Overview
This Lua script allows real-time modification of a player's **Heading** attribute during gameplay in PES 2021.

## Technical Details

### Memory Structure
Based on the cheat table analysis:

- **Pointer**: `ptrPlayer` - Points to the currently selected player's data structure
- **Heading Offset**: `0xC` (12 bytes from ptrPlayer base)
- **Data Type**: Binary (7-bit value)
- **Bit Position**: Bits 0-6 (starting at bit 0)
- **Value Range**: 0-127

### Code Cave Implementation

#### Hook Point
- **Original Bytes**: `\x48\x8B\x40\x2C\x48\x89\x02`
- **Location**: Second injection point (INJECT_ptrPlayerTwo)
- **Assembly**: `mov rax,[rax+2C]; mov [rdx],rax`
- **Purpose**: Uses a different hook point than BudgetSetter to avoid conflicts

#### Assembly Instructions Used

1. **ASM_SAVE_RAX** (`\x48\x89\x05\x29\x00\x00\x00`)
   - Instruction: `mov [rip+0x29], rax`
   - Saves RAX register (player pointer) to data_addr

2. **ASM_JMP_ABS** (`\xFF\x25\x00\x00\x00\x00`)
   - Instruction: `jmp [rip+0]`
   - Jumps back to original game code

3. **ASM_HOOK_JMP** (`\xFF\x25\x00\x00\x00\x00`)
   - Instruction: `jmp [rip+0]`
   - Redirects game to code cave

### Bit Manipulation

The Heading attribute is stored as 7 bits within a byte:

```
Byte at offset 0xC:
[7][6][5][4][3][2][1][0]
 |  |  |  |  |  |  |  |
 |  +--+--+--+--+--+--+--- Heading value (7 bits)
 +------------------------- Other attribute bit
```

**Read Operation**:
```lua
byte_val = memory.read(player_addr + 0xC, 1)
heading = (byte_val >> 0) & 0x7F  -- Extract bits 0-6
```

**Write Operation**:
```lua
byte_val = byte_val & (~0x7F)      -- Clear bits 0-6
byte_val = byte_val | (new_value & 0x7F)  -- Set new value
memory.write(player_addr + 0xC, byte_val)
```

## Controls

- **Page Up**: Increase Heading value
- **Page Down**: Decrease Heading value

### Acceleration System
The longer you hold a key, the faster the value changes:

| Hold Duration | Multiplier | Step Size |
|---------------|------------|-----------|
| 0-1 seconds   | 1x         | 1         |
| 1-3 seconds   | 2x         | 2         |
| 3-5 seconds   | 5x         | 5         |
| 5+ seconds    | 10x        | 10        |

## On-Screen Display

The overlay shows:
```
Player Heading Modifier
----------------------
Heading: 75 / 127

[Page Up/Down] : +/- Heading
```

## Comparison with BudgetSetter

| Feature | BudgetSetter | PlayerHeadingSetter |
|---------|--------------|---------------------|
| Hook Point | INJECT_ptrPlayer (RDI register) | INJECT_ptrPlayerTwo (RAX register) |
| Original Bytes | 17 bytes | 7 bytes |
| Data Type | 32-bit unsigned int | 7-bit binary field |
| Value Range | 0 - 1,000,000,000 | 0 - 127 |
| Attributes Modified | 2 (Transfer/Salary) | 1 (Heading) |
| Bit Manipulation | No | Yes |

## Usage

1. Load the script in your PES 2021 mod loader
2. Select a player in-game
3. Use Page Up/Down to modify the Heading attribute
4. The overlay will show the current value in real-time

## Notes

- This script uses a **separate code cave** from BudgetSetter, so both can run simultaneously without conflicts
- The script only modifies the Heading attribute; other attributes in the same byte are preserved
- Changes are applied in real-time and persist for the current game session

