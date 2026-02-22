--[[
Master League Database Schema
Defines all tables and relationships for comprehensive Master League tracking
]]

local m = {}

-- SQL schema for all Master League tables
m.schema = {
    -- Main Master League save tracking
    master_leagues = [[
        CREATE TABLE IF NOT EXISTS master_leagues (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            savefile TEXT NOT NULL,
            team_name TEXT NOT NULL,
            current_season INTEGER DEFAULT 1,
            salary_budget INTEGER DEFAULT 0,
            transfer_budget INTEGER DEFAULT 0,
            followers INTEGER DEFAULT 0,
            assigned_stadium TEXT,
            league_name TEXT,
            country TEXT,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
            UNIQUE(savefile)
        )
    ]],
    
    -- Season tracking for each Master League
    seasons = [[
        CREATE TABLE IF NOT EXISTS seasons (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            master_league_id INTEGER NOT NULL,
            year INTEGER NOT NULL,
            current_team_position INTEGER,
            points INTEGER DEFAULT 0,
            wins INTEGER DEFAULT 0,
            draws INTEGER DEFAULT 0,
            losses INTEGER DEFAULT 0,
            goals_for INTEGER DEFAULT 0,
            goals_against INTEGER DEFAULT 0,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (master_league_id) REFERENCES master_leagues(id) ON DELETE CASCADE,
            UNIQUE(master_league_id, year)
        )
    ]],
    
    -- League standings for each season
    league_standings = [[
        CREATE TABLE IF NOT EXISTS league_standings (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            season_id INTEGER NOT NULL,
            team_name TEXT NOT NULL,
            position INTEGER NOT NULL,
            points INTEGER DEFAULT 0,
            wins INTEGER DEFAULT 0,
            draws INTEGER DEFAULT 0,
            losses INTEGER DEFAULT 0,
            goals_for INTEGER DEFAULT 0,
            goals_against INTEGER DEFAULT 0,
            goal_difference INTEGER DEFAULT 0,
            last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (season_id) REFERENCES seasons(id) ON DELETE CASCADE,
            UNIQUE(season_id, team_name)
        )
    ]],
    
    -- Top scorers for each season
    season_scorers = [[
        CREATE TABLE IF NOT EXISTS season_scorers (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            season_id INTEGER NOT NULL,
            player_name TEXT NOT NULL,
            team_name TEXT NOT NULL,
            goals INTEGER DEFAULT 0,
            assists INTEGER DEFAULT 0,
            last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (season_id) REFERENCES seasons(id) ON DELETE CASCADE
        )
    ]],
    
    -- Team squad tracking
    squad_players = [[
        CREATE TABLE IF NOT EXISTS squad_players (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            master_league_id INTEGER NOT NULL,
            player_id INTEGER,
            player_name TEXT NOT NULL,
            position TEXT,
            age INTEGER,
            nationality TEXT,
            
            -- Stats
            overall_rating INTEGER,
            offensive_awareness INTEGER,
            ball_control INTEGER,
            dribbling INTEGER,
            tight_possession INTEGER,
            low_pass INTEGER,
            lofted_pass INTEGER,
            finishing INTEGER,
            heading INTEGER,
            place_kicking INTEGER,
            curl INTEGER,
            speed INTEGER,
            acceleration INTEGER,
            kicking_power INTEGER,
            jump INTEGER,
            physical_contact INTEGER,
            balance INTEGER,
            stamina INTEGER,
            defensive_awareness INTEGER,
            ball_winning INTEGER,
            aggression INTEGER,
            goalkeeping INTEGER,
            
            -- Playing styles and skills
            playing_style TEXT,
            skill_1 TEXT,
            skill_2 TEXT,
            skill_3 TEXT,
            skill_4 TEXT,
            skill_5 TEXT,
            
            -- Contract info
            salary INTEGER DEFAULT 0,
            contract_years_remaining INTEGER DEFAULT 0,
            contract_expiry_year INTEGER,
            
            -- Form and condition
            form INTEGER DEFAULT 5,
            condition TEXT DEFAULT 'Normal',
            
            -- Status
            is_active BOOLEAN DEFAULT 1,
            is_injured BOOLEAN DEFAULT 0,
            injury_weeks_remaining INTEGER DEFAULT 0,
            
            last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (master_league_id) REFERENCES master_leagues(id) ON DELETE CASCADE
        )
    ]],
    
    -- Team staff (coaches, physios, scouts, etc.)
    team_staff = [[
        CREATE TABLE IF NOT EXISTS team_staff (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            master_league_id INTEGER NOT NULL,
            staff_type TEXT NOT NULL,  -- 'manager', 'assistant_coach', 'physio', 'medical_team', 'scout'
            staff_name TEXT NOT NULL,
            level INTEGER DEFAULT 1,  -- Staff skill level (1-5 stars)
            specialty TEXT,
            salary INTEGER DEFAULT 0,
            contract_years_remaining INTEGER DEFAULT 0,
            is_active BOOLEAN DEFAULT 1,
            hired_date DATETIME DEFAULT CURRENT_TIMESTAMP,
            last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (master_league_id) REFERENCES master_leagues(id) ON DELETE CASCADE
        )
    ]],

    -- Sponsors
    sponsors = [[
        CREATE TABLE IF NOT EXISTS sponsors (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            master_league_id INTEGER NOT NULL,
            sponsor_name TEXT NOT NULL,
            sponsor_type TEXT,  -- 'main', 'kit', 'stadium', 'equipment'
            contract_value INTEGER DEFAULT 0,
            contract_years_remaining INTEGER DEFAULT 0,
            bonus_conditions TEXT,  -- JSON or text describing bonus conditions
            is_active BOOLEAN DEFAULT 1,
            signed_date DATETIME DEFAULT CURRENT_TIMESTAMP,
            last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (master_league_id) REFERENCES master_leagues(id) ON DELETE CASCADE
        )
    ]],

    -- Season objectives/goals
    season_objectives = [[
        CREATE TABLE IF NOT EXISTS season_objectives (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            season_id INTEGER NOT NULL,
            objective_type TEXT NOT NULL,  -- 'league_position', 'cup_win', 'points', 'sign_player', 'sell_player', 'revenue'
            objective_description TEXT NOT NULL,
            target_value TEXT,  -- e.g., "Top 4", "Win Cup", "80 points"
            priority TEXT DEFAULT 'medium',  -- 'low', 'medium', 'high', 'critical'
            is_fulfilled BOOLEAN DEFAULT 0,
            fulfilled_date DATETIME,
            reward_amount INTEGER DEFAULT 0,
            penalty_amount INTEGER DEFAULT 0,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (season_id) REFERENCES seasons(id) ON DELETE CASCADE
        )
    ]],

    -- Transfer history
    transfers = [[
        CREATE TABLE IF NOT EXISTS transfers (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            master_league_id INTEGER NOT NULL,
            season_id INTEGER,
            player_id INTEGER,
            player_name TEXT NOT NULL,
            transfer_type TEXT NOT NULL,  -- 'buy', 'sell', 'loan_in', 'loan_out', 'free_agent', 'release'
            from_team TEXT,
            to_team TEXT,
            transfer_fee INTEGER DEFAULT 0,
            wage INTEGER DEFAULT 0,
            contract_years INTEGER DEFAULT 0,
            transfer_date DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (master_league_id) REFERENCES master_leagues(id) ON DELETE CASCADE,
            FOREIGN KEY (season_id) REFERENCES seasons(id) ON DELETE SET NULL
        )
    ]],

    -- Match results
    match_results = [[
        CREATE TABLE IF NOT EXISTS match_results (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            season_id INTEGER NOT NULL,
            match_date DATETIME DEFAULT CURRENT_TIMESTAMP,
            competition TEXT,  -- 'league', 'cup', 'champions_league', 'friendly'
            home_team TEXT NOT NULL,
            away_team TEXT NOT NULL,
            home_score INTEGER DEFAULT 0,
            away_score INTEGER DEFAULT 0,
            is_home_match BOOLEAN,  -- 1 if we are home team
            result TEXT,  -- 'win', 'draw', 'loss'
            attendance INTEGER,
            man_of_match TEXT,
            notes TEXT,
            FOREIGN KEY (season_id) REFERENCES seasons(id) ON DELETE CASCADE
        )
    ]],

    -- Player performance in matches
    player_match_stats = [[
        CREATE TABLE IF NOT EXISTS player_match_stats (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            match_id INTEGER NOT NULL,
            player_id INTEGER,
            player_name TEXT NOT NULL,
            position TEXT,
            minutes_played INTEGER DEFAULT 0,
            goals INTEGER DEFAULT 0,
            assists INTEGER DEFAULT 0,
            shots INTEGER DEFAULT 0,
            shots_on_target INTEGER DEFAULT 0,
            passes INTEGER DEFAULT 0,
            pass_accuracy REAL DEFAULT 0.0,
            tackles INTEGER DEFAULT 0,
            interceptions INTEGER DEFAULT 0,
            fouls INTEGER DEFAULT 0,
            yellow_cards INTEGER DEFAULT 0,
            red_cards INTEGER DEFAULT 0,
            rating REAL DEFAULT 0.0,
            FOREIGN KEY (match_id) REFERENCES match_results(id) ON DELETE CASCADE
        )
    ]],

    -- Youth academy players
    youth_academy = [[
        CREATE TABLE IF NOT EXISTS youth_academy (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            master_league_id INTEGER NOT NULL,
            player_name TEXT NOT NULL,
            position TEXT,
            age INTEGER,
            nationality TEXT,
            potential_rating INTEGER,
            current_rating INTEGER,
            joined_academy_date DATETIME DEFAULT CURRENT_TIMESTAMP,
            promoted_to_squad BOOLEAN DEFAULT 0,
            promotion_date DATETIME,
            last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (master_league_id) REFERENCES master_leagues(id) ON DELETE CASCADE
        )
    ]],

    -- Scouting reports
    scouting_reports = [[
        CREATE TABLE IF NOT EXISTS scouting_reports (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            master_league_id INTEGER NOT NULL,
            player_id INTEGER,
            player_name TEXT NOT NULL,
            current_team TEXT,
            position TEXT,
            age INTEGER,
            overall_rating INTEGER,
            potential_rating INTEGER,
            estimated_value INTEGER,
            scout_rating INTEGER,  -- 1-5 stars
            scout_notes TEXT,
            interest_level TEXT DEFAULT 'watching',  -- 'watching', 'interested', 'target', 'negotiating', 'rejected'
            scouted_date DATETIME DEFAULT CURRENT_TIMESTAMP,
            last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (master_league_id) REFERENCES master_leagues(id) ON DELETE CASCADE
        )
    ]]
}

