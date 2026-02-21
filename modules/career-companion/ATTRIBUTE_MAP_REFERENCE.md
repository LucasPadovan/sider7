# Player Attributes Map Reference

## Overview

This document provides a complete reference for all player attributes in PES 2021, including their memory offsets and bit positions.

---

## PlayerAttributesNavigator.lua

The new **PlayerAttributesNavigator.lua** script provides a simple, extensible interface for modifying player attributes:

### 🎮 Controls

| Key | Action |
|-----|--------|
| **Page Up** | Navigate to previous attribute |
| **Page Down** | Navigate to next attribute |
| **Home** | Increase current attribute value |
| **End** | Decrease current attribute value |

### ✨ Features

- ✅ **Navigate through all 19 attributes** with PgUp/PgDn
- ✅ **Modify selected attribute** with Home/End
- ✅ **Visual indicator** shows currently selected attribute with `<--`
- ✅ **Accelerating input** (hold longer = faster changes)
- ✅ **Easy to extend** - just add entries to ATTRIBUTE_MAP
- ✅ **No key conflicts** - only uses 4 keys total
- ✅ **Lua 5.1 compatible** - works everywhere

### 📺 Example Display

```
Player Attributes Navigator
============================

Height                :  180 / 255
Weight                :   75 / 255
Offensive Awareness   :   85 / 127
Speed                 :   88 / 127 <--
Dribbling             :   87 / 127
Ball Control          :   90 / 127
Tight Possession      :   82 / 127
Finishing             :   92 / 127
Low Pass              :   85 / 127
Lofted Pass           :   83 / 127
Heading               :   78 / 127
Defensive Awareness   :   45 / 127
Ball Winning          :   50 / 127
Kicking Power         :   88 / 127
Acceleration          :   90 / 127
Body Control          :   86 / 127
Physical Contact      :   75 / 127
Jump                  :   80 / 127
Stamina               :   85 / 127

Controls:
[Page Up/Down] : Navigate attributes
[Home/End]     : Increase/Decrease value
```

---

## Complete Attribute Map

All attributes are stored as binary fields within the player data structure. The `ptrPlayer` pointer points to the base address, and each attribute is at a specific offset with specific bit positions.

### Attribute Table

| # | Attribute | Offset | Bit Start | Bit Length | Max Value | Range |
|---|-----------|--------|-----------|------------|-----------|-------|
| 1 | **Height** | 0x00 | 0 | 8 | 255 | 0-255 cm |
| 2 | **Weight** | 0x01 | 0 | 8 | 255 | 0-255 kg |
| 3 | **Offensive Awareness** | 0x03 | 0 | 7 | 127 | 0-127 |
| 4 | **Speed** | 0x04 | 1 | 7 | 127 | 0-127 |
| 5 | **Dribbling** | 0x05 | 6 | 7 | 127 | 0-127 |
| 6 | **Ball Control** | 0x06 | 5 | 7 | 127 | 0-127 |
| 7 | **Tight Possession** | 0x08 | 0 | 7 | 127 | 0-127 |
| 8 | **Finishing** | 0x08 | 7 | 7 | 127 | 0-127 |
| 9 | **Low Pass** | 0x09 | 6 | 7 | 127 | 0-127 |
| 10 | **Lofted Pass** | 0x0A | 5 | 7 | 127 | 0-127 |
| 11 | **Heading** | 0x0C | 0 | 7 | 127 | 0-127 |
| 12 | **Defensive Awareness** | 0x0D | 1 | 7 | 127 | 0-127 |
| 13 | **Ball Winning** | 0x0E | 2 | 7 | 127 | 0-127 |
| 14 | **Kicking Power** | 0x0F | 3 | 7 | 127 | 0-127 |
| 15 | **Acceleration** | 0x11 | 5 | 7 | 127 | 0-127 |
| 16 | **Body Control** | 0x12 | 6 | 7 | 127 | 0-127 |
| 17 | **Physical Contact** | 0x13 | 7 | 7 | 127 | 0-127 |
| 18 | **Jump** | 0x14 | 0 | 7 | 127 | 0-127 |
| 19 | **Stamina** | 0x16 | 2 | 7 | 127 | 0-127 |

### Notes on Bit Positions

- **Bit Start**: The starting bit position within the byte (0-7, where 0 is the rightmost/LSB)
- **Bit Length**: Number of bits used to store the value
- **Attributes can span multiple bytes**: When `bit_start + bit_length > 8`, the value spans across byte boundaries

### Example: Understanding Bit Positions

For **Finishing** (Offset 0x08, Bit Start 7, Bit Length 7):

```
Byte at 0x08:  [7][6][5][4][3][2][1][0]
Byte at 0x09:  [7][6][5][4][3][2][1][0]
               └─────────┬─────────┘
                  Finishing (7 bits)
                  Starts at bit 7 of byte 0x08
                  Extends into byte 0x09
```

