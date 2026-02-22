# Sider7 Modules with Overlay Support

Complete list of all modules that use the overlay system and what they display.

---

## 📚 **LIBRARIES & COMMON FUNCTIONS**

*No overlay modules in this category*

---

## 🎮 **GAMEPLAY MODIFICATIONS**

### Dynamic_Difficulty.lua ✅ ENABLED
**Displays:** Team boost values (0-5) for both teams, controls to adjust difficulty
**Controls:** [9][0] decrease/increase value1, [-][+] for value2

### AI_Tweaks.lua ✅ ENABLED
**Displays:** Refresh prompt for AI values
**Controls:** [0] to refresh values from AI_Tweaks.ini

### awaygoals.lua ❌ DISABLED
**Displays:** Away goals rule status (ON/OFF), toggle control
**Controls:** Toggle away goals rule

---

## 🎨 **CONTENT SERVERS**

### Custom Euro and AFC CL.lua ✅ ENABLED
**Displays:** Competition information and status
**Controls:** Various competition-specific controls

### kitglobal.lua ✅ ENABLED
**Displays:** Global kit settings and configurations
**Controls:** Kit configuration controls

### kserv.lua ✅ ENABLED
**Displays:** 
- Edit mode: Team ID, kit path, editor status, menu controls
- Match mode: Tournament ID, home/away team kits, switch controls
**Controls:** [2] Editor toggle, [3] Next menu page, [6][7] Switch kits, [9] PL/GK mode, [0] Reload map

### RefKitServer.lua ✅ ENABLED
**Displays:** Version, manual/auto mode status, current referee kit with preview image
**Controls:** [0] Reload map, [9] Toggle manual/auto, [PageUp][PageDn] Select kit, [7] Set favorite, [8] Use favorite, [DEL] Clear messages

### BibServer.lua ✅ ENABLED
**Displays:** Training bib assignment by tournament
**Controls:** (Automatic assignment)

### SleeveBadge-ArmbandServer.lua ✅ ENABLED
**Displays:** Sleeve badge and armband assignment
**Controls:** (Automatic assignment)

### BallServer.lua ✅ ENABLED
**Displays:** Ball selection info, weather/season, ball preview image, search functionality
**Controls:** [0] Reload map, [9] Toggle manual/auto, [PageUp][PageDn] Select ball, [7] Set favorite, [8] Use favorite, [/] Search, [DEL] Clear messages

### Nets-Server.lua ✅ ENABLED
**Displays:** Net assignment information
**Controls:** Net selection controls

### StadiumServer.lua ✅ ENABLED
**Displays:** Stadium info, weather settings (time/weather/effects/season), stadium preview image, search
**Controls:** [0] Reload map, [9] Toggle manual/auto, [PageUp][PageDn] Select stadium, [7] Set favorite, [8] Use favorite, [/] Search, Weather controls

### ScoreboardServer.lua ✅ ENABLED
**Displays:** Version, manual/auto mode, current scoreboard with preview image
**Controls:** [0] Reload map, [9] Toggle manual/auto, [PageUp][PageDn] Select scoreboard, [7] Set favorite, [8] Use favorite, [DEL] Clear messages

### P4ScoreboardServer.lua ✅ ENABLED
**Displays:** PES 4 style scoreboard info with preview image
**Controls:** Same as ScoreboardServer

### ScoreboardServer_.lua ❌ DISABLED
**Displays:** Alternative scoreboard server (same as ScoreboardServer)
**Controls:** Same as ScoreboardServer

### IntroServer.lua ✅ ENABLED
**Displays:** Tournament ID, match info, leg, intro file, home/away teams, intro folder being used
**Controls:** (Automatic assignment)

### commentary-server.lua ✅ ENABLED
**Displays:** Mode (random-match/random-session/competition/manual), user language, override language, selected commentary pack
**Controls:** [F10] Menu, [F1] Random-match mode, [F2] Random-session mode, [F3] Competition mode, [F4] Manual mode, [ESC] Back

### MenuServer.lua ✅ ENABLED
**Displays:** Menu background/music assignment
**Controls:** (Automatic assignment)

### randomMenu.lua ✅ ENABLED
**Displays:** Random menu selection info
**Controls:** (Automatic random selection)

### GoalSongServer.lua ❌ DISABLED
**Displays:** Goal song settings with adjustable parameters
**Controls:** [9][0] Choose setting, [-][+] Modify value