-- Create all tables in the database
function m.create_all_tables(db)
    if not db then
        return false, "Database not provided"
    end

    local tables_created = 0
    local tables_failed = 0

    for table_name, create_sql in pairs(m.schema) do
        local success = db:exec(create_sql)
        if success then
            tables_created = tables_created + 1
            log(string.format("database-schema: Created table '%s'", table_name))
        else
            tables_failed = tables_failed + 1
            log(string.format("database-schema: Failed to create table '%s'", table_name))
        end
    end

    log(string.format("database-schema: Created %d tables, %d failed", tables_created, tables_failed))
    return tables_created > 0, string.format("%d tables created", tables_created)
end

-- Create indexes for better query performance
function m.create_indexes(db)
    if not db then
        return false
    end

    local indexes = {
        "CREATE INDEX IF NOT EXISTS idx_seasons_ml ON seasons(master_league_id)",
        "CREATE INDEX IF NOT EXISTS idx_standings_season ON league_standings(season_id)",
        "CREATE INDEX IF NOT EXISTS idx_scorers_season ON season_scorers(season_id)",
        "CREATE INDEX IF NOT EXISTS idx_squad_ml ON squad_players(master_league_id)",
        "CREATE INDEX IF NOT EXISTS idx_staff_ml ON team_staff(master_league_id)",
        "CREATE INDEX IF NOT EXISTS idx_sponsors_ml ON sponsors(master_league_id)",
        "CREATE INDEX IF NOT EXISTS idx_objectives_season ON season_objectives(season_id)",
        "CREATE INDEX IF NOT EXISTS idx_transfers_ml ON transfers(master_league_id)",
        "CREATE INDEX IF NOT EXISTS idx_matches_season ON match_results(season_id)",
        "CREATE INDEX IF NOT EXISTS idx_player_stats_match ON player_match_stats(match_id)",
        "CREATE INDEX IF NOT EXISTS idx_youth_ml ON youth_academy(master_league_id)",
        "CREATE INDEX IF NOT EXISTS idx_scouting_ml ON scouting_reports(master_league_id)",
    }

    for _, index_sql in ipairs(indexes) do
        db:exec(index_sql)
    end

    log("database-schema: Created performance indexes")
    return true
end

return m

