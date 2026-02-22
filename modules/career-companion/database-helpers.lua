--[[
Master League Database Helper Functions
Provides convenient functions for common database operations
]]

local m = {}

-- Get or create a Master League record
function m.get_or_create_master_league(db, savefile, team_name)
    if not db then return nil end
    
    -- Try to find existing
    local stmt = db:prepare("SELECT id FROM master_leagues WHERE savefile = ?")
    if stmt then
        stmt:bind_text(1, savefile)
        if stmt:step() then
            local id = stmt:get_int(0)
            stmt:finalize()
            return id
        end
        stmt:finalize()
    end
    
    -- Create new
    local insert_stmt = db:prepare([[
        INSERT INTO master_leagues (savefile, team_name) VALUES (?, ?)
    ]])
    
    if insert_stmt then
        insert_stmt:bind_text(1, savefile)
        insert_stmt:bind_text(2, team_name)
        insert_stmt:step()
        insert_stmt:finalize()
        
        -- Get the ID of the newly created record
        local id_stmt = db:prepare("SELECT last_insert_rowid()")
        if id_stmt then
            id_stmt:step()
            local id = id_stmt:get_int(0)
            id_stmt:finalize()
            return id
        end
    end
    
    return nil
end

-- Update Master League budgets
function m.update_master_league_budgets(db, ml_id, salary_budget, transfer_budget, followers)
    if not db or not ml_id then return false end
    
    local stmt = db:prepare([[
        UPDATE master_leagues 
        SET salary_budget = ?, transfer_budget = ?, followers = ?, last_updated = CURRENT_TIMESTAMP
        WHERE id = ?
    ]])
    
    if stmt then
        stmt:bind_int(1, salary_budget or 0)
        stmt:bind_int(2, transfer_budget or 0)
        stmt:bind_int(3, followers or 0)
        stmt:bind_int(4, ml_id)
        stmt:step()
        stmt:finalize()
        return true
    end
    
    return false
end

-- Get or create a season
function m.get_or_create_season(db, ml_id, year)
    if not db or not ml_id then return nil end
    
    -- Try to find existing
    local stmt = db:prepare("SELECT id FROM seasons WHERE master_league_id = ? AND year = ?")
    if stmt then
        stmt:bind_int(1, ml_id)
        stmt:bind_int(2, year)
        if stmt:step() then
            local id = stmt:get_int(0)
            stmt:finalize()
            return id
        end
        stmt:finalize()
    end
    
    -- Create new
    local insert_stmt = db:prepare([[
        INSERT INTO seasons (master_league_id, year) VALUES (?, ?)
    ]])
    
    if insert_stmt then
        insert_stmt:bind_int(1, ml_id)
        insert_stmt:bind_int(2, year)
        insert_stmt:step()
        insert_stmt:finalize()
        
        -- Get the ID
        local id_stmt = db:prepare("SELECT last_insert_rowid()")
        if id_stmt then
            id_stmt:step()
            local id = id_stmt:get_int(0)
            id_stmt:finalize()
            return id
        end
    end
    
    return nil
end

-- Add or update squad player
function m.upsert_squad_player(db, ml_id, player_data)
    if not db or not ml_id or not player_data then return false end
    
    -- Check if player exists
    local check_stmt = db:prepare([[
        SELECT id FROM squad_players 
        WHERE master_league_id = ? AND player_name = ?
    ]])
    
    local player_exists = false
    local player_db_id = nil
    
    if check_stmt then
        check_stmt:bind_int(1, ml_id)
        check_stmt:bind_text(2, player_data.name)
        if check_stmt:step() then
            player_exists = true
            player_db_id = check_stmt:get_int(0)
        end
        check_stmt:finalize()
    end
    
    if player_exists then
        -- Update existing player
        local stmt = db:prepare([[
            UPDATE squad_players 
            SET player_id = ?, position = ?, overall_rating = ?, 
                salary = ?, contract_years_remaining = ?, 
                form = ?, is_active = ?, last_updated = CURRENT_TIMESTAMP
            WHERE id = ?
        ]])
        
        if stmt then
            stmt:bind_int(1, player_data.id or 0)
            stmt:bind_text(2, player_data.position or "")
            stmt:bind_int(3, player_data.rating or 0)
            stmt:bind_int(4, player_data.salary or 0)
            stmt:bind_int(5, player_data.contract_years or 0)
            stmt:bind_int(6, player_data.form or 5)
            stmt:bind_int(7, player_data.is_active and 1 or 0)
            stmt:bind_int(8, player_db_id)
            stmt:step()
            stmt:finalize()
            return true
        end
    else
        -- Insert new player
        local stmt = db:prepare([[
            INSERT INTO squad_players
            (master_league_id, player_id, player_name, position, overall_rating,
             salary, contract_years_remaining, form, is_active)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        ]])

        if stmt then
            stmt:bind_int(1, ml_id)
            stmt:bind_int(2, player_data.id or 0)
            stmt:bind_text(3, player_data.name)
            stmt:bind_text(4, player_data.position or "")
            stmt:bind_int(5, player_data.rating or 0)
            stmt:bind_int(6, player_data.salary or 0)
            stmt:bind_int(7, player_data.contract_years or 0)
            stmt:bind_int(8, player_data.form or 5)
            stmt:bind_int(9, player_data.is_active and 1 or 0)
            stmt:step()
            stmt:finalize()
            return true
        end
    end

    return false
