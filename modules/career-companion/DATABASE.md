# Master League Database Documentation

This document describes the complete database schema for Master League tracking in PES 2021.

## 📊 Database Overview

The Master League database (`career-data.sqlite`) tracks comprehensive career mode data including:
- Master League saves and seasons
- Squad players with detailed stats
- Team staff (coaches, physios, scouts)
- Sponsors and contracts
- Season objectives and achievements
- Transfer history
- Match results and player performance
- Youth academy players
- Scouting reports

## 🗂️ Database Tables

### 1. `master_leagues` - Main Save Tracking

Stores information about each Master League save file.

| Column | Type | Description |
|--------|------|-------------|
| `id` | INTEGER | Primary key |
| `savefile` | TEXT | Save file name (unique) |
| `team_name` | TEXT | Current team name |
| `current_season` | INTEGER | Current season number |
| `salary_budget` | INTEGER | Available salary budget |
| `transfer_budget` | INTEGER | Available transfer budget |
| `followers` | INTEGER | Number of team followers |
| `assigned_stadium` | TEXT | Stadium name |
| `league_name` | TEXT | League name |
| `country` | TEXT | Country |
| `created_at` | DATETIME | Record creation timestamp |
| `last_updated` | DATETIME | Last update timestamp |

**Example:**
```sql
INSERT INTO master_leagues (savefile, team_name, salary_budget, transfer_budget)
VALUES ('MyCareer_2025', 'Manchester United', 5000000, 150000000);
```

---

### 2. `seasons` - Season Tracking

Tracks each season within a Master League save.

| Column | Type | Description |
|--------|------|-------------|
| `id` | INTEGER | Primary key |
| `master_league_id` | INTEGER | Foreign key to master_leagues |
| `year` | INTEGER | Season year |
| `current_team_position` | INTEGER | Current league position |
| `points` | INTEGER | Total points |
| `wins` | INTEGER | Number of wins |
| `draws` | INTEGER | Number of draws |
| `losses` | INTEGER | Number of losses |
| `goals_for` | INTEGER | Goals scored |
| `goals_against` | INTEGER | Goals conceded |

**Example:**
```sql
INSERT INTO seasons (master_league_id, year, current_team_position, points)
VALUES (1, 2025, 3, 65);
```

---

### 3. `league_standings` - Full League Table

Stores complete league standings for each season.

| Column | Type | Description |
|--------|------|-------------|
| `id` | INTEGER | Primary key |
| `season_id` | INTEGER | Foreign key to seasons |
| `team_name` | TEXT | Team name |
| `position` | INTEGER | League position |
| `points` | INTEGER | Total points |
| `wins` | INTEGER | Wins |
| `draws` | INTEGER | Draws |
| `losses` | INTEGER | Losses |
| `goals_for` | INTEGER | Goals scored |
| `goals_against` | INTEGER | Goals conceded |
| `goal_difference` | INTEGER | Goal difference |

---

### 4. `season_scorers` - Top Scorers

Tracks top scorers for each season.

| Column | Type | Description |
|--------|------|-------------|
| `id` | INTEGER | Primary key |
| `season_id` | INTEGER | Foreign key to seasons |
| `player_name` | TEXT | Player name |
| `team_name` | TEXT | Team name |
| `goals` | INTEGER | Goals scored |
| `assists` | INTEGER | Assists |

---

### 5. `squad_players` - Team Squad

Comprehensive player data for your squad.

