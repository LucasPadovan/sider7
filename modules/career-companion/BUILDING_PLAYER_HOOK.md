# Building the Player Hook DLL - Complete Guide

This guide will walk you through building the `player_hook.dll` that enables real-time player data capture in PES 2021.

---

## 📋 **Prerequisites**

### **1. Visual Studio 2019 or Later**

You need Visual Studio with C++ tools installed.

**Download:** https://visualstudio.microsoft.com/downloads/

**Installation:**
1. Download **Visual Studio Community 2019** (or 2022) - it's free
2. Run the installer
3. Select **"Desktop development with C++"** workload
4. Click **Install** (this will take 10-20 minutes)

### **2. CMake (Optional but Recommended)**

CMake makes building easier.

**Download:** https://cmake.org/download/

**Installation:**
1. Download the Windows x64 Installer
2. Run the installer
3. **Important:** Check "Add CMake to system PATH" during installation

---

## 🔨 **Building the DLL**

### **Method 1: Using the Build Script (Easiest)**

1. **Open Developer Command Prompt:**
   - Press **Windows Key**
   - Type: `Developer Command Prompt for VS 2019`
   - Click to open

2. **Navigate to the project:**
   ```cmd
   cd "C:\path\to\PES 2021 mods\modules\lib\player-hook"
   ```
   
   Replace `C:\path\to\PES 2021 mods` with your actual path.

3. **Run the build script:**
   ```cmd
   build.bat
   ```

4. **Wait for completion:**
   ```
   ========================================
   Building player_hook.dll for PES 2021
   ========================================
   
   Configuring with CMake...
   Building Release version...
   
   ========================================
   Build successful!
   ========================================
   
   DLL location: modules\lib\database\player_hook.dll
   ```

5. **Done!** The DLL is now in `modules/lib/database/player_hook.dll`

---

### **Method 2: Using Visual Studio IDE**

1. **Open Visual Studio 2019** (or later)

2. **Open the CMake project:**
   - Click **File → Open → CMake...**
   - Navigate to: `modules/lib/player-hook/`
   - Select: `CMakeLists.txt`
   - Click **Open**

3. **Wait for CMake to configure:**
   - Visual Studio will automatically configure the project
   - Wait for "CMake generation finished" in the Output window

4. **Build the project:**
   - Click **Build → Build All** (or press **Ctrl+Shift+B**)
   - Wait for "Build succeeded" message

5. **Find the DLL:**
   - The DLL will be in: `modules/lib/database/player_hook.dll`

---

### **Method 3: Manual Command Line (Advanced)**

If you don't want to use CMake:

1. **Open Developer Command Prompt for VS 2019**

2. **Navigate to the source directory:**
   ```cmd
   cd "C:\path\to\PES 2021 mods\modules\lib\player-hook"
   ```

3. **Compile with MSVC:**
   ```cmd
   cl /std:c++17 /O2 /GL /EHsc /MD player_hook.cpp /link /DLL /LTCG psapi.lib /OUT:..\database\player_hook.dll
   ```

4. **Done!** The DLL is in `modules/lib/database/player_hook.dll`

---

## ✅ **Verifying the Build**

After building, verify the DLL exists:

1. **Check the file:**
   ```cmd
   dir "modules\lib\database\player_hook.dll"
   ```

2. **Expected output:**
   ```
   12/18/2024  10:30 AM        15,360 player_hook.dll
   ```

3. **Check it's 64-bit:**
   - Right-click the DLL → Properties
   - The file should be around 10-20 KB
   - If it's much smaller, it might be 32-bit (wrong!)

---

## 🎮 **Testing the DLL**

1. **Start PES 2021 with Sider7**

2. **Check the log:**
   - Open `sider.log`
   - Look for these lines:
   ```
   player-hook-wrapper: Initializing v1.0
   player-hook-wrapper: Loaded player_hook.dll from: modules\lib\database\player_hook.dll
   player-hook-wrapper: Available as ctx.player_hook
   
   master-league: Using player_hook.dll for pointer capture
   master-league: Player pointer hooks initialized successfully
   ```

