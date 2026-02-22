# Future Projects & Ideas for PES 2021 Sider7 Mods

## Commentary Server Enhancements

### In-Game Commentator Graphics
- **Goal**: Modify the in-game graphics that display commentator names/photos
- **Feasibility**: Should be possible - these graphics are stored somewhere in game files
- **Implementation**:
  - Research where commentator UI assets are stored (likely in CPK files)
  - Use livecpk to replace graphics based on active commentary pack
  - Update commentary-server.lua to handle UI asset mapping
  - Create map.txt entries linking commentary packs to UI graphics

---

## Master League Companion System

A comprehensive career mode enhancement system that adds depth and realism to Master League.

### 1. Staff Management System

Create hiring system for various team staff roles with detailed attributes:

#### Staff Categories & Attributes

**Medical Team**
- 25 unique entries with:
  - Name
  - Nationality
  - Salary (monthly/yearly)
  - Skill Level (1-99)
  - Special Skills (injury prevention, recovery speed, diagnosis accuracy)
  - Benefits Provided (reduce injury time by X%, prevent injuries Y% chance)
  - Contract Length
  - Morale Impact

**Psychologist**
- 25 unique entries with:
  - Name
  - Nationality
  - Salary
  - Skill Level
  - Special Skills (team morale, individual counseling, pressure management)
  - Benefits (morale boost, form arrow stability, mental resilience)
  - Specialization (young players, veterans, star players)

**Physical Trainer**
- 25 unique entries with:
  - Name
  - Nationality
  - Salary
  - Skill Level
  - Special Skills (stamina training, speed development, strength building)
  - Benefits (stamina +X, speed +Y, injury resistance)
  - Training Philosophy (intensive, balanced, recovery-focused)

**Tactics Analyst**
- 25 unique entries with:
  - Name
  - Nationality
  - Salary
  - Skill Level
  - Special Skills (formation analysis, opponent scouting, set piece design)
  - Benefits (tactical awareness boost, formation effectiveness)
  - Expertise Areas (defensive, offensive, counter-attack)

**Scout/Seeker**
- 25 unique entries with:
  - Name
  - Nationality
  - Salary
  - Skill Level
  - Special Skills (youth discovery, bargain hunting, international network)
  - Benefits (find hidden gems, negotiate better prices, wider search radius)
  - Regional Expertise (South America, Europe, Asia, Africa)

**Tactics Helper/Assistant Coach**
- 25 unique entries with:
  - Name
  - Nationality
  - Salary
  - Skill Level
  - Special Skills (match preparation, substitution advice, formation tweaking)
  - Benefits (team chemistry, tactical flexibility)
  - Preferred Formations (4-3-3, 4-4-2, 3-5-2, etc.)

### 2. Tactical Intelligence System

**Formation Counter-Analysis**
- Database of soccer formations and their strengths/weaknesses
- Tactics helper provides insights on countering opponent formations
- Examples:
  - vs 4-4-2: "Use wide wingers to exploit flanks, overload midfield with 4-3-3"
  - vs 3-5-2: "Target wing-backs with fast wingers, exploit space behind them"
  - vs 4-3-3: "Compact midfield with 4-5-1, counter-attack through center"
  - vs 5-3-2: "Patient possession, switch play, use CAM to unlock defense"

**Pre-Match Tactical Advice**
- Based on opponent's formation, team strength, and home/away status
- Suggested player roles and instructions
- Set piece recommendations

### 3. Random Events System

**Season Events Database**
- List of random events that can occur during the season
- Events affect team morale, player availability, finances, or performance

**Event Categories**:

**Injuries**
- Long-term injuries (ACL, broken bones)
- Short-term injuries (muscle strains, sprains)
- Training ground accidents
- Impact: Player unavailable for X weeks, team morale affected

**Travel & Logistics**
- Flight delays affecting preparation
- Lost luggage with equipment
- Hotel issues during away games
- Impact: Stamina penalty, morale drop

**Personal Issues**
- Family emergencies
- Contract disputes
- Homesickness (foreign players)
- Relationship problems
- Impact: Form arrow drop, transfer request, morale issues