| Column | Type | Description |
|--------|------|-------------|
| `id` | INTEGER | Primary key |
| `master_league_id` | INTEGER | Foreign key to master_leagues |
| `player_id` | INTEGER | Game player ID |
| `player_name` | TEXT | Player name |
| `position` | TEXT | Position (CF, SS, AMF, etc.) |
| `age` | INTEGER | Player age |
| `nationality` | TEXT | Nationality |
| **Stats** | | |
| `overall_rating` | INTEGER | Overall rating (0-99) |
| `offensive_awareness` | INTEGER | Offensive awareness stat |
| `ball_control` | INTEGER | Ball control stat |
| `dribbling` | INTEGER | Dribbling stat |
| `tight_possession` | INTEGER | Tight possession stat |
| `low_pass` | INTEGER | Low pass stat |
| `lofted_pass` | INTEGER | Lofted pass stat |
| `finishing` | INTEGER | Finishing stat |
| `heading` | INTEGER | Heading stat |
| `place_kicking` | INTEGER | Place kicking stat |
| `curl` | INTEGER | Curl stat |
| `speed` | INTEGER | Speed stat |
| `acceleration` | INTEGER | Acceleration stat |
| `kicking_power` | INTEGER | Kicking power stat |
| `jump` | INTEGER | Jump stat |
| `physical_contact` | INTEGER | Physical contact stat |
| `balance` | INTEGER | Balance stat |
| `stamina` | INTEGER | Stamina stat |
| `defensive_awareness` | INTEGER | Defensive awareness stat |
| `ball_winning` | INTEGER | Ball winning stat |
| `aggression` | INTEGER | Aggression stat |
| `goalkeeping` | INTEGER | Goalkeeping stat |
| **Skills** | | |
| `playing_style` | TEXT | Playing style |
| `skill_1` to `skill_5` | TEXT | Player skills |
| **Contract** | | |
| `salary` | INTEGER | Weekly/monthly salary |
| `contract_years_remaining` | INTEGER | Years left on contract |
| `contract_expiry_year` | INTEGER | Contract expiry year |
| **Form** | | |
| `form` | INTEGER | Current form (1-8) |
| `condition` | TEXT | Condition (Normal, Good, etc.) |
| **Status** | | |
| `is_active` | BOOLEAN | Is in active squad |
| `is_injured` | BOOLEAN | Is currently injured |
| `injury_weeks_remaining` | INTEGER | Weeks until recovery |

---

### 6. `team_staff` - Coaches and Staff

Tracks all team staff members.

| Column | Type | Description |
|--------|------|-------------|
| `id` | INTEGER | Primary key |
| `master_league_id` | INTEGER | Foreign key to master_leagues |
| `staff_type` | TEXT | Type: manager, assistant_coach, physio, medical_team, scout |
| `staff_name` | TEXT | Staff member name |
| `level` | INTEGER | Skill level (1-5 stars) |
| `specialty` | TEXT | Specialty area |
| `salary` | INTEGER | Salary |
| `contract_years_remaining` | INTEGER | Contract years remaining |
| `is_active` | BOOLEAN | Currently employed |
| `hired_date` | DATETIME | Date hired |

**Example:**
```sql
INSERT INTO team_staff (master_league_id, staff_type, staff_name, level, salary)
VALUES (1, 'physio', 'Dr. Smith', 4, 50000);
```

---

### 7. `sponsors` - Team Sponsors

Tracks sponsorship deals.

| Column | Type | Description |
|--------|------|-------------|
| `id` | INTEGER | Primary key |
| `master_league_id` | INTEGER | Foreign key to master_leagues |
| `sponsor_name` | TEXT | Sponsor company name |
| `sponsor_type` | TEXT | Type: main, kit, stadium, equipment |
| `contract_value` | INTEGER | Contract value |
| `contract_years_remaining` | INTEGER | Years remaining |
| `bonus_conditions` | TEXT | Bonus conditions (JSON/text) |
| `is_active` | BOOLEAN | Currently active |
| `signed_date` | DATETIME | Date signed |

---

### 8. `season_objectives` - Goals and Targets

Tracks season objectives set by the board.

| Column | Type | Description |
|--------|------|-------------|
| `id` | INTEGER | Primary key |
| `season_id` | INTEGER | Foreign key to seasons |
| `objective_type` | TEXT | Type: league_position, cup_win, points, sign_player, sell_player, revenue |
| `objective_description` | TEXT | Description of objective |
| `target_value` | TEXT | Target (e.g., "Top 4", "Win Cup") |
| `priority` | TEXT | Priority: low, medium, high, critical |
| `is_fulfilled` | BOOLEAN | Has been achieved |
| `fulfilled_date` | DATETIME | Date achieved |
| `reward_amount` | INTEGER | Reward for completion |
| `penalty_amount` | INTEGER | Penalty for failure |

**Example:**
```sql
INSERT INTO season_objectives (season_id, objective_type, objective_description, target_value, priority)
VALUES (1, 'league_position', 'Finish in top 4', 'Top 4', 'high');
```

---

### 9. `transfers` - Transfer History

Records all transfers (in and out).

| Column | Type | Description |
|--------|------|-------------|
| `id` | INTEGER | Primary key |
| `master_league_id` | INTEGER | Foreign key to master_leagues |
| `season_id` | INTEGER | Foreign key to seasons |
| `player_id` | INTEGER | Player ID |
| `player_name` | TEXT | Player name |
| `transfer_type` | TEXT | Type: buy, sell, loan_in, loan_out, free_agent, release |
| `from_team` | TEXT | Previous team |
| `to_team` | TEXT | New team |
| `transfer_fee` | INTEGER | Transfer fee |
| `wage` | INTEGER | Player wage |
| `contract_years` | INTEGER | Contract length |
| `transfer_date` | DATETIME | Transfer date |

