# Sider7 for PES 2021 - Technical Reference

## Overview
**Sider7** is a DLL injection and modding framework for PES 2021 (eFootball PES 2021 Season Update) that extends the game's capabilities through:
- **Live CPK file replacement** (virtual file system)
- **Lua scripting engine** with LuaJIT support
- **Memory manipulation** and runtime patching
- **In-game overlay system** for module control
- **Event-driven module architecture**

## Core Components

### 1. Main Files
- **sider.dll** - Core DLL that hooks into PES2021.exe
- **sider.exe** - Launcher executable
- **sider.ini** - Main configuration file
- **sider.log** - Runtime log file

### 2. Configuration System (sider.ini)

#### Key Settings:
```ini
[sider]
debug = 0                          # Debug mode
close.on.exit = 1                  # Close with game
start.minimized = 1                # Start minimized
start.game = "steam://rungameid/1259970"  # Auto-launch PES 2021
exe.name = "\PES2021.exe"          # Game executable

free.side.select = 1               # Free side selection
livecpk.enabled = 1                # Enable virtual file system
match-stats.enabled = 1            # Enable match statistics

lua.enabled = 1                    # Enable Lua scripting
luajit.ext.enabled = 1             # Enable LuaJIT extensions (FFI, etc.)
```

#### Live CPK System:
- Virtual file system that intercepts game file reads
- Redirects to custom content folders without modifying game files
- Multiple `cpk.root` entries define content directories
- Supports boots, faces, kits, stadiums, commentary, etc.

#### Lua Module Loading:
- Modules loaded via `lua.module = "path/to/module.lua"`
- Load order matters - earlier modules initialize first
- Commented modules (`;lua.module = ...`) are disabled

### 3. Overlay System

**Purpose**: In-game UI for controlling modules without leaving the game

**Configuration**:
```ini
overlay.enabled = 1
overlay.location = "top"           # or "bottom"
overlay.font = "Consolas"
overlay.vkey.toggle = 0x20         # [SPACE] - toggle overlay on/off
overlay.vkey.next-module = 0x31    # [1] - pass control to next module
overlay.vkey.prev-module = 0xc0    # [~] - pass control to previous module
```

**Critical Feature**: The overlay allows switching between ALL installed modules dynamically
- Each module can register `overlay_on` callback to display its UI
- Users cycle through modules using hotkeys
- Modules display status, settings, and accept input

## Lua Module Architecture

### Module Structure
Every Lua module follows this pattern:
```lua
local m = {}  -- module table

-- Module metadata
m.version = "1.0"

-- Event handlers
function m.init(ctx)
    -- Initialize module
    -- Register event callbacks
    ctx.register("event_name", callback_function)
end

function m.overlay_on(ctx)
    -- Return string to display in overlay
    return "Module Status: Active"
end

function m.key_down(ctx, vkey)
    -- Handle keyboard input
end

-- Return module table
return m
```

### Context Object (ctx)
Provided to all module functions, contains:
- `ctx.sider_dir` - Sider installation directory
- `ctx.home_team` / `ctx.away_team` - Team IDs
- `ctx.tournament_id` - Competition ID
- `ctx.match_info` - Match type info
- `ctx.kits` - Kit manipulation API
- `ctx.register(event, callback)` - Register event handlers

### Available Events
Modules can register for these events:
- `init` - Module initialization
- `overlay_on` - Overlay display (return UI string)
- `key_down` / `key_up` - Keyboard input
- `gamepad_input` - Gamepad input
- `set_teams` - Teams selected for match
- `after_set_conditions` - After match conditions set
- `livecpk_make_key` - Generate file key for virtual FS
- `livecpk_get_filepath` - Get replacement file path
- `livecpk_data_ready` - File data loaded
- `livecpk_rewrite` - Rewrite file data
- `trophy_rewrite` - Trophy/award events

### Global APIs Available to Modules
- `log(message)` - Write to sider.log
- `memory.read/write/pack/unpack` - Memory manipulation
- `memory.hex()` - Convert to hex string
- `zlib.compress/uncompress` - Compression utilities
- `audio.new()` - Audio playback
- `ffi` - LuaJIT FFI (when enabled)

## Module Categories

### Content Servers (File Replacement)
Replace game assets based on context (team, competition, etc.):
- **kserv.lua** - Kit server (team uniforms)
- **BallServer.lua** - Ball selection
- **StadiumServer.lua** - Stadium assignment
- **ScoreboardServer.lua** - Scoreboard graphics
- **RefKitServer.lua** - Referee kits
- **commentary-server.lua** - Commentary packs
- **FansServer.lua** - Fan/crowd assets
- **IntroServer.lua** - Match intro videos

Pattern: Map team/competition IDs to content folders via map.txt files

### Camera Modules
Adjust camera angles and behavior:
- **CommonCam.lua** - Common camera settings
- **BroadCastCam.lua** - Broadcast camera
- **StadiumCam.lua** - Stadium camera
- **ReplayCam.lua** - Replay camera
- **DynamicWideCam.lua** - Dynamic wide camera
- **FanViewCam.lua** - Fan view camera
- **PenaltyCam.lua** - Penalty camera
- **VerticalCam.lua** - Vertical camera

Pattern: Memory patching of camera parameters with overlay controls

### Gameplay Modifiers
- **Dynamic_Difficulty.lua** - Team boost values
- **AI_Tweaks.lua** - AI behavior modifications
- **awaygoals.lua** - Disable away goals rule
- **Custom Euro and AFC CL.lua** - Competition modifications

