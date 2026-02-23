-- UI Presenter for PES 2021 Career Companion
-- Handles overlay rendering, viewport calculations, and standard formatting
-- Part of the Career Companion suite

local m = {}

m.MAX_VISIBLE_ITEMS = 20

-- Format a value based on its attribute definition
function m.format_value(attr_def, value)
    if attr_def.type == "bool" then
        return (value == 1) and "[ X]" or "[  ]"
    elseif attr_def.type == "select" and attr_def.labels then
        return attr_def.labels[value] or tostring(value)
    elseif attr_def.type == "string" then
        return value
    else
        if attr_def.signed and type(value) == "number" and value > 0 then
            return "+" .. tostring(value)
        end
        return tostring(value)
    end
end

-- Standard header for modules
function m.render_header(ctx, category, module_name, version, author)
    local separator = (ctx.ui_helpers and ctx.ui_helpers.separator) 
        and ctx.ui_helpers.separator(70, "═") 
        or string.rep("=", 30)

    local header_text = string.format("%s | %s v%s", category, module_name, version)
    if author then
        header_text = header_text .. " by " .. author
    end
    
    return string.format("%s\n%s", header_text, separator)
end

-- Standard footer for modules
function m.render_footer(ctx, additional_controls)
    local controls = "[SPACE] Toggle overlay | [ [ / ] ] Category | [PgUp/Dn] Navigate | [Home/End] Edit"
    if additional_controls then
        controls = additional_controls
    end
    return "\n" .. controls
end

-- Viewport calculation for scrolling lists
function m.get_viewport(current_index, total_items, max_visible)
    local max_v = max_visible or m.MAX_VISIBLE_ITEMS
    local start_idx = 1
    local end_idx = total_items
    
    if total_items > max_v then
        start_idx = math.max(1, current_index - math.floor(max_v / 2))
        end_idx = start_idx + max_v - 1
        
        if end_idx > total_items then
            end_idx = total_items
            start_idx = end_idx - max_v + 1
        end
    end
    
    return start_idx, end_idx
end

-- Render a list of items within the viewport
function m.render_list_items(lines, map, current_index, start_idx, end_idx, read_fn, format_fn)
    if start_idx > 1 then
        table.insert(lines, "      [... more above ...]")
    end

    for i = start_idx, end_idx do
        local attr_def = map[i]
        local value = (read_fn and type(read_fn) == "function") and read_fn(attr_def) or 0
        local marker = (i == current_index) and " <--" or ""
        local val_str = (format_fn and type(format_fn) == "function") and format_fn(attr_def, value) or tostring(value)
        table.insert(lines, string.format("%-25s: %s%s", attr_def.name, val_str, marker))
    end

    if end_idx < #map then
        table.insert(lines, "      [... more below ...]")
    end
end

return m
