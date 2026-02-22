-- ui-helpers.lua
-- Reusable UI utilities for Sider7 overlay modules
-- Provides pagination, formatting, and display helpers
-- Usage: Access via ctx.ui_helpers after init

local m = {}
m.version = "1.0"

-- ============================================================================
-- PAGINATION UTILITIES
-- ============================================================================

-- Create a new paginator object
-- Usage: local pager = ctx.ui_helpers.create_paginator(items, items_per_page)
function m.create_paginator(total_items, items_per_page)
    return {
        total_items = total_items,
        items_per_page = items_per_page or 10,
        current_page = 1,
        
        -- Get total number of pages
        get_total_pages = function(self)
            return math.ceil(self.total_items / self.items_per_page)
        end,
        
        -- Get start and end indices for current page (1-based)
        get_page_range = function(self)
            local total_pages = self:get_total_pages()
            if self.current_page < 1 then self.current_page = 1 end
            if self.current_page > total_pages then self.current_page = total_pages end
            
            local start_idx = (self.current_page - 1) * self.items_per_page + 1
            local end_idx = math.min(start_idx + self.items_per_page - 1, self.total_items)
            return start_idx, end_idx
        end,
        
        -- Navigate to next page
        next_page = function(self)
            local total_pages = self:get_total_pages()
            if self.current_page < total_pages then
                self.current_page = self.current_page + 1
                return true
            end
            return false
        end,
        
        -- Navigate to previous page
        prev_page = function(self)
            if self.current_page > 1 then
                self.current_page = self.current_page - 1
                return true
            end
            return false
        end,
        
        -- Get page info string
        get_page_info = function(self)
            return string.format("Page %d/%d", self.current_page, self:get_total_pages())
        end
    }
end

-- ============================================================================
-- TEXT FORMATTING UTILITIES
-- ============================================================================

-- Create a horizontal separator line
function m.separator(length, char)
    length = length or 70
    char = char or "─"
    return string.rep(char, length)
end

-- Create a box header
function m.box_header(text, length)
    length = length or 70
    return string.format("╔%s╗\n║ %-" .. (length-4) .. "s ║\n╚%s╝",
        string.rep("═", length-2), text, string.rep("═", length-2))
end

-- Create a simple header with separator
function m.simple_header(text, length)
    length = length or 70
    return string.format("%s\n%s", text, string.rep("═", length))
end

-- Create a category header (tree-style)
function m.category_header(category_name, item_count)
    return string.format("┌─ %s (%d)", category_name, item_count or 0)
end

-- Create a list item (tree-style)
function m.list_item(text, prefix)
    prefix = prefix or "│ "
    return string.format("%s%s", prefix, text)
end

-- ============================================================================
-- INI FILE PARSING UTILITIES
-- ============================================================================

-- Parse sider.ini and extract modules organized by category
-- Returns: modules_by_category (table), category_order (array)
function m.parse_sider_ini(sider_dir, emoji_pattern)
    emoji_pattern = emoji_pattern or "[🎮🎨📹🔧📚🌐]"

    local ini_path = sider_dir .. "sider.ini"
    local f = io.open(ini_path, "r")
    if not f then
        log("ui-helpers: ERROR - Could not open sider.ini")
        return {}, {}
    end

    local modules_by_category = {}
    local category_order = {}
    local current_category = nil

    for line in f:lines() do
        -- Detect category headers (lines starting with ; and containing emoji)
        if line:match("^;%s*" .. emoji_pattern) then
            local cat = line:match("^;%s*(.+)$")
            if cat then
                cat = cat:gsub("%s+$", ""):gsub("^%s+", "") -- trim
                if not cat:match("^%-+$") then -- skip separator lines
                    current_category = cat
                    -- Add to category order if not already there
                    local found = false
                    for _, existing in ipairs(category_order) do
                        if existing == cat then
                            found = true
                            break
                        end
                    end
                    if not found then
                        table.insert(category_order, cat)
                    end
                end
            end
        -- Detect active module lines
        elseif line:match("^lua%.module%s*=%s*") then
            local module_path = line:match('^lua%.module%s*=%s*"([^"]+)"')
            if module_path and current_category then
                local module_name = module_path:match("([^/\\]+)%.lua$") or module_path
                if not modules_by_category[current_category] then
                    modules_by_category[current_category] = {}
                end
                table.insert(modules_by_category[current_category], {
                    name = module_name,
                    path = module_path
                })
            end
        end
    end

    f:close()
    return modules_by_category, category_order
end

-- Initialize module (required by Sider7)
-- Attaches this module to ctx so other modules can access it via ctx.ui_helpers
function m.init(ctx)
    ctx.ui_helpers = m
    log("ui-helpers: Library loaded and attached to ctx.ui_helpers")
    log(string.format("ui-helpers: Version %s", m.version))
end

return m