end

-- Add season objective
function m.add_season_objective(db, season_id, objective_type, description, target_value, priority)
    if not db or not season_id then return false end

    local stmt = db:prepare([[
        INSERT INTO season_objectives
        (season_id, objective_type, objective_description, target_value, priority)
        VALUES (?, ?, ?, ?, ?)
    ]])

    if stmt then
        stmt:bind_int(1, season_id)
        stmt:bind_text(2, objective_type)
        stmt:bind_text(3, description)
        stmt:bind_text(4, target_value or "")
        stmt:bind_text(5, priority or "medium")
        stmt:step()
        stmt:finalize()
        return true
    end

    return false
end

-- Mark objective as fulfilled
function m.fulfill_objective(db, objective_id)
    if not db or not objective_id then return false end

    local stmt = db:prepare([[
        UPDATE season_objectives
        SET is_fulfilled = 1, fulfilled_date = CURRENT_TIMESTAMP, last_updated = CURRENT_TIMESTAMP
        WHERE id = ?
    ]])

    if stmt then
        stmt:bind_int(1, objective_id)
        stmt:step()
        stmt:finalize()
        return true
    end

    return false
end

-- Get unfulfilled objectives for a season
function m.get_unfulfilled_objectives(db, season_id)
    if not db or not season_id then return {} end

    local objectives = {}
    local stmt = db:prepare([[
        SELECT id, objective_type, objective_description, target_value, priority
        FROM season_objectives
        WHERE season_id = ? AND is_fulfilled = 0
        ORDER BY
            CASE priority
                WHEN 'critical' THEN 1
                WHEN 'high' THEN 2
                WHEN 'medium' THEN 3
                WHEN 'low' THEN 4
            END
    ]])

    if stmt then
        stmt:bind_int(1, season_id)
        while stmt:step() do
            table.insert(objectives, {
                id = stmt:get_int(0),
                type = stmt:get_text(1),
                description = stmt:get_text(2),
                target = stmt:get_text(3),
                priority = stmt:get_text(4)
            })
        end
        stmt:finalize()
    end

    return objectives
end

-- Add sponsor
function m.add_sponsor(db, ml_id, sponsor_name, sponsor_type, contract_value, contract_years)
    if not db or not ml_id then return false end

    local stmt = db:prepare([[
        INSERT INTO sponsors
        (master_league_id, sponsor_name, sponsor_type, contract_value, contract_years_remaining)
        VALUES (?, ?, ?, ?, ?)
    ]])

    if stmt then
        stmt:bind_int(1, ml_id)
        stmt:bind_text(2, sponsor_name)
        stmt:bind_text(3, sponsor_type or "main")
        stmt:bind_int(4, contract_value or 0)
        stmt:bind_int(5, contract_years or 1)
        stmt:step()
        stmt:finalize()
        return true
    end

    return false
end

-- Get active sponsors
function m.get_active_sponsors(db, ml_id)
    if not db or not ml_id then return {} end

    local sponsors = {}
    local stmt = db:prepare([[
        SELECT sponsor_name, sponsor_type, contract_value, contract_years_remaining
        FROM sponsors
        WHERE master_league_id = ? AND is_active = 1
        ORDER BY contract_value DESC
    ]])

    if stmt then
        stmt:bind_int(1, ml_id)
        while stmt:step() do
            table.insert(sponsors, {
                name = stmt:get_text(0),
                type = stmt:get_text(1),
                value = stmt:get_int(2),
                years_remaining = stmt:get_int(3)
            })
        end
        stmt:finalize()
    end

    return sponsors
end

-- Add team staff
function m.add_staff(db, ml_id, staff_type, staff_name, level, salary)
    if not db or not ml_id then return false end

    local stmt = db:prepare([[
        INSERT INTO team_staff
        (master_league_id, staff_type, staff_name, level, salary)
        VALUES (?, ?, ?, ?, ?)
    ]])

    if stmt then
        stmt:bind_int(1, ml_id)
        stmt:bind_text(2, staff_type)
        stmt:bind_text(3, staff_name)
        stmt:bind_int(4, level or 1)
        stmt:bind_int(5, salary or 0)
        stmt:step()
        stmt:finalize()
        return true
    end

    return false
end

-- Get database statistics
function m.get_stats(db)
    if not db then return nil end

    local stats = {}

    -- Count master leagues
    local ml_stmt = db:prepare("SELECT COUNT(*) FROM master_leagues")
    if ml_stmt then
        ml_stmt:step()
        stats.master_leagues = ml_stmt:get_int(0)
        ml_stmt:finalize()
    end

    -- Count total players
    local player_stmt = db:prepare("SELECT COUNT(*) FROM squad_players")
    if player_stmt then
        player_stmt:step()
        stats.total_players = player_stmt:get_int(0)
        player_stmt:finalize()
    end

    -- Count objectives
    local obj_stmt = db:prepare("SELECT COUNT(*) FROM season_objectives WHERE is_fulfilled = 0")
    if obj_stmt then
        obj_stmt:step()
        stats.pending_objectives = obj_stmt:get_int(0)
        obj_stmt:finalize()
    end

    return stats
end

return m

