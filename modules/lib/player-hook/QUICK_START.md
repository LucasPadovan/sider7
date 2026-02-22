# Player Hook DLL - Quick Start

## 🚀 **Build in 3 Steps**

### **Step 1: Install Prerequisites**

Download and install:
- **Visual Studio 2019+** (Community Edition is free)
  - https://visualstudio.microsoft.com/downloads/
  - Select "Desktop development with C++" during installation

### **Step 2: Build the DLL**

1. Open **Developer Command Prompt for VS 2019**
2. Navigate to the project:
   ```cmd
   cd "C:\path\to\PES 2021 mods\modules\lib\player-hook"
   ```
3. Run the build script:
   ```cmd
   build.bat
   ```

### **Step 3: Test**

1. Start PES 2021 with Sider7
2. Enter Master League
3. Select a player
4. Press **~** (tilde) to open overlay
5. Press **1** to switch to Master League Companion
6. You should see the player's name and ID!

---

## ✅ **Verify It's Working**

Check `sider.log` for these lines:

```
✅ player-hook-wrapper: Loaded player_hook.dll from: modules\lib\database\player_hook.dll
✅ master-league: Using player_hook.dll for pointer capture
✅ master-league: Player pointer hooks initialized successfully
```

---

## 🐛 **Troubleshooting**

| Problem | Solution |
|---------|----------|
| "CMake not found" | Install CMake from https://cmake.org/download/ |
| "Visual Studio not found" | Use "Developer Command Prompt for VS 2019" |
| "DLL not loaded" | Make sure `modules\lib\database\player_hook.dll` exists |
| "Pointer is 0" | Normal - select a player in Master League |

---

## 📚 **Full Documentation**

- **Build Guide:** `BUILDING_PLAYER_HOOK.md`
- **Technical Details:** `README.md`
- **How It Works:** `../../career-companion/MEMORY_INJECTION.md`

---

**That's it! You're ready to go! ⚽**