**Weather & Environment**
- Heat waves affecting training
- Cold snaps requiring indoor training
- Pitch conditions (frozen, waterlogged)
- Impact: Stamina training reduced, injury risk increased

**Media & Public**
- Positive press coverage (morale boost)
- Negative media attention (morale drop)
- Fan protests or celebrations
- Social media incidents
- Impact: Morale, pressure, form

**Club Infrastructure**
- Training facility upgrades/issues
- Stadium renovations
- Youth academy improvements
- Impact: Training effectiveness, finances, youth development

### 4. Management Objectives System

**Board Directives**
- List of objectives that club management assigns to you
- Success/failure affects job security and budget

**Objective Types**:

**Transfer Objectives**
- "Sign at least 2 players from South America"
- "Recruit a striker under 23 years old"
- "Sign a player from [specific league]"
- "Sell players to raise €X million"
- "Promote at least 1 youth player to first team"

**Player Usage**
- "Give [Player Name] at least 20 starts this season"
- "Develop young players - use U23s for 30% of minutes"
- "Rotate squad - no player over 40 appearances"

**Competition Results**
- "Finish in top 4 of the league"
- "Reach quarter-finals of cup competition"
- "Win the league title"
- "Avoid relegation"
- "Qualify for continental competition"

**Financial Objectives**
- "Do not qualify for [competition] to save costs"
- "Reduce wage bill by 15%"
- "Generate €X from player sales"
- "Stay within budget - no overspending"

**Youth Development**
- "Promote 3 youth players to senior squad"
- "Win youth league"
- "Develop players for future sale"

### 5. Sponsorship System

**Sponsor Database**
- List of fictional/real sponsors with varying benefits
- Contracts with conditions and rewards

**Sponsor Types**:

**Kit Sponsors**
- Conditions: Finish top 6, play in continental competition, X social media followers
- Benefits: €X per season, bonus kits, morale boost
- Duration: 1-3 seasons

**Equipment Sponsors**
- Conditions: Use specific ball, wear specific boots
- Benefits: Training equipment upgrades, injury reduction
- Special: Exclusive boots for star players (+1 to certain stats)

**Travel Sponsors**
- Conditions: Minimum away games
- Benefits: Reduced travel fatigue, better accommodation
- Special: Private jet for long trips (stamina bonus)

**Nutrition Sponsors**
- Conditions: Promote healthy eating
- Benefits: Stamina boost, injury recovery speed
- Special: Performance drinks (+2 stamina for matches)

**Technology Sponsors**
- Conditions: Use analytics software
- Benefits: Better scouting, tactical insights
- Special: VR training (skill development boost)

**Local Sponsors**
- Conditions: Community engagement
- Benefits: Fan morale, local player discounts
- Special: Youth academy funding

### 6. Player Development System

**Performance-Based Improvements**
- Track player performance across matches
- Automatic stat improvements based on real performance

**Tracking Metrics**:
- Goals scored → Finishing +1
- Assists → Passing +1
- Clean sheets (defenders/GK) → Defensive stats +1
- Dribbles completed → Dribbling +1
- Tackles won → Ball Winning +1
- Distance covered → Stamina +1

**Development Thresholds**:
- Excellent performance (3+ matches) → +1 to relevant stat
- Good season (20+ good performances) → +2-3 overall
- Poor season → -1 to form/morale related stats
- Age factor: U23 develop faster, 30+ slower/decline

**Training Focus**:
- Assign individual training programs
- Physical, Technical, Tactical, Mental categories
- Results visible over 4-8 weeks

### 7. Data Persistence System

**SQLite Database Implementation**
- Store all Master League Companion data in local SQLite database
- Persistent across game sessions
- Easy to query and update

**Database Schema**:

