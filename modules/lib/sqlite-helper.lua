--[[
SQLite3 Helper Library for Sider7
Provides SQLite3 database functionality using LuaJIT FFI

Usage:
  if ctx.sqlite and ctx.sqlite.is_available() then
      local db = ctx.sqlite.open("path/to/database.sqlite")
      db:exec("CREATE TABLE test (id INTEGER, name TEXT)")
      db:close()
  end
]]

local m = {}
m.version = "1.0"

local ffi = ffi or nil
local sqlite3 = nil
local sqlite3_available = false

-- SQLite3 constants
local SQLITE_OK = 0
local SQLITE_ROW = 100
local SQLITE_DONE = 101

-- Try to load SQLite3 library from modules/lib/database/
local function init_sqlite3(sider_dir)
    if not ffi then
        log("sqlite-helper: FFI not available - enable with 'luajit.ext.enabled = 1'")
        return false
    end
    
    -- Try multiple possible locations for sqlite3.dll
    local dll_paths = {
        sider_dir .. "\\modules\\lib\\database\\sqlite3.dll",  -- Preferred location
        sider_dir .. "\\sqlite3.dll",                          -- Fallback: sider root
        "sqlite3.dll",                                          -- Fallback: system PATH
    }
    
    for i, dll_path in ipairs(dll_paths) do
        local success, lib = pcall(function()
            return ffi.load(dll_path)
        end)
        
        if success then
            sqlite3 = lib
            log(string.format("sqlite-helper: Loaded sqlite3.dll from: %s", dll_path))
            
            -- Define SQLite3 C API
            ffi.cdef[[
                typedef struct sqlite3 sqlite3;
                typedef struct sqlite3_stmt sqlite3_stmt;
                
                int sqlite3_open(const char *filename, sqlite3 **ppDb);
                int sqlite3_close(sqlite3 *db);
                int sqlite3_exec(sqlite3*, const char *sql, 
                                int (*callback)(void*,int,char**,char**),
                                void *arg, char **errmsg);
                int sqlite3_prepare_v2(sqlite3 *db, const char *zSql, int nByte,
                                      sqlite3_stmt **ppStmt, const char **pzTail);
                int sqlite3_step(sqlite3_stmt*);
                int sqlite3_finalize(sqlite3_stmt *pStmt);
                int sqlite3_reset(sqlite3_stmt *pStmt);
                
                const unsigned char *sqlite3_column_text(sqlite3_stmt*, int iCol);
                int sqlite3_column_int(sqlite3_stmt*, int iCol);
                double sqlite3_column_double(sqlite3_stmt*, int iCol);
                int sqlite3_bind_int(sqlite3_stmt*, int, int);
                int sqlite3_bind_double(sqlite3_stmt*, int, double);
                int sqlite3_bind_text(sqlite3_stmt*, int, const char*, int, void(*)(void*));
                
                const char *sqlite3_errmsg(sqlite3*);
                int sqlite3_changes(sqlite3*);
            ]]
            
            log("sqlite-helper: SQLite3 library loaded successfully")
            return true
        end
    end
    
    log("sqlite-helper: Could not load sqlite3.dll from any location")
    log("sqlite-helper: Place sqlite3.dll in: " .. sider_dir .. "\\modules\\lib\\database\\")
    return false
end

-- Open database and return database object
function m.open(db_path)
    if not sqlite3_available then
        return nil, "SQLite3 not available"
    end
    
    local db_handle = ffi.new("sqlite3*[1]")
    local result = sqlite3.sqlite3_open(db_path, db_handle)
    
    if result ~= SQLITE_OK then
        return nil, "Failed to open database: " .. db_path
    end
    
    log(string.format("sqlite-helper: Opened database: %s", db_path))
    
    -- Return database object with methods
    return {
        handle = db_handle[0],
        path = db_path,
        
        -- Execute SQL without returning results
        exec = function(self, sql)
            local result = sqlite3.sqlite3_exec(self.handle, sql, nil, nil, nil)
            if result ~= SQLITE_OK then
                local err = ffi.string(sqlite3.sqlite3_errmsg(self.handle))
                log(string.format("sqlite-helper: exec error: %s", err))
                return false, err
            end
            return true
        end,
        
        -- Prepare a statement for execution
        prepare = function(self, sql)
            local stmt = ffi.new("sqlite3_stmt*[1]")
            local result = sqlite3.sqlite3_prepare_v2(self.handle, sql, -1, stmt, nil)
            
            if result ~= SQLITE_OK then
                local err = ffi.string(sqlite3.sqlite3_errmsg(self.handle))
                log(string.format("sqlite-helper: prepare error: %s", err))
                return nil
            end
            
            -- Return statement object with methods
            return {
                handle = stmt[0],
                
                bind_int = function(self, index, value)
                    sqlite3.sqlite3_bind_int(self.handle, index, value)
                end,
                
                bind_text = function(self, index, value)
                    sqlite3.sqlite3_bind_text(self.handle, index, value, -1, nil)
                end,
                
                bind_double = function(self, index, value)
                    sqlite3.sqlite3_bind_double(self.handle, index, value)
                end,

                -- Execute one step (returns true if row available)
                step = function(self)
                    local result = sqlite3.sqlite3_step(self.handle)
                    return result == SQLITE_ROW
                end,

                -- Get integer column value
                get_int = function(self, col)
                    return sqlite3.sqlite3_column_int(self.handle, col)
                end,

                -- Get text column value
                get_text = function(self, col)
                    local text = sqlite3.sqlite3_column_text(self.handle, col)
                    return text ~= nil and ffi.string(text) or nil
                end,

                -- Get double column value
                get_double = function(self, col)
                    return sqlite3.sqlite3_column_double(self.handle, col)
                end,

                -- Reset statement for reuse
                reset = function(self)
                    sqlite3.sqlite3_reset(self.handle)
                end,

                -- Finalize statement (free resources)
                finalize = function(self)
                    sqlite3.sqlite3_finalize(self.handle)
                end
            }
        end,

        -- Get number of rows affected by last operation
        changes = function(self)
            return sqlite3.sqlite3_changes(self.handle)
        end,

        -- Close database
        close = function(self)
            sqlite3.sqlite3_close(self.handle)
            log(string.format("sqlite-helper: Closed database: %s", self.path))
        end
    }
end

-- Check if SQLite3 is available
function m.is_available()
    return sqlite3_available
end

-- Get version info
function m.get_info()
    return {
        version = m.version,
        available = sqlite3_available,
        dll_location = sqlite3_available and "modules/lib/database/sqlite3.dll" or "not loaded"
    }
end

-- Initialize module (called by Sider7)
function m.init(ctx)
    log("sqlite-helper: Initializing SQLite3 helper library...")

    sqlite3_available = init_sqlite3(ctx.sider_dir)

    if sqlite3_available then
        ctx.sqlite = m  -- Attach to context
        log("sqlite-helper: Library loaded and attached to ctx.sqlite")
    else
        log("sqlite-helper: SQLite3 not available - database features disabled")
        log("sqlite-helper: Download sqlite3.dll from: https://www.sqlite.org/download.html")
        log("sqlite-helper: Place in: " .. ctx.sider_dir .. "\\modules\\lib\\database\\")
    end
end

return m

