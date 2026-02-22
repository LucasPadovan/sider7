# Module Status Display

## Overview

**module-status.lua** is a utility module that displays all installed Sider7 modules organized by category when the game starts. It provides a quick overview of your modding setup.

## Features

✅ **Auto-Display at Startup**
- Automatically shows when the game loads
- Displays for 15 seconds then auto-hides
- Non-intrusive startup information

✅ **Organized by Category**
- Groups modules by their functional category
- Shows module count per category
- Easy to scan and verify your setup

✅ **Status Indicators**
- ✓ LOADED - Module successfully loaded
- ✗ ERROR - Module failed to load (with error message)
- Total module count and error count

✅ **Visual Formatting**
- Box-drawing characters for clean presentation
- Category headers with emoji icons
- Hierarchical display structure

## Display Format

```
🔧 UTILITY: System | Module Status v1.0
══════════════════════════════════════════════════════════════════════

╔═══════════════════════════════════════════════════════════════════╗
║              SIDER7 MODULE STATUS - INSTALLED MODULES             ║
╚═══════════════════════════════════════════════════════════════════╝

┌─ 📚 LIBRARIES (2 modules)
│
│  ✓ LOADED CommonLib
│  ✓ LOADED nesalib

┌─ 🎮 GAMEPLAY (2 modules)
│
│  ✓ LOADED Dynamic_Difficulty
│  ✓ LOADED AI_Tweaks

┌─ 🎨 CONTENT: Kits (5 modules)
│
│  ✓ LOADED kitglobal
│  ✓ LOADED kserv
│  ✓ LOADED RefKitServer
│  ✓ LOADED BibServer
│  ✓ LOADED SleeveBadge-ArmbandServer

... (more categories)

──────────────────────────────────────────────────────────────────────
TOTAL: 45 modules loaded | 0 errors
Auto-hiding in 12 seconds... (Press SPACE to toggle overlay)
```

## How It Works

### 1. Startup Detection
- Monitors `livecpk_data_ready` event
- Triggers on first load of `CmnUpdateDayEnd.json` (menu system)
- Sets 15-second timer for auto-hide

### 2. Module Discovery
- Reads `sider.ini` at initialization
- Parses category comments and module entries
- Builds organized module registry

### 3. Display Logic
- Shows overlay automatically for 15 seconds
- Can be toggled manually with SPACE key
- Can cycle through modules with 1/~ keys

## Categories Tracked

1. **📚 LIBRARIES** - Core libraries (CommonLib, nesalib)
2. **🎮 GAMEPLAY** - Gameplay modifications
3. **🎨 CONTENT: Competition** - Competition mods
4. **🎨 CONTENT: Kits** - Kit servers
5. **🎨 CONTENT: Equipment** - Balls, nets
6. **🎨 CONTENT: Stadium** - Stadium servers
7. **🎨 CONTENT: Audio** - Commentary, goal songs
8. **🎨 CONTENT: Presentation** - Intros, cutscenes, trophies
9. **📹 CAMERA** - Camera modules
10. **🔧 UTILITY** - Debug and utility tools

## Configuration

### Auto-Hide Duration
Edit the module to change auto-hide time:
```lua
local AUTO_HIDE_SECONDS = 15  -- Change to desired seconds
```

### Startup Trigger File
The module triggers on this file load:
```lua
if filename == "common\\script\\flow\\Common\\CmnUpdateDayEnd.json" then
```

You can change this to trigger on a different file if needed.

## Usage

### Installation
1. Module is already installed in `modules/module-status.lua`
2. Already added to `sider.ini` in the UTILITIES section
3. Will activate automatically on next game launch

### Manual Control
- **SPACE** - Toggle overlay on/off
- **1** - Cycle to next module's overlay
- **~** - Cycle to previous module's overlay

### Viewing Anytime
Even after auto-hide, you can:
1. Press SPACE to show overlay
2. Press 1 or ~ to cycle to Module Status
3. View the current module list

## Technical Details

### File Structure
```
modules/
  module-status.lua          # Main module file
MODULE_STATUS_README.md      # This documentation
sider.ini                    # Module registered here
```

### Dependencies
- None (standalone module)
- Uses standard Sider7 APIs only

### Performance
- Minimal overhead (only parses sider.ini once at startup)
- No runtime performance impact
- Auto-hides to avoid clutter

## Future Enhancements

Possible improvements:
- Detect actual module load errors from sider.log
- Show module versions
- Display module hotkeys/controls
- Export module list to file
- Show disabled modules (commented in sider.ini)

## Troubleshooting

**Module doesn't show at startup:**
- Check that `lua.module = "module-status.lua"` is in sider.ini
- Verify the module file exists in `modules/` folder
- Check sider.log for initialization errors

**Shows wrong modules:**
- Module reads sider.ini directly
- Make sure sider.ini is properly formatted
- Category comments must match expected format

**Auto-hide not working:**
- Timer uses `os.time()` and `os.difftime()`
- Should work on all platforms
- Check sider.log for timing-related errors

## Credits

Created for PES 2021 Sider7 modding framework
Version 1.0 - 2025