```sql
-- Staff table
CREATE TABLE staff (
    id INTEGER PRIMARY KEY,
    name TEXT,
    role TEXT, -- medical, psychologist, physical, tactics, scout, assistant
    nationality TEXT,
    salary INTEGER,
    skill_level INTEGER,
    special_skills TEXT, -- JSON array
    benefits TEXT, -- JSON object
    contract_length INTEGER,
    hire_date TEXT
);

-- Events table
CREATE TABLE season_events (
    id INTEGER PRIMARY KEY,
    event_type TEXT,
    description TEXT,
    date TEXT,
    affected_player_id INTEGER,
    impact TEXT, -- JSON object
    resolved BOOLEAN
);

-- Objectives table
CREATE TABLE management_objectives (
    id INTEGER PRIMARY KEY,
    season INTEGER,
    objective_type TEXT,
    description TEXT,
    conditions TEXT, -- JSON object
    reward INTEGER,
    penalty INTEGER,
    status TEXT, -- pending, completed, failed
    deadline TEXT
);

-- Sponsors table
CREATE TABLE sponsors (
    id INTEGER PRIMARY KEY,
    name TEXT,
    sponsor_type TEXT,
    conditions TEXT, -- JSON object
    benefits TEXT, -- JSON object
    contract_value INTEGER,
    contract_start TEXT,
    contract_end TEXT,
    active BOOLEAN
);

-- Player development tracking
CREATE TABLE player_performance (
    id INTEGER PRIMARY KEY,
    player_id INTEGER,
    match_date TEXT,
    goals INTEGER,
    assists INTEGER,
    rating REAL,
    stats_improved TEXT -- JSON array of stats that should improve
);

-- Milestones table
CREATE TABLE milestones (
    id INTEGER PRIMARY KEY,
    milestone_type TEXT, -- followers, wins, trophies, etc.
    threshold INTEGER,
    description TEXT,
    achieved BOOLEAN,
    achieved_date TEXT,
    celebration_shown BOOLEAN
);

-- Followers tracking
CREATE TABLE followers (
    id INTEGER PRIMARY KEY,
    date TEXT,
    follower_count INTEGER,
    change_reason TEXT
);
```

**Data Operations**:
- Save game state after each match
- Load data on module initialization
- Export/import functionality for backup
- Statistics and reports generation

### 8. Custom Match Messages

**Replace Default ML Messages**
- Modify messages shown between matches in Master League
- More immersive and contextual content

**Message Types**:

**Pre-Match**
- Team news and injury updates
- Opponent analysis from tactics helper
- Board pressure/expectations
- Fan sentiment
- Weather forecast

**Post-Match**
- Match report with key stats
- Player ratings and standout performances
- Injury reports
- Press conference highlights
- Social media reactions
- League table updates
- Next opponent preview

**Weekly Updates**
- Training ground reports
- Youth academy progress
- Transfer rumors
- Sponsor feedback
- Staff recommendations
- Financial summary

**Monthly Reports**
- Performance review
- Objective progress
- Budget status
- Player development summary
- Fan satisfaction rating
- Media coverage analysis

### 9. Followers & Milestone Celebrations

**Social Media Followers System**
- Track team's social media following
- Followers increase/decrease based on performance

**Follower Growth Factors**:
- Win matches: +100-1000 followers
- Win trophies: +5000-50000 followers
- Sign star players: +1000-10000 followers
- Lose badly: -500-5000 followers
- Relegation: -10000+ followers
- Promotion: +20000+ followers

**Milestone Thresholds**:
- 10,000 followers - "Local Heroes"
- 50,000 followers - "Regional Fame"
- 100,000 followers - "National Recognition"
- 500,000 followers - "Continental Stars"
- 1,000,000 followers - "Global Brand"
- 5,000,000 followers - "Legendary Status"

**Celebration Events**:
- Special overlay message when milestone reached
- In-game celebration (if possible via animation)
- Sponsor interest increases
- Merchandise sales boost (financial bonus)
- Player morale boost
- Media coverage increase

**Other Milestones**:
- 100 wins as manager
- 50 clean sheets
- 100 goals scored
- First trophy
- Unbeaten run (10, 20, 30 games)
- Promotion achievement
- European qualification
- Youth player debuts (10, 25, 50)

