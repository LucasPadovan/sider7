--[[
Module Status Display
Shows all installed modules organized by category
Press [SPACE] to toggle overlay on/off
]]

local m = {}
m.version = "1.0"

-- Module metadata
local CATEGORY = "🔧 UTILITY: System"
local MODULE_NAME = "Module Status"

-- State variables (no auto-close timer needed)

-- Pagination
local paginator = nil  -- Will be created after loading modules
local CATEGORIES_PER_PAGE = 3  -- Show 3 categories per page (reduced to fit on screen)

-- Module registry with categories
-- This will be populated by reading sider.ini
local modules_by_category = {}

-- Category order for display (will be populated dynamically)
local category_order = {}

-- Parse sider.ini to get loaded modules
local function load_module_list(ctx)
    log("module-status: Loading module list from sider.ini...")

    -- Check if ui_helpers is available
    if not ctx.ui_helpers then
        log("module-status: ERROR - ui_helpers not available. Make sure lib\\ui-helpers.lua is loaded in sider.ini BEFORE this module.")
        return
    end

    -- Use ui-helpers to parse sider.ini (accessed via ctx.ui_helpers)
    modules_by_category, category_order = ctx.ui_helpers.parse_sider_ini(ctx.sider_dir, "[🎮🎨📹🔧📚🌐]")

    -- Add status field to all modules
    for cat_name, modules in pairs(modules_by_category) do
        for _, mod in ipairs(modules) do
            mod.status = "✓ LOADED"
            mod.error = nil
        end
    end

    -- Count total modules
    local module_count = 0
    for _, modules in pairs(modules_by_category) do
        module_count = module_count + #modules
    end

    log(string.format("module-status: Loaded %d modules in %d categories", module_count, #category_order))

    -- Log all categories for debugging
    log("module-status: Categories found:")
    for i, cat in ipairs(category_order) do
        local mod_count = modules_by_category[cat] and #modules_by_category[cat] or 0
        log(string.format("  [%d] %s (%d modules)", i, cat, mod_count))
    end

    -- Create paginator
    paginator = ctx.ui_helpers.create_paginator(#category_order, CATEGORIES_PER_PAGE)
    log(string.format("module-status: Created paginator with %d pages", paginator:get_total_pages()))
end

-- Build overlay display
function m.overlay_on(ctx)
    -- Check if ui_helpers is available
    if not ctx.ui_helpers then
        return "ERROR: ui_helpers library not loaded. Check sider.ini."
    end

    local header = string.format("%s | %s %s\n%s", CATEGORY, MODULE_NAME, m.version, ctx.ui_helpers.separator(70, "═"))

    local lines = {}

    -- Safety check: if no categories loaded or paginator not initialized
    if #category_order == 0 or not paginator then
        table.insert(lines, "ERROR: No modules found. Check sider.log for details.")
        local content = table.concat(lines, "\n")
        return string.format("%s\n%s", header, content)
    end

    -- Get pagination info
    local start_idx, end_idx = paginator:get_page_range()

    -- Debug logging
    log(string.format("module-status: %s, showing categories %d-%d (total: %d)",
        paginator:get_page_info(), start_idx, end_idx, #category_order))

    -- Count total modules across all pages
    local total_modules = 0
    local total_errors = 0
    for _, cat_name in ipairs(category_order) do
        local modules = modules_by_category[cat_name]
        if modules then
            for _, mod in ipairs(modules) do
                total_modules = total_modules + 1
                if mod.error then
                    total_errors = total_errors + 1
                end
            end
        end
    end

    -- Show page info
    table.insert(lines, string.format("%s | Total: %d modules | %d errors",
        paginator:get_page_info(), total_modules, total_errors))
    table.insert(lines, ctx.ui_helpers.separator(70))

    -- Display categories for current page only
    for i = start_idx, end_idx do
        local cat_name = category_order[i]
        local modules = modules_by_category[cat_name]
        if modules and #modules > 0 then
            table.insert(lines, ctx.ui_helpers.category_header(cat_name, #modules))

            for _, mod in ipairs(modules) do
                if mod.error then
                    table.insert(lines, ctx.ui_helpers.list_item("✗ " .. mod.name .. " - ERROR: " .. mod.error))
                else
                    table.insert(lines, ctx.ui_helpers.list_item(mod.name))
                end
            end
            table.insert(lines, "") -- blank line between categories
        end
    end

    table.insert(lines, ctx.ui_helpers.separator(70))

    -- Navigation controls
    local nav_msg = "[+] Next page | [-] Prev page"
    if paginator:get_total_pages() == 1 then
        nav_msg = "All modules shown on one page"
    end
    table.insert(lines, nav_msg)

    table.insert(lines, "Controls: [SPACE] - Toggle overlay | [1]/[~] - Next/Prev module")

    local content = table.concat(lines, "\n")
    return string.format("%s\n%s", header, content)
end

-- No longer needed - removed auto-close timer functionality

-- Handle key presses for pagination
function m.key_down(ctx, vkey)
    if not paginator then return end

    -- [+] key (0xBB) or [=] key (0xBB) - Next page
    if vkey == 0xBB then
        if paginator:next_page() then
            log(string.format("module-status: Next page -> %s", paginator:get_page_info()))
        end
    -- [-] key (0xBD) - Previous page
    elseif vkey == 0xBD then
        if paginator:prev_page() then
            log(string.format("module-status: Prev page -> %s", paginator:get_page_info()))
        end
    end
end

-- Initialize module
function m.init(ctx)
    log("module-status: Initializing...")
    load_module_list(ctx)

    ctx.register("overlay_on", m.overlay_on)
    ctx.register("key_down", m.key_down)

    log(string.format("module-status: Initialized v%s - Press [SPACE] to toggle overlay", m.version))
end

return m