### Utility Modules
- **lib/CommonLib.lua** - Shared utilities (team/competition mapping)
- **lib/nesalib.lua** - Camera helper library
- **env.lua** - Environment inspection
- **etrace.lua** - Event tracing

## Critical Implementation Rules

### ⚠️ OVERLAY SYSTEM - NEVER MODIFY OR DELETE
**The overlay functionality is CRITICAL and must NEVER be overridden or deleted:**

1. **Core Overlay Mechanism** (sider.ini lines 127-147):
   - `overlay.enabled = 1` - Must remain enabled
   - `overlay.vkey.toggle` - Toggle overlay visibility
   - `overlay.vkey.next-module` - Switch to next module
   - `overlay.vkey.prev-module` - Switch to previous module

2. **Module Switching System**:
   - Users MUST be able to cycle through ALL installed modules
   - Each module's `overlay_on()` function provides its UI
   - Hotkeys [SPACE], [1], and [~] control overlay navigation
   - This is the PRIMARY way users interact with multiple mods simultaneously

3. **Why This Matters**:
   - Multiple modules run concurrently (30+ modules in this setup)
   - Users need to access each module's settings during gameplay
   - Removing overlay breaks user control of all modules
   - No alternative UI exists for runtime module configuration

4. **Protected Code Patterns**:
   ```lua
   -- In modules: NEVER remove or break this pattern
   function m.overlay_on(ctx)
       return "Module info and controls"
   end

   function m.key_down(ctx, vkey)
       -- Handle module-specific keys
   end

   ctx.register("overlay_on", m.overlay_on)
   ctx.register("key_down", m.key_down)
   ```

5. **When Adding/Modifying Modules**:
   - ✅ DO: Add new overlay content to existing `overlay_on()` functions
   - ✅ DO: Add new key handlers to existing `key_down()` functions
   - ✅ DO: Document new hotkeys in overlay display string
   - ❌ DON'T: Remove `overlay_on` or `key_down` registrations
   - ❌ DON'T: Break the overlay display string format
   - ❌ DON'T: Interfere with reserved overlay hotkeys (SPACE, 1, ~)

### Module Development Guidelines

1. **File Organization**:
   - Main modules in `/modules/` directory
   - Shared libraries in `/modules/lib/`
   - Module-specific content in `/content/module-name/`
   - Configuration files: `config.ini`, `map.txt`, etc.

2. **Content Server Pattern**:
   ```lua
   -- Map files: map_teams.txt, map_competitions.txt
   -- Format: id,folder_name
   -- Example: 110,Real_Madrid

   function make_key(ctx, filename)
       if selected_folder then
           return selected_folder .. "\\" .. filename
       end
   end

   function get_filepath(ctx, filename, key)
       if key then
           return content_root .. key
       end
   end
   ```

3. **Memory Patching**:
   - Use pattern scanning to find addresses (game updates change offsets)
   - Cache found addresses to disk for performance
   - Always verify patches applied successfully
   - Log all memory operations for debugging

4. **Error Handling**:
   - Check file existence before opening
   - Validate data before memory writes
   - Provide fallbacks for missing content
   - Log errors clearly for troubleshooting

## Common Module Workflows

### Content Server Module
1. Load configuration and mapping files
2. Register for `set_teams` or `after_set_conditions` events
3. Determine which content to use based on team/competition
4. Register `livecpk_make_key` and `livecpk_get_filepath` to redirect files
5. Provide overlay UI showing current selection
6. Allow hotkey reloading of map files

### Camera Module
1. Find camera parameter addresses via pattern scanning
2. Load settings from config file or defaults
3. Apply settings to memory
4. Register overlay UI with current values
5. Register key/gamepad handlers for real-time adjustment
6. Save modified settings back to config

### Gameplay Modifier
1. Find game logic addresses
2. Patch instructions or values
3. Provide overlay toggle/status
4. Allow runtime enable/disable

## File Formats

### Map Files (map.txt, map_teams.txt, map_competitions.txt)
```
# Comment lines start with #
team_id,folder_name
110,Real_Madrid
111,Barcelona
```

### Config Files (config.ini)
```ini
[Section Name]
key=value
another_key=123
# Comments with semicolon or hash
```

### Module Loading Order
Order in sider.ini matters:
1. Common libraries first (CommonLib.lua, nesalib.lua)
2. Core functionality modules
3. Content servers
4. Camera modules
5. Gameplay modifiers
6. Utility/debug modules last

## Debugging

### Log File (sider.log)
- All `log()` calls write here
- Check for initialization errors
- Verify file paths and content loading
- Monitor memory patch success

### Common Issues
- **Module not loading**: Check sider.ini syntax, file path
- **Content not appearing**: Verify map files, folder structure, file names
- **Overlay not showing**: Check module's `overlay_on()` return value
- **Crashes**: Memory patches may be wrong for game version

## Version Compatibility
- **Sider Version**: 7.0.2.0+
- **Game Version**: PES 2021 (eFootball PES 2021 Season Update)
- **LuaJIT**: Built-in, enable with `luajit.ext.enabled = 1`

## Resources
- Module documentation in `/modules/docs/`
- Example modules: `audiodemo.lua`, `overdemo.lua`, `env.lua`
- Community: Evo-Web forums, PES modding communities