---

## Overlay System Enhancements

### 10. Startup Module Display

**Auto-Open on Game Start**
- Overlay automatically opens when game launches
- Shows which modules are currently enabled/disabled
- Quick status overview

**Startup Screen Layout**:
```
╔════════════════════════════════════════════════╗
║        SIDER7 - MODULES LOADED                 ║
╠════════════════════════════════════════════════╣
║ GAMEPLAY MODS:                                 ║
║  ✓ Dynamic Difficulty                          ║
║  ✓ AI Tweaks                                   ║
║  ✗ Unlimited Stamina                           ║
║                                                ║
║ CONTENT SERVERS:                               ║
║  ✓ Kit Server (1250 kits loaded)               ║
║  ✓ Ball Server (45 balls loaded)               ║
║  ✓ Stadium Server (78 stadiums loaded)         ║
║  ✓ Commentary Server (English - Martin Tyler)  ║
║                                                ║
║ CAMERA MODS:                                   ║
║  ✓ Broadcast Camera                            ║
║  ✓ Replay Camera                               ║
║                                                ║
║ CAREER MODE:                                   ║
║  ✓ Master League Companion                     ║
║                                                ║
║ Press [SPACE] to close                         ║
╚════════════════════════════════════════════════╝
```

**Features**:
- Color coding (green for enabled, red for disabled)
- Module count/stats (kits loaded, etc.)
- Quick enable/disable toggles
- Auto-close after 5 seconds (or manual close)

### 11. Module Categorization

**Organize Modules by Type**
- Group modules in overlay menu by category
- Easier navigation with 30+ modules

**Categories**:

1. **Gameplay Mods**
   - Dynamic_Difficulty.lua
   - AI_Tweaks.lua
   - awaygoals.lua
   - gameplay-mods.lua

2. **Content Servers**
   - kserv.lua
   - BallServer.lua
   - StadiumServer.lua
   - commentary-server.lua
   - RefKitServer.lua
   - ScoreboardServer.lua
   - AdboardServer.lua

3. **Camera Mods**
   - CommonCam.lua
   - BroadCastCam.lua
   - ReplayCam.lua
   - CamZoom.lua
   - CamAngle.lua

4. **Visual Enhancements**
   - intro.lua
   - fans.lua
   - banners.lua
   - corner-flags.lua
   - trophy.lua

5. **Career Mode**
   - MasterLeagueCompanion.lua (future)
   - PlayerEditor.lua (future)

6. **Utilities**
   - lib/CommonLib.lua
   - lib/nesalib.lua
   - env.lua

**Navigation**:
- [1]/[~] to switch categories
- [2]/[3] to switch modules within category
- [ENTER] to toggle module on/off
- [SPACE] to close overlay

### 12. Animation Support from Overlay

**Goal**: Trigger in-game animations from overlay
- Celebrations for milestones
- Visual feedback for events
- Enhanced user experience

**Research Needed**:
- Can Sider7 trigger game animations?
- Are animation IDs accessible?
- Can we call animation functions from Lua?

**Potential Use Cases**:
- Milestone celebration: Trophy lift animation
- Staff hired: Handshake animation
- Objective completed: Fireworks/confetti
- Sponsor signed: Banner reveal
- Player development: Training montage

**Implementation Ideas**:
```lua
-- Hypothetical API
function trigger_celebration(animation_id)
    -- Call game's animation system
    -- animation_id could be:
    -- 1 = trophy_lift
    -- 2 = team_huddle
    -- 3 = fireworks
    -- 4 = confetti
    -- etc.
end
```

**Fallback**:
- If animations not possible, use overlay graphics
- Display celebration messages with ASCII art
- Play sound effects (if Sider7 supports audio)

---

## Cheat Table Integration

### 13. Player Editor Module (Using CT Memory Addresses)

**Goal**: Create Sider7 module that uses Cheat Table's discovered memory addresses
- Real-time player editing from overlay
- No need to alt-tab to Cheat Engine
- Automated player modifications based on performance

