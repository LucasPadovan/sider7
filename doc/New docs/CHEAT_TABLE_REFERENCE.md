# PES 2021 Cheat Table (v21.1.0) - Technical Reference

## Overview
This is a **Cheat Engine Table (.CT)** file created by **Aranaktu** for PES 2021. It provides runtime memory editing capabilities for modifying player attributes, gameplay mechanics, and career mode features during gameplay.

**Version**: 21.1.0  
**Author**: Aranaktu (https://www.patreon.com/xAranaktu)  
**Tool Required**: Cheat Engine 7.0+

## What is Cheat Engine?
Cheat Engine is a memory scanner/debugger that allows you to:
- Scan and modify game memory in real-time
- Create scripts that automatically find and patch memory addresses
- Use AOB (Array of Bytes) scanning to find code patterns regardless of ASLR

## Core Capabilities

### 1. Player Editor
**Pointer**: `ptrPlayer` (dynamically found via AOB scan)

Allows editing of:
- **Player Identity**:
  - Player ID
  - Player Name (15 chars)
  - Name on Strip (Club)
  - Name on Strip (National Team)
  - Commentary ID
  - Nationality (200+ countries)
  - Team ID
  - League ID

- **Physical Attributes**:
  - Height
  - Weight
  - Age
  - Preferred Foot
  - Weak Foot Usage (1-4)
  - Weak Foot Accuracy (1-4)

- **Player Skills** (all 0-99 scale):
  - Offensive Awareness
  - Ball Control
  - Dribbling
  - Tight Possession
  - Low Pass
  - Lofted Pass
  - Finishing
  - Heading
  - Place Kicking
  - Curl
  - Speed
  - Acceleration
  - Kicking Power
  - Jump
  - Physical Contact
  - Balance
  - Stamina
  - Defensive Awareness
  - Ball Winning
  - Aggression
  - GK Awareness
  - GK Catching
  - GK Clearing
  - GK Reflexes
  - GK Reach

- **Playing Styles**:
  - Positions (GK, CB, LB, RB, DMF, CMF, AMF, LWF, RWF, SS, CF)
  - Playing Style (Prolific Winger, Fox in the Box, Target Man, etc.)
  - COM Playing Styles (multiple slots)

- **Team Role**:
  - Role Type (Youth Prospect, Protégé, Team Player, Playmaker, Star Player, Leader, etc.)
  - Role Level
  - Team Player ↔ Lone Wolf slider
  - Passion ↔ Composure slider
  - Aggression ↔ Calmness slider

- **Match Status**:
  - Stamina Bar (current stamina)
  - Form Arrow (blinking/static)
  - Condition rating

### 2. Career Mode / Master League
**Pointer**: `ptrBudget` (dynamically found via AOB scan)

Allows editing of:
- **Transfer Budget** (unlimited money)
- **Salary Budget** (wage cap)

### 3. Training Mode
**Pointer**: `ptrFocusPoints` (dynamically found via AOB scan)

Allows editing of:
- **Focus Points** (training currency)

### 4. Gameplay Cheats
**Pointer**: `MatchTime` (dynamically found via AOB scan)

Features:
- **Match Time Control**:
  - View/edit current match time
  - End current half instantly
  - Reset timer
  
- **Unlimited Stamina**:
  - Players never get tired
  - Stamina locked at maximum

## Technical Architecture

### Memory Address Resolution

**Does it need PES2021.exe process memory addresses?**
- ✅ **YES** - The cheat table REQUIRES the PES2021.exe process to be running
- It uses **AOB (Array of Bytes) scanning** to find code patterns in PES2021.exe
- Addresses are **dynamic** and found at runtime (ASLR-safe)

### AOB Scanning Pattern
```assembly
aobscanmodule(INJECT_ptrPlayer, PES2021.exe, CB B8 02 00 00 00 0F 1F 40 00 66 0F 1F 84 00 00 00 00 00 0F 10 02 0F 11 01)
```

This scans the PES2021.exe module for a unique byte pattern and creates an injection point.

### How It Works
1. **Scan Phase**: Cheat Engine searches PES2021.exe memory for unique byte patterns
2. **Injection Phase**: Inserts custom assembly code at found locations
3. **Pointer Capture**: Code hooks capture pointers to game structures (player data, budget, etc.)
4. **Symbol Registration**: Pointers registered as symbols (e.g., `ptrPlayer`)
5. **Offset Access**: Child entries use offsets from base pointer (e.g., `ptrPlayer+0x30` = Player ID)

### Example: Player Pointer Injection
```assembly
newmem:
  cmp eax, 2
  jne code
  mov [ptrPlayer], rdx    // Capture player data pointer

code:
  movups xmm0,[rdx]
  movups [rcx],xmm0
  jmp return
```

This intercepts the game's player data copy routine and captures the pointer.

## Sider7 Integration Analysis

### Process Compatibility

**Q: Does the Cheat Table work with Sider7?**
- ⚠️ **PARTIALLY COMPATIBLE** - They target different processes

**Q: Does it need the default PES2021.exe process memory address?**
- ✅ **YES** - The cheat table specifically scans `PES2021.exe` module
- All AOB scans use: `aobscanmodule(name, PES2021.exe, pattern)`
- It MUST attach to the PES2021.exe process

**Q: Do we have that memory address from sider7.exe?**
- ❌ **NO** - Sider7.exe is a LAUNCHER, not the game process
- Sider7.exe launches PES2021.exe, then sider.dll injects into it
- The actual game runs as **PES2021.exe** process
- Cheat Engine must attach to **PES2021.exe**, NOT sider7.exe

### Process Architecture

```
User launches sider.exe
    ↓
sider.exe launches PES2021.exe (via Steam or direct)
    ↓
sider.dll injects into PES2021.exe process
    ↓
PES2021.exe runs with sider.dll loaded
    ↓
Cheat Engine attaches to PES2021.exe process
```

**Key Points**:
1. Sider7 and Cheat Table both modify the SAME process (PES2021.exe)
2. Sider7 uses DLL injection (persistent hooks)
3. Cheat Table uses memory scanning and code injection (runtime patches)
4. They can coexist but may conflict if modifying the same memory regions

### What Can We Use from Sider7 in the Cheat Table?

**Direct Usage**: ❌ **NONE**
- Cheat Table cannot directly access Sider7's Lua environment
- Cheat Table cannot call Sider7 functions
- They operate in separate memory spaces within the same process

**Indirect Compatibility**:
- ✅ Both can modify player attributes (but use different methods)
- ✅ Both can patch game code (but target different locations)
- ✅ Both can intercept file loading (Sider via livecpk, CE via memory)

### What Can We Use from Cheat Table in Sider7?

**Potential Integration Points**:

1. **Memory Addresses** (if exposed):
   - Cheat Table finds addresses via AOB scanning
   - Sider7 Lua modules can use `memory.read/write` with those addresses
   - Could share discovered pointers (e.g., `ptrPlayer`)

2. **AOB Patterns**:
   - Cheat Table's AOB patterns could be reused in Sider7 Lua
   - Example: Use same pattern in Lua to find player data pointer
   ```lua
   local pattern = "CB B8 02 00 00 00 0F 1F 40 00 66 0F 1F 84 00 00 00 00 00 0F 10 02 0F 11 01"
   local addr = memory.search_process(pattern)
   ```

3. **Structure Offsets**:
   - Cheat Table documents player data structure offsets
   - Sider7 can use these offsets for memory manipulation
   - Example: Player ID at `ptrPlayer+0x30`

### Practical Use Cases

#### Use Case 1: Player Attribute Modification
**Cheat Table Approach**:
- Enable "Edit Player" script
- Manually edit attributes in Cheat Engine GUI
- Changes apply immediately

**Sider7 Approach**:
- Create Lua module that patches player data
- Use memory.write() with discovered addresses
- Automate changes based on game events

**Best Practice**: Use Cheat Table for one-time edits, Sider7 for automated/dynamic changes

#### Use Case 2: Gameplay Modifications
**Cheat Table Approach**:
- Unlimited stamina via code injection
- Match time control via memory editing

**Sider7 Approach**:
- Dynamic difficulty adjustment (already exists)
- AI tweaks (already exists)
- Camera modifications (already exists)

**Best Practice**: Use Sider7 for gameplay mods (more stable), Cheat Table for quick cheats

#### Use Case 3: Career Mode
**Cheat Table Approach**:
- Unlimited budget via memory editing
- Focus points modification

**Sider7 Approach**:
- Currently no career mode modules
- Could create Lua module using Cheat Table's discovered addresses

**Best Practice**: Use Cheat Table for career mode (no Sider7 alternative yet)

## Limitations

### What the Cheat Table CANNOT Do

1. **File Replacement**:
   - ❌ Cannot replace kits, balls, stadiums, faces
   - ✅ Sider7's livecpk system handles this

2. **Persistent Changes**:
   - ❌ Changes lost when game restarts
   - ❌ Cannot modify game files permanently
   - ✅ Sider7 modules persist across sessions

3. **Event-Driven Logic**:
   - ❌ No event system (set_teams, after_set_conditions, etc.)
   - ❌ Cannot react to game events automatically
   - ✅ Sider7 has full event system

4. **Content Management**:
   - ❌ No mapping system (team → content)
   - ❌ No configuration files
   - ✅ Sider7 has map.txt, config.ini systems

5. **Overlay UI**:
   - ❌ No in-game overlay (must alt-tab to Cheat Engine)
   - ✅ Sider7 has built-in overlay system

### What Sider7 CANNOT Do (but Cheat Table Can)

1. **Direct Player Editing**:
   - ❌ No built-in player editor module
   - ✅ Cheat Table has comprehensive player editor

2. **Career Mode Cheats**:
   - ❌ No budget/money modules
   - ✅ Cheat Table has budget editor

3. **Training Mode**:
   - ❌ No training focus points module
   - ✅ Cheat Table has focus points editor

4. **Match Time Control**:
   - ❌ No time manipulation (only match.minutes setting)
   - ✅ Cheat Table can end half/reset timer instantly

## Conflict Risks

### Potential Conflicts Between Sider7 and Cheat Table

1. **Memory Region Overlap**:
   - If both modify same player attributes simultaneously
   - **Solution**: Use one or the other for player editing

2. **Code Injection Conflicts**:
   - If both hook the same game functions
   - **Solution**: Disable conflicting Sider7 modules when using CE

3. **Stability Issues**:
   - Multiple code injections can cause crashes
   - **Solution**: Test compatibility carefully

### Safe Combinations

✅ **Safe to use together**:
- Sider7 content servers (kits, balls, stadiums) + CE player editor
- Sider7 camera modules + CE gameplay cheats
- Sider7 commentary server + CE career mode cheats

⚠️ **Use with caution**:
- Sider7 Dynamic_Difficulty + CE player attributes
- Sider7 AI_Tweaks + CE unlimited stamina

❌ **Likely to conflict**:
- Both modifying same memory addresses simultaneously
- Multiple hooks on same game function

## Recommendations

### For Player Editing
- **Use**: Cheat Table (comprehensive, GUI-based)
- **Alternative**: Create Sider7 Lua module using CT's discovered offsets

### For Content Replacement
- **Use**: Sider7 (designed for this, persistent)
- **Alternative**: None (CE cannot replace files)

### For Gameplay Mods
- **Use**: Sider7 (stable, event-driven, automated)
- **Alternative**: CE for quick one-off cheats

### For Career Mode
- **Use**: Cheat Table (only option currently)
- **Future**: Create Sider7 module using CT's address patterns

## Creating Sider7 Modules from Cheat Table Data

### Example: Player Editor Module

```lua
-- player-editor.lua
local m = {}

-- Use AOB pattern from Cheat Table
local player_pattern = "CB B8 02 00 00 00 0F 1F 40 00 66 0F 1F 84 00 00 00 00 00 0F 10 02 0F 11 01"
local player_ptr = nil

-- Offsets from Cheat Table
local OFFSET_PLAYER_ID = 0x30
local OFFSET_PLAYER_NAME = 0x38
local OFFSET_SPEED = 0x?? -- (would need to find from CT)

function m.init(ctx)
    -- Find player pointer using CT's pattern
    -- (would need memory.search_process or similar)

    ctx.register("overlay_on", m.overlay_on)
    ctx.register("key_down", m.key_down)
end

function m.overlay_on(ctx)
    if player_ptr then
        local player_id = memory.unpack("u32", memory.read(player_ptr + OFFSET_PLAYER_ID, 4))
        return string.format("Player ID: %d | Press [E] to edit", player_id)
    end
    return "Player Editor: No player selected"
end

return m
```

This approach combines Cheat Table's reverse engineering with Sider7's automation capabilities.

## Summary

| Feature | Cheat Table | Sider7 | Best Choice |
|---------|-------------|--------|-------------|
| Player Editing | ✅ Full GUI | ❌ None | **Cheat Table** |
| Career Mode | ✅ Budget/Points | ❌ None | **Cheat Table** |
| Content Replacement | ❌ None | ✅ Full System | **Sider7** |
| Gameplay Mods | ⚠️ Manual | ✅ Automated | **Sider7** |
| Camera Control | ❌ None | ✅ Full Control | **Sider7** |
| Persistence | ❌ Session Only | ✅ Permanent | **Sider7** |
| In-Game UI | ❌ Alt-Tab Required | ✅ Overlay | **Sider7** |
| Process Target | PES2021.exe | PES2021.exe | Both Compatible |

**Conclusion**: Cheat Table and Sider7 are complementary tools. Use Cheat Table for direct memory editing and career mode cheats. Use Sider7 for content mods, gameplay automation, and persistent changes. They can coexist safely if used for different purposes.

