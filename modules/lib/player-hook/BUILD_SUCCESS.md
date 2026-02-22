# ✅ Player Hook DLL - Build Successful!

## Build Summary

**Date:** November 18, 2024  
**Platform:** macOS (cross-compiled for Windows)  
**Compiler:** MinGW-w64 (x86_64-w64-mingw32-g++)  
**Output:** `modules/lib/database/player_hook.dll` (101 KB)

---

## What Was Built

A Windows DLL that captures the player pointer in PES 2021 Master League mode using:
- AOB pattern scanning (finds game code)
- Assembly code injection (captures RDX/RAX registers)
- FFI-compatible exports (callable from Lua)

---

## Files Involved

### C++ Source
- `player_hook.cpp` - Main DLL implementation

### Build System
- `Makefile` - Cross-platform build configuration (MinGW + MSVC)
- `CMakeLists.txt` - CMake configuration (for Windows builds)
- `build.bat` - Windows batch script

### Lua Integration
- `modules/lib/player-hook-wrapper.lua` - Lua wrapper for the DLL
- `modules/career-companion/master-league.lua` - Uses the DLL

### Configuration
- `sider.ini` - Loads player-hook-wrapper.lua

---

## How It Works

```
PES 2021 Game
    ↓
[AOB Pattern Scan] → Find game code that accesses player data
    ↓
[Code Injection] → Inject JMP to our code cave
    ↓
[Register Capture] → Capture RDX/RAX (contains player pointer)
    ↓
[Store in Global] → g_ptrPlayer = captured_value
    ↓
[Expose via FFI] → GetPlayerPointer() returns g_ptrPlayer
    ↓
[Lua Access] → ctx.player_hook.get_pointer()
```

---

## Testing on Windows

To test the DLL on a Windows machine with PES 2021:

1. **Copy the DLL** to your PES 2021 Sider directory:
   ```
   modules/lib/database/player_hook.dll
   ```

2. **Make sure sider.ini has**:
   ```ini
   luajit.ext.enabled = 1
   lua.module = "lib\player-hook-wrapper.lua"
   lua.module = "career-companion\master-league.lua"
   ```

3. **Start PES 2021** with Sider7

4. **Check sider.log** for:
   ```
   player-hook-wrapper: Loaded player_hook.dll from: ...
   player-hook-wrapper: Available as ctx.player_hook
   ```

5. **Enter Master League Edit Mode** (view a player)

6. **Check the overlay** - should show player data if pointer is captured

---

## Expected Behavior

### If Successful ✅
- `sider.log` shows DLL loaded
- `ctx.player_hook.initialize()` returns `true`
- `ctx.player_hook.get_pointer()` returns non-zero value
- Player name and ID displayed in overlay

### If Patterns Not Found ❌
- `sider.log` shows "Failed to initialize hooks (patterns not found)"
- This means PES 2021 version doesn't match v21.1.0
- Patterns need to be updated for your game version

---

## Next Steps

1. **Test on Windows** - Copy DLL to Windows machine with PES 2021
2. **Verify pointer capture** - Check if player data is readable
3. **If it works** - Great! Use this approach
4. **If it doesn't work** - Consider the Sider7 patch approach instead

---

## Alternative: Sider7 Patch

If the DLL approach doesn't work, we have a complete set of patches in `sider7-patches/` that extend Sider7 directly using its own proven methods.

See: `sider7-patches/QUICK_START.md`

---

## Build Commands

### macOS/Linux (Cross-compile)
```bash
cd modules/lib/player-hook
make
```

### Windows (MSVC)
```cmd
cd modules\lib\player-hook
build.bat
```

### Windows (MinGW)
```bash
cd modules/lib/player-hook
mingw32-make
```

---

## Success! 🎉

The DLL is built and ready to test on Windows with PES 2021!