---

### 10. `match_results` - Match History

Stores results of all matches played.

| Column | Type | Description |
|--------|------|-------------|
| `id` | INTEGER | Primary key |
| `season_id` | INTEGER | Foreign key to seasons |
| `match_date` | DATETIME | Match date |
| `competition` | TEXT | Competition: league, cup, champions_league, friendly |
| `home_team` | TEXT | Home team name |
| `away_team` | TEXT | Away team name |
| `home_score` | INTEGER | Home team score |
| `away_score` | INTEGER | Away team score |
| `is_home_match` | BOOLEAN | Are we the home team |
| `result` | TEXT | Result: win, draw, loss |
| `attendance` | INTEGER | Match attendance |
| `man_of_match` | TEXT | Man of the match |
| `notes` | TEXT | Additional notes |

---

### 11. `player_match_stats` - Individual Match Performance

Detailed player statistics for each match.

| Column | Type | Description |
|--------|------|-------------|
| `id` | INTEGER | Primary key |
| `match_id` | INTEGER | Foreign key to match_results |
| `player_id` | INTEGER | Player ID |
| `player_name` | TEXT | Player name |
| `position` | TEXT | Position played |
| `minutes_played` | INTEGER | Minutes played |
| `goals` | INTEGER | Goals scored |
| `assists` | INTEGER | Assists |
| `shots` | INTEGER | Total shots |
| `shots_on_target` | INTEGER | Shots on target |
| `passes` | INTEGER | Total passes |
| `pass_accuracy` | REAL | Pass accuracy % |
| `tackles` | INTEGER | Tackles made |
| `interceptions` | INTEGER | Interceptions |
| `fouls` | INTEGER | Fouls committed |
| `yellow_cards` | INTEGER | Yellow cards |
| `red_cards` | INTEGER | Red cards |
| `rating` | REAL | Match rating (0-10) |

---

### 12. `youth_academy` - Youth Players

Tracks youth academy prospects.

| Column | Type | Description |
|--------|------|-------------|
| `id` | INTEGER | Primary key |
| `master_league_id` | INTEGER | Foreign key to master_leagues |
| `player_name` | TEXT | Player name |
| `position` | TEXT | Position |
| `age` | INTEGER | Age |
| `nationality` | TEXT | Nationality |
| `potential_rating` | INTEGER | Potential rating |
| `current_rating` | INTEGER | Current rating |
| `joined_academy_date` | DATETIME | Date joined academy |
| `promoted_to_squad` | BOOLEAN | Promoted to first team |
| `promotion_date` | DATETIME | Date promoted |

---

### 13. `scouting_reports` - Player Scouting

Tracks scouted players and transfer targets.

| Column | Type | Description |
|--------|------|-------------|
| `id` | INTEGER | Primary key |
| `master_league_id` | INTEGER | Foreign key to master_leagues |
| `player_id` | INTEGER | Player ID |
| `player_name` | TEXT | Player name |
| `current_team` | TEXT | Current team |
| `position` | TEXT | Position |
| `age` | INTEGER | Age |
| `overall_rating` | INTEGER | Overall rating |
| `potential_rating` | INTEGER | Potential rating |
| `estimated_value` | INTEGER | Estimated transfer value |
| `scout_rating` | INTEGER | Scout rating (1-5 stars) |
| `scout_notes` | TEXT | Scout notes |
| `interest_level` | TEXT | Interest: watching, interested, target, negotiating, rejected |
| `scouted_date` | DATETIME | Date scouted |

---

## 🔗 Relationships

### Visual Entity Relationship Diagram