3. **Enter Master League:**
   - Go to **Master League** mode
   - Select a player in your squad
   - Press **~** (tilde) to open Sider overlay
   - Press **1** to switch to Master League Companion

4. **Expected result:**
   ```
   📋 Currently Selected Player:
   ══════════════════════════════════════════════════════════════════
   
   Name: Lionel Messi
   ID: 4522
   
   Database Stats:
   Times viewed: 1
   Last viewed: 2024-12-18 10:35:42
   
   ✅ Player view saved to database!
   ```

---

## 🐛 **Troubleshooting**

### **Problem: "CMake not found"**

**Solution:**
- Install CMake from https://cmake.org/download/
- Make sure to check "Add CMake to system PATH" during installation
- Restart your command prompt after installation

### **Problem: "Visual Studio not found"**

**Solution:**
- Install Visual Studio 2019 or later
- Make sure to install the "Desktop development with C++" workload
- Use "Developer Command Prompt for VS 2019" (not regular Command Prompt)

### **Problem: "error LNK2019: unresolved external symbol"**

**Solution:**
- Make sure you're linking against `psapi.lib`
- The build script should handle this automatically
- If using manual compilation, add `psapi.lib` to the link command

### **Problem: "DLL not loaded" in sider.log**

**Solution:**
- Verify the DLL exists: `modules\lib\database\player_hook.dll`
- Make sure it's 64-bit (PES 2021 is 64-bit)
- Try rebuilding with the build script

### **Problem: "Hooks initialized but pointer is 0"**

**Solution:**
- This is **normal** if you're not in Master League mode
- Enter Master League and select a player
- The pointer will be captured when you select a player

### **Problem: "Patterns not found"**

**Solution:**
- Make sure you're using **PES 2021 v21.1.0**
- The AOB patterns are specific to this version
- If you have a different version, the patterns might need updating

---

## 📁 **File Structure After Building**

```
PES 2021 mods/
├── modules/
│   ├── lib/
│   │   ├── database/
│   │   │   ├── sqlite3.dll
│   │   │   └── player_hook.dll          ← Built DLL goes here
│   │   ├── player-hook/
│   │   │   ├── player_hook.cpp          ← Source code
│   │   │   ├── CMakeLists.txt           ← Build configuration
│   │   │   ├── build.bat                ← Build script
│   │   │   ├── Makefile                 ← Alternative build
│   │   │   ├── README.md                ← Technical documentation
│   │   │   └── build/                   ← CMake build directory (created)
│   │   ├── player-hook-wrapper.lua      ← Lua wrapper (loads DLL)
│   │   └── sqlite-helper.lua
│   └── career-companion/
│       └── master-league.lua            ← Uses the DLL
└── sider.ini                            ← Loads player-hook-wrapper.lua
```

---

## 🚀 **Next Steps**

After successfully building and testing:

1. **Use the Master League Companion:**
   - Select players in Master League
   - View their stats in the overlay
   - Data is automatically saved to the database

2. **Explore the database:**
   - Database file: `modules/career-companion/master_league.db`
   - Use SQLite Browser to view the data
   - See `DATABASE.md` for schema details

3. **Customize the module:**
   - Edit `master-league.lua` to add more features
   - Read additional player data (see memory offsets in README.md)
   - Create new database tables for tracking

---

## 📚 **Additional Resources**

- **Technical Details:** `modules/lib/player-hook/README.md`
- **Database Schema:** `modules/career-companion/DATABASE.md`
- **Memory Injection:** `modules/career-companion/MEMORY_INJECTION.md`
- **Cheat Table:** `PES 2021 - v21.1.0.CT` (reference)

---

## ❓ **Need Help?**

If you encounter issues:

1. Check `sider.log` for error messages
2. Verify all prerequisites are installed
3. Make sure you're using PES 2021 v21.1.0
4. Try rebuilding the DLL with `build.bat`

---

**Happy modding! ⚽**

