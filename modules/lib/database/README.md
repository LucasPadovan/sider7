# SQLite3 Database Library

This folder contains the SQLite3 DLL required for database functionality in Sider7 modules.

## 📥 Download sqlite3.dll

### Option 1: Official SQLite Website (Recommended)

1. Visit: https://www.sqlite.org/download.html
2. Scroll to **"Precompiled Binaries for Windows"**
3. Download: **sqlite-dll-win64-x64-XXXXXXX.zip** (latest version)
4. Extract `sqlite3.dll` from the ZIP file
5. Place `sqlite3.dll` in this folder (`modules/lib/database/`)

### Option 2: Direct Link (as of 2025)

- **64-bit Windows**: https://www.sqlite.org/2024/sqlite-dll-win64-x64-3450100.zip

**Note**: Version numbers change frequently. Always check the official website for the latest version.

## 📁 File Structure

After downloading, your folder should look like this:

```
modules/
└── lib/
    └── database/
        ├── README.md          (this file)
        └── sqlite3.dll        (download and place here)
```

## ✅ Verification

After placing `sqlite3.dll` in this folder:

1. **Restart PES 2021** with Sider7
2. **Check sider.log** for this message:
   ```
   [lib\sqlite-helper.lua] sqlite-helper: Loaded sqlite3.dll from: ...\modules\lib\database\sqlite3.dll
   [lib\sqlite-helper.lua] sqlite-helper: SQLite3 library loaded successfully
   [lib\sqlite-helper.lua] sqlite-helper: Library loaded and attached to ctx.sqlite
   ```

3. If you see this instead:
   ```
   [lib\sqlite-helper.lua] sqlite-helper: Could not load sqlite3.dll from any location
   ```
   Then the DLL is not in the correct location or is the wrong architecture (32-bit vs 64-bit).

## 🎮 Modules Using SQLite3

The following modules use SQLite3 for data persistence:

- **Master League Companion** (`career-companion/master-league.lua`)
  - Tracks player views and history
  - Database: `modules/career-companion/career-data.sqlite`

## 🔧 Technical Details

### DLL Loading Order

The `sqlite-helper.lua` library tries to load `sqlite3.dll` from these locations in order:

1. `modules/lib/database/sqlite3.dll` ← **Preferred location**
2. `sider_dir/sqlite3.dll` ← Fallback
3. System PATH ← Last resort

### Architecture Requirements

- **PES 2021 is 64-bit** → Use **64-bit sqlite3.dll**
- Using 32-bit DLL will cause: `"The specified module could not be found"`

### SQLite Version

Any SQLite3 version should work, but **3.45.0 or newer** is recommended for best compatibility.

## 📊 Database Files

Database files created by modules are stored in their respective module folders:

- `modules/career-companion/career-data.sqlite` - Master League player tracking

You can open these files with any SQLite browser:
- [DB Browser for SQLite](https://sqlitebrowser.org/) (Free, Open Source)
- [SQLite Studio](https://sqlitestudio.pl/) (Free, Open Source)

## 🐛 Troubleshooting

### "Could not load sqlite3.dll"

**Cause**: DLL not found or wrong architecture

**Solution**:
1. Verify `sqlite3.dll` is in `modules/lib/database/`
2. Verify it's the **64-bit version**
3. Check Windows didn't block the file (Right-click → Properties → Unblock)

### "SQLite3 not available - database features disabled"

**Cause**: FFI not enabled or DLL not loaded

**Solution**:
1. Check `sider.ini` has: `luajit.ext.enabled = 1`
2. Verify `sqlite3.dll` is present
3. Restart PES 2021 completely

### Database file locked

**Cause**: Another program has the database open

**Solution**:
1. Close any SQLite browser applications
2. Restart PES 2021

## 📝 License

SQLite is **public domain** - no license required!

See: https://www.sqlite.org/copyright.html

## 🔗 Useful Links

- **SQLite Official Site**: https://www.sqlite.org/
- **SQLite Documentation**: https://www.sqlite.org/docs.html
- **Download Page**: https://www.sqlite.org/download.html
- **DB Browser for SQLite**: https://sqlitebrowser.org/

