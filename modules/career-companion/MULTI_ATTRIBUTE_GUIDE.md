# Multi-Attribute Player Modifier Guide

## Overview

Two new Lua scripts have been created that allow you to modify multiple player attributes simultaneously:

1. **PlayerAttributesModifier.lua** - Basic version with 3 attributes
2. **PlayerAttributesModifier_Extended.lua** - Extended version with 7 attributes

Both scripts are **Lua 5.1 compatible** and use the same code cave as PlayerHeadingSetter (no conflicts with BudgetSetter).

---

## File Comparison

| Feature | PlayerAttributesModifier.lua | PlayerAttributesModifier_Extended.lua |
|---------|------------------------------|---------------------------------------|
| **Attributes** | 3 | 7 |
| **Keys Used** | PgUp/PgDn, Home/End, Ins/Del | + F1-F8 |
| **File Size** | Smaller | Larger |
| **Complexity** | Simple | More comprehensive |
| **Best For** | Quick edits | Full player customization |

---

## PlayerAttributesModifier.lua (Basic)

### Attributes Included

| Attribute | Offset | Bits | Range | Keys |
|-----------|--------|------|-------|------|
| **Heading** | 0x0C | 0-6 (7 bits) | 0-127 | Page Up / Page Down |
| **Finishing** | 0x08 | 7-13 (7 bits) | 0-127 | Home / End |
| **Ball Control** | 0x06 | 5-11 (7 bits) | 0-127 | Insert / Delete |

### Controls

```
[Page Up]   - Increase Heading
[Page Down] - Decrease Heading
[Home]      - Increase Finishing
[End]       - Decrease Finishing
[Insert]    - Increase Ball Control
[Delete]    - Decrease Ball Control
```

### On-Screen Display

```
Player Attributes Modifier
==========================

Heading        :  85 / 127 <--
Finishing      :  92 / 127
Ball Control   :  88 / 127

Controls:
[PgUp/PgDn]   : Heading
[Home/End]    : Finishing
[Ins/Del]     : Ball Control
```

---

## PlayerAttributesModifier_Extended.lua (Extended)

### Attributes Included

| Attribute | Offset | Bits | Range | Keys |
|-----------|--------|------|-------|------|
| **Heading** | 0x0C | 0-6 | 0-127 | Page Up / Page Down |
| **Finishing** | 0x08 | 7-13 | 0-127 | Home / End |
| **Ball Control** | 0x06 | 5-11 | 0-127 | Insert / Delete |
| **Offensive Awareness** | 0x03 | 0-6 | 0-127 | F1 / F2 |
| **Dribbling** | 0x05 | 6-12 | 0-127 | F3 / F4 |
| **Low Pass** | 0x09 | 6-12 | 0-127 | F5 / F6 |
| **Lofted Pass** | 0x0A | 5-11 | 0-127 | F7 / F8 |

### Controls

```
[Page Up/Down] - Heading
[Home/End]     - Finishing
[Insert/Delete]- Ball Control
[F1/F2]        - Offensive Awareness
[F3/F4]        - Dribbling
[F5/F6]        - Low Pass
[F7/F8]        - Lofted Pass
```

### On-Screen Display

```
Player Attributes Modifier (Extended)
======================================

Heading         :  85 / 127
Finishing       :  92 / 127
Ball Control    :  88 / 127
Off. Awareness  :  90 / 127 <--
Dribbling       :  87 / 127
Low Pass        :  85 / 127
Lofted Pass     :  83 / 127

Controls:
[PgUp/PgDn]   : Heading
[Home/End]    : Finishing
[Ins/Del]     : Ball Control
[F1/F2]       : Off. Awareness
[F3/F4]       : Dribbling
[F5/F6]       : Low Pass
[F7/F8]       : Lofted Pass
```

---

## Key Features

### ✅ Accelerating Input System

Hold any key longer for faster changes:

| Hold Duration | Multiplier | Change per Frame |
|---------------|------------|------------------|
| 0-1 seconds   | 1x         | ±1 |
| 1-3 seconds   | 2x         | ±2 |
| 3-5 seconds   | 5x         | ±5 |
| 5+ seconds    | 10x        | ±10 |

### ✅ Visual Feedback

- Current attribute being modified is marked with `<--`
- All values displayed in real-time
- Shows current value and maximum value

### ✅ Safe Bit Manipulation