**Implementation Approach**:

```lua
-- player-editor-ct.lua
local m = {}

-- Memory addresses from Cheat Table
local PLAYER_PTR = nil
local OFFSETS = {
    PLAYER_ID = 0x30,
    PLAYER_NAME = 0x38,
    COMMENTARY_ID = 0x34,
    NATIONALITY = 0x??, -- need to find from CT
    HEIGHT = 0x??,
    WEIGHT = 0x??,
    AGE = 0x??,

    -- Skills (need exact offsets from CT)
    OFFENSIVE_AWARENESS = 0x03,
    BALL_CONTROL = 0x06,
    DRIBBLING = 0x??,
    SPEED = 0x??,
    ACCELERATION = 0x??,
    STAMINA = 0x??,
    -- ... all other stats
}

-- AOB pattern from Cheat Table
local PLAYER_PATTERN = "CB B8 02 00 00 00 0F 1F 40 00 66 0F 1F 84 00 00 00 00 00 0F 10 02 0F 11 01"

function m.init(ctx)
    -- Find player pointer using CT's AOB pattern
    -- (would need memory scanning capability in Sider7)

    ctx.register("overlay_on", m.overlay_on)
    ctx.register("key_down", m.key_down)
end

function m.read_player_stat(offset, size)
    if not PLAYER_PTR then return nil end
    -- Read memory at PLAYER_PTR + offset
    -- return value
end

function m.write_player_stat(offset, value, size)
    if not PLAYER_PTR then return end
    -- Write value to memory at PLAYER_PTR + offset
end

function m.overlay_on(ctx)
    if PLAYER_PTR then
        local player_id = m.read_player_stat(OFFSETS.PLAYER_ID, 4)
        local speed = m.read_player_stat(OFFSETS.SPEED, 1)

        return string.format(
            "Player Editor | ID: %d | Speed: %d\n" ..
            "[Q/W] Speed ±1 | [A/S] Acceleration ±1\n" ..
            "[E] Edit All Stats",
            player_id or 0, speed or 0
        )
    end
    return "Player Editor: No player selected"
end

function m.key_down(ctx, vkey)
    if vkey == 0x51 then -- Q key
        local current = m.read_player_stat(OFFSETS.SPEED, 1)
        if current and current < 99 then
            m.write_player_stat(OFFSETS.SPEED, current + 1, 1)
        end
    elseif vkey == 0x57 then -- W key
        local current = m.read_player_stat(OFFSETS.SPEED, 1)
        if current and current > 40 then
            m.write_player_stat(OFFSETS.SPEED, current - 1, 1)
        end
    end
    -- ... more key handlers
end

return m
```

