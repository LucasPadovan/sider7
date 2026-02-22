# Player Hook DLL for PES 2021

This C++ DLL replicates the assembly injection technique used by Aranaktu's Cheat Engine table to capture the player pointer in PES 2021.

## 🎯 **What It Does**

The DLL:
1. **Finds AOB patterns** in PES2021.exe that access player data
2. **Injects assembly code** to capture the RDX/RAX registers containing the player pointer
3. **Exposes the pointer** to Lua via FFI-compatible exported functions
4. **Handles cleanup** properly when the game exits

This allows the Master League Companion to read player data (name, ID, stats) from memory in real-time.

---

## 🔧 **Building the DLL**

### **Requirements:**

- **Windows 10/11** (64-bit)
- **Visual Studio 2019 or later** with C++ tools
  - Download: https://visualstudio.microsoft.com/downloads/
  - Install "Desktop development with C++" workload
- **CMake 3.15 or later**
  - Download: https://cmake.org/download/
  - Or install via Visual Studio Installer

### **Option 1: Build with CMake (Recommended)**

1. Open a **Developer Command Prompt for VS 2019** (or later)
2. Navigate to this directory:
   ```cmd
   cd "modules\lib\player-hook"
   ```
3. Run the build script:
   ```cmd
   build.bat
   ```

The DLL will be built to: `modules/lib/database/player_hook.dll`

### **Option 2: Build with Visual Studio IDE**

1. Open **Visual Studio 2019** (or later)
2. Click **File → Open → CMake...**
3. Select `modules/lib/player-hook/CMakeLists.txt`
4. Wait for CMake to configure
5. Click **Build → Build All** (or press Ctrl+Shift+B)
6. The DLL will be in `modules/lib/database/player_hook.dll`

### **Option 3: Build with MSVC Command Line**

```cmd
cd modules\lib\player-hook
cl /std:c++17 /O2 /GL /EHsc /MD player_hook.cpp /link /DLL /LTCG psapi.lib /OUT:..\database\player_hook.dll
```

---

## 📦 **Installation**

After building, the DLL should be in: `modules/lib/database/player_hook.dll`

**No additional installation needed!** The Lua wrapper (`player-hook-wrapper.lua`) will automatically load it.

---

## 🔌 **Usage from Lua**

The DLL is automatically loaded by `player-hook-wrapper.lua` and exposed via `ctx.player_hook`.

### **Example:**

```lua
function m.init(ctx)
    if ctx.player_hook and ctx.player_hook.is_loaded() then
        -- Initialize the hooks
        if ctx.player_hook.initialize() then
            log("Hooks initialized!")
        end
    end
end

function m.overlay_on(ctx)
    if ctx.player_hook then
        local ptr = ctx.player_hook.get_pointer()
        
        if ptr ~= 0 then
            -- Read player name (offset 0x38, 15 bytes)
            local name_bytes = memory.read(ffi.cast("char*", ptr) + 0x38, 15)
            local name = string.match(name_bytes, '[^%z]*')
            
            -- Read player ID (offset 0x30, 4 bytes)
            local id_bytes = memory.read(ffi.cast("char*", ptr) + 0x30, 4)
            local id = memory.unpack("u32", id_bytes)
            
            return string.format("Player: %s (ID: %d)", name, id)
        end
    end
    
    return "No player selected"
end
```

---

## 🔍 **How It Works**

### **1. Pattern Scanning**

The DLL searches for two AOB patterns in PES2021.exe:

**Pattern 1:**
```
CB B8 02 00 00 00 0F 1F 40 00 66 0F 1F 84 00 00 00 00 00 0F 10 02 0F 11 01
                                                           ↑
                                                    Injection point (+0x13)
```

At the injection point:
```assembly
0F 10 02    movups xmm0, [rdx]    ; RDX contains player pointer!
0F 11 01    movups [rcx], xmm0
```

**Pattern 2:**
```
48 8B 40 2C 48 89 02
↑
Injection point (+0x00)
```

At the injection point:
```assembly
48 8B 40 2C    mov rax, [rax+2C]    ; RAX contains player pointer!
48 89 02       mov [rdx], rax
```

### **2. Code Injection**

For each pattern found, the DLL:

1. **Allocates executable memory** for a "code cave"
2. **Writes assembly code** that:
   - Captures the register (RDX or RAX) to `g_ptrPlayer`
   - Executes the original instructions
   - Jumps back to the game code
3. **Patches the original code** with a JMP to the code cave
4. **Saves the original bytes** for cleanup

### **3. Assembly Code Cave (Pattern 1)**

```assembly
; Our injected code:
cmp eax, 2                  ; Check if EAX == 2 (player data access)
jne skip_capture            ; If not, skip capture
mov [g_ptrPlayer], rdx      ; ← CAPTURE THE POINTER!

skip_capture:
movups xmm0, [rdx]          ; Original instruction
movups [rcx], xmm0          ; Original instruction
jmp return_address          ; Jump back to game
```

### **4. Cleanup**

When the DLL unloads (game exit), it:
- Restores the original bytes at injection points
- Frees the allocated code caves
- Resets the captured pointer

---

## 🛠️ **Exported Functions**

The DLL exports these functions for Lua FFI:

```cpp
bool InitializeHooks();      // Find patterns and inject hooks
uint64_t GetPlayerPointer(); // Get the captured player pointer
bool IsActive();             // Check if hooks are active
void Cleanup();              // Restore original code and cleanup
```

---

## 📊 **Memory Offsets**

Once you have the player pointer, you can read:

| Offset | Type | Description |
|--------|------|-------------|
| +0x30 | u32 | Player ID |
| +0x34 | u32 | Commentary ID |
| +0x38 | char[15] | Player Name |
| +0x47 | char[15] | Name on Strip |
| +0x12C | u16 | Team ID |

---

## 🐛 **Troubleshooting**

### **"Failed to load player_hook.dll"**

- Make sure you built the DLL (run `build.bat`)
- Check that `modules/lib/database/player_hook.dll` exists
- Verify it's a 64-bit DLL (PES 2021 is 64-bit)

### **"Hooks initialized but pointer is 0"**

- This is normal if you're not in Master League mode
- Enter Master League and select a player
- The pointer will be captured when the game accesses player data

### **"Patterns not found"**

- The game might have been updated
- Check if you're using PES 2021 v21.1.0
- The AOB patterns might need updating for different game versions

---

## 📚 **References**

- **Aranaktu's Cheat Table**: `PES 2021 - v21.1.0.CT` (lines 45-96)
- **Cheat Engine Wiki**: https://wiki.cheatengine.org/
- **x64 Assembly Reference**: https://www.felixcloutier.com/x86/

---

## ⚠️ **Important Notes**

1. **Game Version**: This DLL is designed for **PES 2021 v21.1.0**
2. **64-bit Only**: Must be compiled as 64-bit (x64)
3. **Anti-Cheat**: PES 2021 doesn't have anti-cheat, but use responsibly
4. **Multiplayer**: Only use in offline modes (Master League, etc.)

---

## 📝 **License**

This code is based on Aranaktu's Cheat Engine table and is provided for educational purposes.

