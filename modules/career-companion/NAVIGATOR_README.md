# Player Attributes Navigator - Quick Start Guide

## 🎯 What is This?

**PlayerAttributesNavigator.lua** is a simple, extensible script that lets you modify **all 19 player attributes** using just **4 keys**!

## 🎮 Controls

| Key | Action |
|-----|--------|
| **Page Up** ⬆️ | Navigate to previous attribute |
| **Page Down** ⬇️ | Navigate to next attribute |
| **Home** ➕ | Increase current attribute |
| **End** ➖ | Decrease current attribute |

## ✨ Key Features

- ✅ **19 attributes** accessible with just 4 keys
- ✅ **Navigate** through attributes with PgUp/PgDn
- ✅ **Modify** selected attribute with Home/End
- ✅ **Visual indicator** (`<--`) shows current selection
- ✅ **Accelerating input** - hold longer for faster changes
- ✅ **Easy to extend** - just add to the attribute map
- ✅ **Lua 5.1 compatible** - no dependencies

## 📋 Available Attributes

1. Height (0-255 cm)
2. Weight (0-255 kg)
3. Offensive Awareness (0-127)
4. Speed (0-127)
5. Dribbling (0-127)
6. Ball Control (0-127)
7. Tight Possession (0-127)
8. Finishing (0-127)
9. Low Pass (0-127)
10. Lofted Pass (0-127)
11. Heading (0-127)
12. Defensive Awareness (0-127)
13. Ball Winning (0-127)
14. Kicking Power (0-127)
15. Acceleration (0-127)
16. Body Control (0-127)
17. Physical Contact (0-127)
18. Jump (0-127)
19. Stamina (0-127)

## 🚀 How to Use

1. **Enable ptrPlayer** in Cheat Engine (from the .CT file)
2. **Load PlayerAttributesNavigator.lua** in your mod loader
3. **Select a player** in-game
4. **Press Page Up/Down** to navigate through attributes
5. **Press Home/End** to modify the selected attribute
6. **Watch the overlay** for real-time feedback

## 📺 Example

```
Player Attributes Navigator
============================

Height                :  180 / 255
Weight                :   75 / 255
Offensive Awareness   :   85 / 127
Speed                 :   88 / 127 <--  ← Currently selected
Dribbling             :   87 / 127
Ball Control          :   90 / 127
...

Controls:
[Page Up/Down] : Navigate attributes
[Home/End]     : Increase/Decrease value
```

## ⚡ Accelerating Input

Hold **Home** or **End** longer for faster changes:

| Hold Time | Speed | Change per Press |
|-----------|-------|------------------|
| 0-1 sec   | 1x    | ±1 |
| 1-3 sec   | 2x    | ±2 |
| 3-5 sec   | 5x    | ±5 |
| 5+ sec    | 10x   | ±10 |

## 🔧 Adding More Attributes

To add a new attribute, edit the `ATTRIBUTE_MAP` table in the script:

```lua
local ATTRIBUTE_MAP = {
    -- Existing attributes...
    
    {
        id = "your_attribute",
        name = "Your Attribute Name",
        offset = 0xXX,        -- Memory offset
        bit_start = X,        -- Starting bit (0-7)
        bit_length = X,       -- Number of bits
        max = XXX             -- Maximum value
    },
}
```

See **ATTRIBUTE_MAP_REFERENCE.md** for complete details.

## 📚 Documentation Files

- **NAVIGATOR_README.md** (this file) - Quick start guide
- **ATTRIBUTE_MAP_REFERENCE.md** - Complete technical reference
- **ATTRIBUTE_MAP.txt** - Quick reference card

## ⚠️ Compatibility

| Can Run Together? | BudgetSetter | PlayerAttributesNavigator |
|-------------------|--------------|---------------------------|
| **BudgetSetter** | ✅ | ✅ Yes |
| **PlayerHeadingSetter** | ✅ | ❌ No (same hook) |
| **PlayerAttributesModifier** | ✅ | ❌ No (same hook) |

**Note:** Only use ONE player attribute modifier at a time.

## 🆚 Why Use Navigator Instead of Other Scripts?

### Old Approach (PlayerAttributesModifier_Extended.lua)
- ❌ Limited to 7 attributes
- ❌ Uses 14 keys (PgUp/PgDn, Home/End, Ins/Del, F1-F8)
- ❌ Hard to remember which key does what
- ❌ Difficult to add more attributes

### New Approach (PlayerAttributesNavigator.lua)
- ✅ **19 attributes** (easily expandable)
- ✅ Only **4 keys** total
- ✅ Simple navigation interface
- ✅ Just add to the map to extend

## 🐛 Troubleshooting

### Script doesn't load
- Make sure ptrPlayer is enabled in Cheat Engine
- Verify the .CT file is loaded

### Can't navigate attributes
- Press **Page Up/Down** (not Home/End)
- Check the overlay shows the `<--` marker moving

### Values don't change
- Press **Home/End** (not Page Up/Down)
- Make sure a player is selected in-game
- Verify the attribute is highlighted with `<--`

### Overlay doesn't show
- Check your mod loader supports overlays
- Verify the script initialized successfully

## 💡 Tips

1. **Navigate first, then modify** - Use PgUp/PgDn to find the attribute, then Home/End to change it
2. **Hold for speed** - Hold Home/End for 5+ seconds to change values by 10 per press
3. **Watch the overlay** - The `<--` marker always shows which attribute you're modifying
4. **Easy to extend** - Found a new attribute? Just add it to the map!

## 🎓 Advanced Usage

### Creating Attribute Presets

You can create multiple versions of the script with different starting positions:

```lua
-- Start at Speed (index 4)
local current_index = 4

-- Start at Finishing (index 8)
local current_index = 8
```

### Filtering Attributes

Create specialized versions with only certain attributes:

```lua
-- Offensive attributes only
local ATTRIBUTE_MAP = {
    {id = "offensive_awareness", ...},
    {id = "finishing", ...},
    {id = "dribbling", ...},
    -- etc.
}
```

### Custom Key Bindings

Change the keys to your preference:

```lua
local KEY_PAGEUP   = 0x21  -- Change to any VK code
local KEY_PAGEDOWN = 0x22
local KEY_HOME     = 0x24
local KEY_END      = 0x23
```

## 📖 Related Files

- **PlayerAttributesNavigator.lua** - The main script
- **ATTRIBUTE_MAP.txt** - Quick reference for all attributes
- **ATTRIBUTE_MAP_REFERENCE.md** - Detailed technical documentation
- **BitOps_Lua51.lua** - Bit operations library (optional)

## 🙏 Credits

Based on the BudgetSetter template and cheat table analysis from PES 2021 modding community.

---

**Enjoy modifying your players! ⚽**