**Requirements**:
- Sider7 needs memory read/write capabilities
- Need to extract exact offsets from Cheat Table
- Test compatibility (won't conflict with CT if both used)

**Benefits**:
- Edit players without leaving game
- Automate stat changes based on performance
- Integrate with Master League Companion development system
- No need for Cheat Engine running

---

## External API Integration

### 14. API Calls & Python Integration

**Goal**: Allow Sider7 modules to make external API calls or execute Python scripts
- Fetch real-world data (player stats, team info, weather)
- Use AI/ML for tactical analysis
- Generate content dynamically
- Cloud save/sync functionality

**Use Cases**:

**Real Player Stats**
- Fetch current season stats from football APIs
- Update player attributes based on real performance
- Sync with FIFA/PES databases

**Weather Integration**
- Get real weather for stadium locations
- Affect gameplay (rain = slippery pitch, heat = stamina drain)
- Realistic match conditions

**Tactical AI**
- Send match data to Python ML model
- Get tactical recommendations
- Formation optimization
- Player role suggestions

**Content Generation**
- Generate random player names (via API)
- Create realistic staff members
- Generate news articles
- Social media posts

**Cloud Features**
- Save Master League data to cloud
- Share tactics/formations with community
- Download community-created content
- Leaderboards and statistics

**Implementation Options**:

**Option 1: HTTP Requests from Lua**
```lua
-- Using LuaSocket or similar
local http = require("socket.http")
local json = require("json")

function fetch_player_stats(player_name)
    local url = "https://api.football-data.org/v4/players?name=" .. player_name
    local response = http.request(url)
    local data = json.decode(response)
    return data
end
```

**Option 2: Python Bridge**
```lua
-- Execute Python script and capture output
function call_python(script_path, args)
    local command = string.format("python %s %s", script_path, args)
    local handle = io.popen(command)
    local result = handle:read("*a")
    handle:close()
    return result
end

-- Example: Tactical analysis
local tactics = call_python("scripts/tactical_ai.py", "4-3-3 vs 4-4-2")
```

**Option 3: Local REST API**
```lua
-- Run Python Flask/FastAPI server locally
-- Sider7 modules make HTTP requests to localhost

-- Python server (tactical_api.py):
-- from flask import Flask, request, jsonify
-- app = Flask(__name__)
--
-- @app.route('/analyze_formation', methods=['POST'])
-- def analyze_formation():
--     data = request.json
--     # ML model analysis
--     return jsonify({"recommendation": "Use 4-3-3"})

-- Lua module:
function get_tactical_advice(my_formation, opponent_formation)
    local response = http.post("http://localhost:5000/analyze_formation", {
        my_formation = my_formation,
        opponent_formation = opponent_formation
    })
    return json.decode(response)
end
```

**Security Considerations**:
- Validate all external data
- Rate limiting for API calls
- Local-only Python execution
- No sensitive data transmission
- Optional feature (can be disabled)

**Configuration**:
```ini
; sider.ini additions
[api]
enabled = 1
python_path = C:\Python39\python.exe
api_server = http://localhost:5000
timeout = 5000
cache_enabled = 1
```

---

## Implementation Priority

### Phase 1 (Quick Wins)
1. ✅ Overlay startup screen with module status
2. ✅ Module categorization in overlay
3. ✅ Commentary server graphics modification

### Phase 2 (Core Features)
4. ⏳ Master League Companion - Basic structure
5. ⏳ SQLite database integration
6. ⏳ Staff management system
7. ⏳ Random events system

### Phase 3 (Advanced Features)
8. ⏳ Player development tracking
9. ⏳ Management objectives
10. ⏳ Sponsorship system
11. ⏳ Followers & milestones

### Phase 4 (Integration)
12. ⏳ Cheat Table memory integration
13. ⏳ Player editor module
14. ⏳ Custom match messages

### Phase 5 (External)
15. ⏳ Python bridge
16. ⏳ API integration
17. ⏳ Animation support (if possible)

---

## Technical Requirements

### Sider7 Capabilities Needed
- ✅ Lua scripting (already available)
- ✅ Memory read/write (check if available)
- ✅ File I/O (for SQLite)
- ✅ Overlay system (already available)
- ⚠️ HTTP requests (may need LuaSocket)
- ⚠️ Process execution (for Python bridge)
- ❓ Animation triggering (research needed)
- ❓ Audio playback (research needed)

### External Dependencies
- SQLite3 (Lua binding: lsqlite3)
- LuaSocket (for HTTP requests)
- JSON library (dkjson or cjson)
- Python 3.9+ (for ML/API features)
- Flask/FastAPI (for local API server)

### Development Tools
- Cheat Engine (for memory research)
- SQLite Browser (for database management)
- Python IDE (for API development)
- Text editor (for Lua modules)

---

## Notes & Reminders

⚠️ **CRITICAL**: Never modify or delete the overlay system functionality (module switching, toggle, navigation)

✅ **Best Practices**:
- Test each module independently before integration
- Keep database schema flexible for future additions
- Document all memory offsets discovered
- Version control all Lua modules
- Backup database before major changes
- Provide user configuration options
- Handle errors gracefully (don't crash game)

📝 **Research Needed**:
- Exact memory offsets from Cheat Table for all player stats
- Sider7's memory manipulation capabilities
- Animation system accessibility
- Audio playback support
- HTTP request capabilities in LuaJIT
- Process execution permissions