### CutScenes.lua ❌ DISABLED
**Displays:** Cutscene mapping info, reload status
**Controls:** Reload map, clear messages

### trophy.lua ❌ NOT LOADED (overlay commented out)
**Displays:** Trophy server version, reload control
**Controls:** [0] Reload map

---

## 📹 **CAMERA MODIFICATIONS**

### CommonCam.lua ✅ ENABLED
**Displays:** Camera settings (Zoom, Height, Angle, Pitch) with current values
**Controls:** [9][0] Choose setting, [-][+] Modify value, [8] Restore defaults, Gamepad RS

### BroadCastCam.lua ✅ ENABLED
**Displays:** Broadcast camera settings with current values
**Controls:** [9][0] Choose setting, [-][+] Modify value, [8] Restore defaults, Gamepad RS

### DynamicWideCam.lua ✅ ENABLED
**Displays:** Dynamic wide camera settings (Zoom, Height, Angle)
**Controls:** [9][0] Choose setting, [-][+] Modify value, [8] Restore defaults, Gamepad RS

### FanViewCam.lua ✅ ENABLED
**Displays:** Fan view camera settings (Zoom, Height, Angle)
**Controls:** [9][0] Choose setting, [-][+] Modify value, [8] Restore defaults, Gamepad RS

### PenaltyCam.lua ✅ ENABLED
**Displays:** Penalty camera settings
**Controls:** [9][0] Choose setting, [-][+] Modify value, [8] Restore defaults, Gamepad RS

### ReplayCam.lua ✅ ENABLED
**Displays:** Replay camera settings (Height cam0/cam3, Zoom)
**Controls:** [9][0] Choose setting, [-][+] Modify value, [8] Restore defaults, Gamepad RS

### StadiumCam.lua ✅ ENABLED
**Displays:** Stadium camera settings (Height, Zoom, Angle, Pitch)
**Controls:** [9][0] Choose setting, [-][+] Modify value, [8] Restore defaults, Gamepad RS

### VerticalCam.lua ✅ ENABLED
**Displays:** Vertical camera settings
**Controls:** [9][0] Choose setting, [-][+] Modify value, [8] Restore defaults, Gamepad RS

### camera.lua ❌ DISABLED
**Displays:** Generic camera settings
**Controls:** [9][0] Choose setting, [-][+] Modify value, [8] Restore defaults, Gamepad RS

---

## 🌐 **NETWORK & SYSTEM**

*No overlay modules in this category*

---

## 🔧 **UTILITIES & TOOLS**

### env.lua ✅ ENABLED
**Displays:** (No overlay - just logs globals/context at init)
**Controls:** None

### etrace.lua ✅ ENABLED
**Displays:** Context info, Lua memory usage, sider icon image
**Controls:** (Event logging)

### jittest.lua ✅ ENABLED
**Displays:** (Testing module - minimal overlay)
**Controls:** None

### zlibtest.lua ✅ ENABLED
**Displays:** (Testing module - minimal overlay)
**Controls:** None

### inputdemo.lua ❌ DISABLED
**Displays:** Version, input blocking status, last 20 keyboard/gamepad events
**Controls:** [0] Toggle input blocking

### pointers.lua ❌ DISABLED
**Displays:** Match info (Home team vs Away team) from memory
**Controls:** None

### mstats.lua ❌ DISABLED
**Displays:** Match statistics (score, PK score, period, clock time, added minutes)
**Controls:** None

### overdemo.lua ❌ NOT LOADED
**Displays:** Demo of overlay functionality, last vkey pressed
**Controls:** [-][+] Modify value

### audiodemo.lua ❌ NOT LOADED
**Displays:** Audio playback info, sound filenames, volumes
**Controls:** Audio playback controls

### audiodemo2.lua ❌ NOT LOADED
**Displays:** Audio demo v2
**Controls:** Audio controls

---

## Summary

| Category | Modules with Overlay | Enabled | Disabled |
|----------|---------------------|---------|----------|
| Gameplay | 3 | 2 | 1 |
| Content Servers | 16 | 13 | 3 |
| Cameras | 9 | 8 | 1 |
| Utilities | 8 | 2 | 6 |
| **TOTAL** | **36** | **25** | **11** |

---

## Overlay Navigation

- **[SPACE]** - Toggle overlay on/off
- **[1]** - Next module
- **[~]** - Previous module

Each module displays its own information and accepts its own hotkeys when active.