```mermaid
erDiagram
    master_leagues ||--o{ seasons : "has many"
    master_leagues ||--o{ squad_players : "has many"
    master_leagues ||--o{ team_staff : "has many"
    master_leagues ||--o{ sponsors : "has many"
    master_leagues ||--o{ transfers : "has many"
    master_leagues ||--o{ youth_academy : "has many"
    master_leagues ||--o{ scouting_reports : "has many"

    seasons ||--o{ league_standings : "has many"
    seasons ||--o{ season_scorers : "has many"
    seasons ||--o{ season_objectives : "has many"
    seasons ||--o{ match_results : "has many"
    seasons ||--o{ transfers : "has many"

    match_results ||--o{ player_match_stats : "has many"

    master_leagues {
        int id PK
        string savefile UK
        string team_name
        int current_season
        int salary_budget
        int transfer_budget
        int followers
    }

    seasons {
        int id PK
        int master_league_id FK
        int year
        int current_team_position
        int points
    }

    squad_players {
        int id PK
        int master_league_id FK
        string player_name
        int overall_rating
        int salary
    }

    team_staff {
        int id PK
        int master_league_id FK
        string staff_type
        string staff_name
        int level
    }

    sponsors {
        int id PK
        int master_league_id FK
        string sponsor_name
        int contract_value
    }

    season_objectives {
        int id PK
        int season_id FK
        string objective_type
        bool is_fulfilled
    }

    transfers {
        int id PK
        int master_league_id FK
        int season_id FK
        string player_name
        string transfer_type
        int transfer_fee
    }

    match_results {
        int id PK
        int season_id FK
        string home_team
        string away_team
        int home_score
        int away_score
    }

    player_match_stats {
        int id PK
        int match_id FK
        string player_name
        int goals
        int assists
    }

    youth_academy {
        int id PK
        int master_league_id FK
        string player_name
        int potential_rating
    }

    scouting_reports {
        int id PK
        int master_league_id FK
        string player_name
        string interest_level
    }
```

### Text Representation

```
master_leagues (1) ──→ (many) seasons
                  ├──→ (many) squad_players
                  ├──→ (many) team_staff
                  ├──→ (many) sponsors
                  ├──→ (many) transfers
                  ├──→ (many) youth_academy
                  └──→ (many) scouting_reports

seasons (1) ──→ (many) league_standings
           ├──→ (many) season_scorers
           ├──→ (many) season_objectives
           ├──→ (many) match_results
           └──→ (many) transfers

match_results (1) ──→ (many) player_match_stats
```

### Key Relationships Explained

1. **master_leagues → seasons**: One Master League save can have multiple seasons (1:many)
2. **master_leagues → squad_players**: One save tracks many players (1:many)
3. **seasons → match_results**: Each season has many matches (1:many)
4. **match_results → player_match_stats**: Each match has stats for multiple players (1:many)
5. **seasons → season_objectives**: Each season has multiple objectives to fulfill (1:many)
6. **master_leagues → transfers**: All transfers are tracked per save (1:many)
7. **seasons → transfers**: Transfers are also linked to specific seasons (1:many)

## 📝 Usage Examples

### Create a new Master League save
```lua
local ml_id = db_helpers.get_or_create_master_league(db, "MySave_2025", "Real Madrid")
```

### Update budgets
```lua
db_helpers.update_master_league_budgets(db, ml_id, 5000000, 150000000, 50000)
```

### Add a season objective
```lua
local season_id = db_helpers.get_or_create_season(db, ml_id, 2025)
db_helpers.add_season_objective(db, season_id, "league_position", "Finish Top 4", "Top 4", "high")
```

### Add a sponsor
```lua
db_helpers.add_sponsor(db, ml_id, "Nike", "kit", 10000000, 3)
```

### Add team staff
```lua
db_helpers.add_staff(db, ml_id, "physio", "Dr. Martinez", 5, 75000)
```

## 🔍 Useful Queries

### Get all unfulfilled objectives
```sql
SELECT * FROM season_objectives 
WHERE season_id = ? AND is_fulfilled = 0
ORDER BY priority DESC;
```

### Get squad by position
```sql
SELECT player_name, overall_rating, salary 
FROM squad_players 
WHERE master_league_id = ? AND position = 'CF' AND is_active = 1
ORDER BY overall_rating DESC;
```

### Get transfer spending this season
```sql
SELECT SUM(transfer_fee) as total_spent
FROM transfers
WHERE master_league_id = ? AND season_id = ? AND transfer_type = 'buy';
```

### Get top scorers
```sql
SELECT player_name, SUM(goals) as total_goals
FROM player_match_stats
WHERE match_id IN (SELECT id FROM match_results WHERE season_id = ?)
GROUP BY player_name
ORDER BY total_goals DESC
LIMIT 10;
```

## 🛠️ Database Tools

You can view and edit the database using:
- **DB Browser for SQLite**: https://sqlitebrowser.org/
- **SQLite Studio**: https://sqlitestudio.pl/

Database location: `modules/career-companion/career-data.sqlite`