---

## How to Add More Attributes

To add a new attribute to the navigator, simply add an entry to the `ATTRIBUTE_MAP` table:

```lua
local ATTRIBUTE_MAP = {
    -- Existing attributes...
    
    {
        id = "your_attribute_id",
        name = "Display Name",
        offset = 0xXX,        -- Memory offset from ptrPlayer
        bit_start = X,        -- Starting bit (0-7)
        bit_length = X,       -- Number of bits (usually 7 or 8)
        max = XXX             -- Maximum value (2^bit_length - 1)
    },
}
```

### Example: Adding a New Attribute

If you discover a new attribute at offset 0x15, bits 3-9:

```lua
{
    id = "curve",
    name = "Curve",
    offset = 0x15,
    bit_start = 3,
    bit_length = 7,
    max = 127
},
```

That's it! The navigator will automatically include it in the list.

---

## Memory Layout Visualization

Here's how attributes are packed in memory:

```
Offset  Byte Value (Binary)           Attributes
------  -------------------------     ---------------------
0x00    [7][6][5][4][3][2][1][0]     Height (8 bits)
0x01    [7][6][5][4][3][2][1][0]     Weight (8 bits)
0x02    [7][6][5][4][3][2][1][0]     (Unknown/Other data)
0x03    [7][6][5][4][3][2][1][0]     Offensive Awareness (bits 0-6)
0x04    [7][6][5][4][3][2][1][0]     Speed (bits 1-7)
0x05    [7][6][5][4][3][2][1][0]     Dribbling (bits 6-12, spans to 0x06)
0x06    [7][6][5][4][3][2][1][0]     Ball Control (bits 5-11, spans to 0x07)
...
```

---

## Comparison: Old vs New Approach

### Old Approach (PlayerAttributesModifier_Extended.lua)

```lua
-- Each attribute needs dedicated keys
heading         -> PgUp/PgDn
finishing       -> Home/End
ball_control    -> Ins/Del
offensive_aware -> F1/F2
dribbling       -> F3/F4
low_pass        -> F5/F6
lofted_pass     -> F7/F8
```

**Limitations:**
- ❌ Limited to ~10 attributes (run out of convenient keys)
- ❌ Hard to remember which key does what
- ❌ Difficult to add new attributes

### New Approach (PlayerAttributesNavigator.lua)

```lua
-- Navigate with PgUp/PgDn, modify with Home/End
ALL 19 attributes accessible with just 4 keys!
```

**Advantages:**
- ✅ Unlimited attributes (just navigate to them)
- ✅ Only 4 keys to remember
- ✅ Easy to add new attributes (just edit the map)
- ✅ Visual feedback shows all values at once

---

## Usage Instructions

1. **Enable ptrPlayer** in Cheat Engine (from the .CT file)
2. **Load PlayerAttributesNavigator.lua** in your mod loader
3. **Select a player** in-game
4. **Press Page Up/Down** to navigate through attributes
5. **Press Home/End** to increase/decrease the selected attribute
6. **Watch the overlay** - the `<--` marker shows your current selection

---

## Compatibility

| Script | BudgetSetter | PlayerAttributesNavigator |
|--------|--------------|---------------------------|
| **BudgetSetter** | ✅ | ✅ Compatible |
| **PlayerHeadingSetter** | ✅ | ❌ Same hook |
| **PlayerAttributesModifier** | ✅ | ❌ Same hook |
| **PlayerAttributesNavigator** | ✅ | ✅ |

**Note:** Only use ONE player attribute modifier at a time. The Navigator replaces all previous player attribute scripts.

---

## Technical Details

### Code Cave
- Uses the same injection point as other player modifiers: `INJECT_ptrPlayerTwo`
- Original bytes: `48 8B 40 2C 48 89 02`
- Saves RAX register (player pointer) for access

### Bit Manipulation
- Uses Lua 5.1 compatible math operations
- Automatically handles attributes spanning multiple bytes
- Preserves other bits in the same byte

### Performance
- Minimal memory footprint
- Reads all 19 attributes every frame for display
- No performance impact on gameplay

---

## Future Enhancements

Possible additions to the navigator:

- **Preset system**: Save/load attribute configurations
- **Search/filter**: Jump to specific attributes by name
- **Batch editing**: Modify multiple attributes at once
- **Comparison mode**: Compare with original values
- **Export/import**: Share player configurations

---

## Troubleshooting

### Navigator doesn't work
- Ensure ptrPlayer is enabled in Cheat Engine
- Verify a player is selected in-game
- Check no other player modifier is running

### Can't navigate attributes
- Make sure you're pressing Page Up/Down (not Home/End)
- Check the overlay shows the `<--` marker moving

### Values don't change
- Ensure you're pressing Home/End (not Page Up/Down)
- Verify the selected attribute is highlighted
- Check the player is actually selected in-game