- Preserves other attributes in the same byte
- Automatic value clamping (0-127)
- Handles attributes spanning multiple bytes

### ✅ Lua 5.1 Compatible

- No external dependencies
- Works with all PES 2021 modding frameworks
- Inline bit operations using math functions

---

## How to Add More Attributes

To add a new attribute, simply add an entry to the `ATTRIBUTES` table:

```lua
local ATTRIBUTES = {
    -- Existing attributes...
    
    your_new_attribute = {
        name = "Display Name",
        offset = 0xXX,           -- Memory offset from ptrPlayer
        bit_start = X,           -- Starting bit position (0-7)
        bit_length = X,          -- Number of bits (usually 7)
        max_value = 127,         -- Maximum value (2^bit_length - 1)
        keys = {KEY_XX, KEY_YY}  -- Increase/Decrease keys
    },
}
```

### Example: Adding "Speed" Attribute

```lua
speed = {
    name = "Speed",
    offset = 0x04,
    bit_start = 1,
    bit_length = 7,
    max_value = 127,
    keys = {KEY_F9, KEY_F10}  -- F9 to increase, F10 to decrease
}
```

Don't forget to:
1. Define the key constants at the top
2. Add the attribute to the sorted display list
3. Add the control hint in the overlay

---

## Available Attributes from Cheat Table

Here are more attributes you can add:

| Attribute | Offset | Bit Start | Bit Length |
|-----------|--------|-----------|------------|
| Height | 0x00 | 0 | 8 |
| Weight | 0x01 | 0 | 8 |
| Offensive Awareness | 0x03 | 0 | 7 |
| Dribbling | 0x05 | 6 | 7 |
| Ball Control | 0x06 | 5 | 7 |
| Finishing | 0x08 | 7 | 7 |
| Tight Possession | 0x08 | 0 | 7 |
| Low Pass | 0x09 | 6 | 7 |
| Lofted Pass | 0x0A | 5 | 7 |
| Heading | 0x0C | 0 | 7 |
| Defensive Awareness | 0x0D | 1 | 7 |
| Ball Winning | 0x0E | 2 | 7 |
| Kicking Power | 0x0F | 3 | 7 |
| Speed | 0x04 | 1 | 7 |
| Acceleration | 0x11 | 5 | 7 |
| Body Control | 0x12 | 6 | 7 |
| Physical Contact | 0x13 | 7 | 7 |
| Jump | 0x14 | 0 | 7 |
| Stamina | 0x16 | 2 | 7 |

---

## Usage Instructions

1. **Enable ptrPlayer** in Cheat Engine (from the .CT file)
2. **Load the Lua script** in your mod loader
3. **Select a player** in-game
4. **Press the appropriate keys** to modify attributes
5. **Watch the overlay** for real-time feedback

---

## Compatibility

| Script | BudgetSetter | PlayerHeadingSetter | PlayerAttributesModifier |
|--------|--------------|---------------------|--------------------------|
| **BudgetSetter** | ✅ | ✅ | ✅ |
| **PlayerHeadingSetter** | ✅ | ❌ (same hook) | ❌ (same hook) |
| **PlayerAttributesModifier** | ✅ | ❌ (same hook) | ❌ (same hook) |

**Note:** Only use ONE of the player attribute modifiers at a time (HeadingSetter, AttributesModifier, or AttributesModifier_Extended).

---

## Which Script Should I Use?

| Scenario | Recommended Script |
|----------|-------------------|
| Only need to modify heading | PlayerHeadingSetter.lua |
| Need 3-4 common attributes | PlayerAttributesModifier.lua |
| Want comprehensive control | PlayerAttributesModifier_Extended.lua |
| Building custom modifier | Use as template and customize |

---

## Troubleshooting

### Script doesn't work
- Make sure ptrPlayer script is enabled in Cheat Engine
- Verify you've selected a player in-game
- Check that no other player modifier is running

### Values don't change
- Ensure you're pressing the correct keys
- Check that the player is actually selected
- Verify the overlay shows the correct player data

### Overlay doesn't show
- Make sure `overlay_on` is registered
- Check that the mod loader supports overlays
- Verify the script initialized successfully

---

## Performance

Both scripts are highly optimized:
- ✅ Minimal memory footprint
- ✅ Fast bit operations
- ✅ No frame rate impact
- ✅ Single code cave shared across all attributes

