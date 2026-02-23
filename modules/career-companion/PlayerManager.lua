-- Player Manager for PES 2021
-- Navigate through categories with [ / ], attributes with PgUp/PgDn, modify with Home/End
-- Lua 5.1 Compatible

local m = {}
m.version = "1.0"
m.author = "LucasPadovan"

-- NOTE: The core logic for UI presentation and attribute management has been 
-- extracted into separate utility files for reuse in other modules:
-- 1. ui-presenter.lua: Handles overlay rendering, viewport calculations, and standard formatting.
-- 2. attribute-manager.lua: Handles memory reading/writing for player attributes and bit manipulation.

-- Module metadata
local CATEGORY = "📂 CAREER: Companion"
local MODULE_NAME = "Player Manager"

-- Key definitions
local KEY_PAGEUP   = 0x21  -- Navigate to previous attribute
local KEY_PAGEDOWN = 0x22  -- Navigate to next attribute
local KEY_HOME     = 0x24  -- Increase/Toggle value
local KEY_END      = 0x23  -- Decrease/Toggle value
local KEY_PREV_CAT = 0xDB  -- [ : Previous Category
local KEY_NEXT_CAT = 0xDD  -- ] : Next Category

-- Map Types: "int", "bool", "select"
-- WARNING: DO NOT SORT THESE MAPS, ACCESS IN THE CODE IS INDEX BASED
local NATIONALITY_MAP = {
    [0]="None", [1]="Afghanistan", [2]="Bahrain", [3]="Bangladesh", [4]="Bhutan", [5]="Brunei", [6]="Cambodia", [7]="China", [8]="Hong Kong", [9]="India", [10]="Indonesia", [11]="Iran", [12]="Iraq", [13]="Japan", [14]="Jordan", [15]="North Korea", [16]="South Korea", [17]="Kuwait", [18]="Laos", [19]="Lebanon", [20]="Macao", [21]="Malaysia", [22]="Maldives", [23]="Mongolia", [24]="Myanmar", [25]="Nepal", [26]="Oman", [27]="Pakistan", [28]="Palestine", [29]="Philippines", [30]="Qatar", [31]="Saudi Arabia", [32]="Singapore", [33]="Sri Lanka", [34]="Syria", [36]="Thailand", [37]="Uae", [38]="Vietnam", [39]="Yemen", [40]="Kyrgyz Republic", [41]="Tajikistan", [42]="Turkmenistan", [43]="East Timor", [44]="Algeria", [45]="Angola", [46]="Benin", [47]="Botswana", [48]="Burkina Faso", [49]="Burundi", [50]="Cameroon", [51]="Cape Verde", [52]="Central African Rep.", [53]="Chad", [54]="The Comoros", [55]="Congo Dr", [56]="Côte d'Ivoire", [57]="Djibouti", [58]="Egypt", [59]="Equatorial Guinea", [60]="Eritrea", [61]="Ethiopia", [62]="Gabon", [63]="Republic of the Gambia", [64]="Ghana", [65]="Guinea", [66]="Guinea-Bissau", [67]="Kenya", [68]="Lesotho", [69]="Liberia", [70]="Libya", [71]="Madagascar", [72]="Malawi", [73]="Mali", [74]="Mauritania", [75]="Mauritius", [76]="Morocco", [77]="Mozambique", [78]="Namibia", [79]="Niger", [80]="Nigeria", [81]="Rwanda", [82]="Sao Tomé and Principe", [83]="Senegal", [84]="Seychelles", [85]="Sierra Leone", [86]="Somalia", [87]="South Africa", [88]="Sudan", [89]="Swaziland", [90]="Tanzania", [91]="Togo", [92]="Tunisia", [93]="Uganda", [94]="Zambia", [95]="Zimbabwe", [98]="Congo", [100]="Réunion", [103]="Anguilla", [104]="Antiqua and Barbuda", [105]="Aruba", [106]="The Bahamas", [107]="Barbados", [108]="Belize", [109]="Bermuda", [110]="Canada", [111]="Cayman Islands", [112]="Costa Rica", [113]="Cuba", [114]="Dominica", [115]="Dominican Republic", [116]="El Salvador", [117]="Grenada", [118]="Guadeloupe", [119]="Guatemala", [120]="Haiti", [121]="Honduras", [122]="Jamaica", [123]="Martinique", [124]="Mexico", [125]="Montserrat", [126]="Netherlands Antilles", [127]="Nicaragua", [128]="Panama", [129]="Puerto Rico", [130]="Saint Kitts and Nevis", [131]="Saint Lucia", [132]="St Vincent and Grenadines", [133]="Trinidad and Tobago", [134]="Turks and Caicos Is.", [135]="United States", [136]="British Virgin Islands", [137]="U.S. Virgin Islands", [138]="French Guiana", [139]="Suriname", [140]="Curaçao", [144]="Argentina", [145]="Bolivia", [146]="Brazil", [147]="Chile", [148]="Colombia", [149]="Ecuador", [150]="Paraguay", [151]="Peru", [152]="Uruguay", [153]="Venezuela", [159]="Gyuana", [161]="American Samoa", [162]="Australia", [163]="Cook Islands", [164]="Fiji", [165]="New Caledonia", [166]="New Zealand", [167]="Papua New Guinea", [168]="Samoa", [169]="Solomon Islands", [170]="Tahiti", [171]="Tonga", [172]="Vanuatu", [176]="Guam", [184]="Palau", [189]="Israel", [190]="Turkey", [191]="Albania", [192]="Andorra", [193]="Armenia", [194]="Austria", [195]="Azerbaijan", [196]="Belarus", [197]="Belgium", [198]="Bosnia and Herzegovina", [199]="Bulgaria", [200]="Croatia", [201]="Cyprus", [202]="Czech Republic", [203]="Denmark", [204]="England", [205]="Estonia", [206]="Faroe Islands", [207]="Finland", [208]="France", [209]="Georgia", [210]="Germany", [211]="Greece", [212]="Hungary", [213]="Iceland", [214]="Ireland", [215]="Italy", [216]="Kazakhstan", [217]="Latvia", [218]="Liechtenstein", [219]="Lithuania", [220]="Luxembourg", [221]="Macedonia", [222]="Malta", [223]="Moldova", [224]="Netherlands", [225]="Northern Ireland", [226]="Norway", [227]="Poland", [228]="Portugal", [229]="Romania", [230]="Russia", [231]="San Marino", [232]="Scotland", [234]="Slovakia", [235]="Slovenia", [236]="Spain", [237]="Sweden", [238]="Switzerland", [239]="Ukraine", [240]="Uzbekistan", [241]="Wales", [245]="Gibraltar", [250]="Monaco", [260]="Others", [298]="Taiwan", [303]="Serbia", [304]="Montenegro", [310]="Sint Maarten", [311]="Kosovo", [312]="South Sudan", 
}

local INFO_MAP = {
    {id = "weight",           name = "Weight",           offset = 0x01, bit_start = 0, bit_length = 8, max = 255, type = "int"},
    {id = "height",           name = "Height",           offset = 0x00, bit_start = 0, bit_length = 8, max = 255, type = "int"},
    {id = "shirt_number",     name = "Shirt Number",     offset = 0x02, bit_start = 0, bit_length = 7, max = 127, type = "int"},
    {id = "nationality",      name = "Nationality",      offset = 0x90, bit_start = 0, bit_length = 16,max = 1000,type = "select", labels = NATIONALITY_MAP},
    {id = "age",              name = "Age",              offset = 0x1C, bit_start = 0, bit_length = 6, max = 63,  type = "int"},
    {id = "stronger_foot",    name = "Stronger Foot",    offset = 0x03, bit_start = 7, bit_length = 1, max = 1,   type = "select", labels = {[0]="Right", [1]="Left"}},
    {id = "name_strip_club",  name = "Name Strip (Club)",offset = 0x75, type = "string", length = 15},
    {id = "name_strip_nat",   name = "Name Strip (Nat)", offset = 0xB2, type = "string", length = 15},
    {id = "wf_usage",         name = "Weak Foot Usage",  offset = 0x23, bit_start = 0, bit_length = 2, max = 3,   type = "select", labels = {[0]="1", [1]="2", [2]="3", [3]="4"}},
    {id = "wf_accuracy",      name = "Weak Foot Accuracy",offset = 0x22, bit_start = 4, bit_length = 2, max = 3,   type = "select", labels = {[0]="1", [1]="2", [2]="3", [3]="4"}},
    {id = "form",             name = "Form",             offset = 0x17, bit_start = 4, bit_length = 3, max = 7,   type = "select", labels = {[0]="1", [1]="2", [2]="3", [3]="4", [4]="5", [5]="6", [6]="7", [7]="8"}},
    {id = "injury_res",       name = "Injury Resistance",offset = 0x22, bit_start = 6, bit_length = 2, max = 2,   type = "select", labels = {[0]="1", [1]="2", [2]="3"}},
    {id = "playing_style",    name = "Playing Style",    offset = 0x1D, bit_start = 3, bit_length = 5, max = 21,  type = "select", labels = {
        [0]="-", [1]="Goal Poacher", [2]="Dummy Runner", [3]="Fox in the Box", [4]="Prolific Winger", 
        [5]="Classic No. 10", [6]="Hole Player", [7]="Box-to-Box", [8]="Anchor Man", [9]="The Destroyer", 
        [10]="Extra Frontman", [11]="Offensive Full-back", [12]="Defensive Full-back", [13]="Target Man", 
        [14]="Creative Playmaker", [15]="Build Up", [16]="Offensive Goalkeeper", [17]="Defensive Goalkeeper", 
        [18]="Roaming Flank", [19]="Cross Specialist", [20]="Orchestrator", [21]="Full-back Finisher"
    }},
}

local POSITION_MAP = {
    {id = "reg_pos", name = "Reg. Position", offset = 0x07, bit_start = 4, bit_length = 4, max = 12, type = "select", labels = {
        [0]="GK", [1]="CB", [2]="LB", [3]="RB", [4]="DMF", [5]="CMF", [6]="LMF", [7]="RMF", [8]="AMF", [9]="LWF", [10]="RWF", [11]="SS", [12]="CF"
    }},
    {id = "cf",  name = "CF", offset = 0x1F, bit_start = 1, bit_length = 2, max = 2, type = "select", labels = {[0]="C", [1]="B", [2]="A"}},
    {id = "ss",  name = "SS", offset = 0x1F, bit_start = 3, bit_length = 2, max = 2, type = "select", labels = {[0]="C", [1]="B", [2]="A"}},
    {id = "lwf", name = "LWF",offset = 0x1F, bit_start = 5, bit_length = 2, max = 2, type = "select", labels = {[0]="C", [1]="B", [2]="A"}},
    {id = "rwf", name = "RWF",offset = 0x20, bit_start = 0, bit_length = 2, max = 2, type = "select", labels = {[0]="C", [1]="B", [2]="A"}},
    {id = "amf", name = "AMF",offset = 0x20, bit_start = 2, bit_length = 2, max = 2, type = "select", labels = {[0]="C", [1]="B", [2]="A"}},
    {id = "lmf", name = "LMF",offset = 0x21, bit_start = 0, bit_length = 2, max = 2, type = "select", labels = {[0]="C", [1]="B", [2]="A"}},
    {id = "rmf", name = "RMF",offset = 0x21, bit_start = 2, bit_length = 2, max = 2, type = "select", labels = {[0]="C", [1]="B", [2]="A"}},
    {id = "cmf", name = "CMF",offset = 0x20, bit_start = 6, bit_length = 2, max = 2, type = "select", labels = {[0]="C", [1]="B", [2]="A"}},
    {id = "dmf", name = "DMF",offset = 0x20, bit_start = 4, bit_length = 2, max = 2, type = "select", labels = {[0]="C", [1]="B", [2]="A"}},
    {id = "lb",  name = "LB", offset = 0x21, bit_start = 6, bit_length = 2, max = 2, type = "select", labels = {[0]="C", [1]="B", [2]="A"}},
    {id = "rb",  name = "RB", offset = 0x22, bit_start = 0, bit_length = 2, max = 2, type = "select", labels = {[0]="C", [1]="B", [2]="A"}},
    {id = "cb",  name = "CB", offset = 0x21, bit_start = 4, bit_length = 2, max = 2, type = "select", labels = {[0]="C", [1]="B", [2]="A"}},
    {id = "gk",  name = "GK", offset = 0x22, bit_start = 2, bit_length = 2, max = 2, type = "select", labels = {[0]="C", [1]="B", [2]="A"}},
}

local ABILITY_MAP = {
    {id = "offensive_awareness", name = "Offensive Awareness", offset = 0x03, bit_start = 0, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "ball_control",        name = "Ball Control",        offset = 0x06, bit_start = 5, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "dribbling",           name = "Dribbling",           offset = 0x05, bit_start = 6, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "tight_possession",    name = "Tight Possession",    offset = 0x08, bit_start = 0, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "low_pass",            name = "Low Pass",            offset = 0x09, bit_start = 6, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "lofted_pass",         name = "Lofted Pass",         offset = 0x0A, bit_start = 5, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "finishing",           name = "Finishing",           offset = 0x08, bit_start = 7, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "heading",             name = "Heading",             offset = 0x0C, bit_start = 0, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "place_kicking",       name = "Place Kicking",       offset = 0x0E, bit_start = 5, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "curl",                name = "Curl",                offset = 0x10, bit_start = 0, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "speed",               name = "Speed",               offset = 0x14, bit_start = 7, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "acceleration",        name = "Acceleration",        offset = 0x18, bit_start = 7, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "kicking_power",       name = "Kicking Power",       offset = 0x18, bit_start = 0, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "jump",                name = "Jump",                offset = 0x19, bit_start = 6, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "physical_contact",    name = "Physical Contact",    offset = 0x15, bit_start = 6, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "balance",             name = "Balance",             offset = 0x16, bit_start = 5, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "stamina",             name = "Stamina",             offset = 0x1A, bit_start = 5, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "defensive_awareness", name = "Defensive Awareness", offset = 0x04, bit_start = 0, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "ball_winning",        name = "Ball Winning",        offset = 0x0C, bit_start = 7, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "aggression",          name = "Aggression",          offset = 0x0D, bit_start = 6, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "gk_awareness",        name = "GK Awareness",        offset = 0x04, bit_start = 7, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "gk_catching",         name = "GK Catching",         offset = 0x10, bit_start = 7, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "gk_clearing",         name = "GK Clearing",         offset = 0x11, bit_start = 6, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "gk_reflexes",         name = "GK Reflexes",         offset = 0x12, bit_start = 5, bit_length = 7, min = 40, max = 99, type = "int"},
    {id = "gk_reach",            name = "GK Reach",            offset = 0x14, bit_start = 0, bit_length = 7, min = 40, max = 99, type = "int"},
}

local SKILL_MAP = {
    {id = "scissors_feint",    name = "Scissors Feint",    offset = 0x24, bit_start = 4, bit_length = 1, max = 1, type = "bool"},
    {id = "double_touch",      name = "Double Touch",      offset = 0x24, bit_start = 5, bit_length = 1, max = 1, type = "bool"},
    {id = "flip_flap",         name = "Flip Flap",         offset = 0x24, bit_start = 6, bit_length = 1, max = 1, type = "bool"},
    {id = "marseille_turn",    name = "Marseille Turn",    offset = 0x24, bit_start = 7, bit_length = 1, max = 1, type = "bool"},
    {id = "sombrero",          name = "Sombrero",          offset = 0x25, bit_start = 0, bit_length = 1, max = 1, type = "bool"},
    {id = "cross_over_turn",   name = "Cross Over Turn",   offset = 0x25, bit_start = 1, bit_length = 1, max = 1, type = "bool"},
    {id = "cut_behind_turn",   name = "Cut Behind & Turn", offset = 0x25, bit_start = 2, bit_length = 1, max = 1, type = "bool"},
    {id = "scotch_move",       name = "Scotch Move",       offset = 0x25, bit_start = 3, bit_length = 1, max = 1, type = "bool"},
    {id = "step_on_skill",     name = "Step On Skill control", offset = 0x29, bit_start = 4, bit_length = 1, max = 1, type = "bool"},
    {id = "heading_skill",     name = "Heading (Skill)",   offset = 0x29, bit_start = 5, bit_length = 1, max = 1, type = "bool"},
    {id = "long_range_drive",  name = "Long Range Drive",  offset = 0x29, bit_start = 6, bit_length = 1, max = 1, type = "bool"},
    {id = "chip_shot_ctrl",    name = "Chip shot control", offset = 0x29, bit_start = 7, bit_length = 1, max = 1, type = "bool"},
    {id = "long_range_shoot",  name = "Long Range Shooting",offset = 0x29, bit_start = 2, bit_length = 1, max = 1, type = "bool"},
    {id = "knuckle_shot",      name = "Knuckle Shot",      offset = 0x25, bit_start = 3, bit_length = 1, max = 1, type = "bool"},
    {id = "dipping_shot",      name = "Dipping Shot",      offset = 0x28, bit_start = 4, bit_length = 1, max = 1, type = "bool"},
    {id = "rising_shots",      name = "Rising Shots",      offset = 0x28, bit_start = 5, bit_length = 1, max = 1, type = "bool"},
    {id = "acrobatic_fin",     name = "Acrobatic Finishing",offset = 0x25, bit_start = 4, bit_length = 1, max = 1, type = "bool"},
    {id = "heel_trick",        name = "Heel Trick",        offset = 0x25, bit_start = 5, bit_length = 1, max = 1, type = "bool"},
    {id = "first_time_shot",   name = "First-time Shot",   offset = 0x25, bit_start = 6, bit_length = 1, max = 1, type = "bool"},
    {id = "one_touch_pass",    name = "One-touch Pass",    offset = 0x25, bit_start = 7, bit_length = 1, max = 1, type = "bool"},
    {id = "through_passing",   name = "Through Passing",   offset = 0x29, bit_start = 3, bit_length = 1, max = 1, type = "bool"},
    {id = "weighted_pass",     name = "Weighted Pass",     offset = 0x26, bit_start = 0, bit_length = 1, max = 1, type = "bool"},
    {id = "pinpoint_cross",    name = "Pinpoint Crossing", offset = 0x26, bit_start = 1, bit_length = 1, max = 1, type = "bool"},
    {id = "outside_curler",    name = "Outside Curler",    offset = 0x26, bit_start = 2, bit_length = 1, max = 1, type = "bool"},
    {id = "rabona",            name = "Rabona",            offset = 0x26, bit_start = 3, bit_length = 1, max = 1, type = "bool"},
    {id = "no_look_pass",      name = "No Look Pass",      offset = 0x27, bit_start = 7, bit_length = 1, max = 1, type = "bool"},
    {id = "low_lofted_pass",   name = "Low Lofted Pass",   offset = 0x26, bit_start = 4, bit_length = 1, max = 1, type = "bool"},
    {id = "gk_low_punt",       name = "GK Low Punt",       offset = 0x26, bit_start = 5, bit_length = 1, max = 1, type = "bool"},
    {id = "gk_high_punt",      name = "GK High Punt",      offset = 0x28, bit_start = 6, bit_length = 1, max = 1, type = "bool"},
    {id = "long_throw",        name = "Long Throw",        offset = 0x26, bit_start = 6, bit_length = 1, max = 1, type = "bool"},
    {id = "gk_long_throw",     name = "GK Long Throw",     offset = 0x26, bit_start = 7, bit_length = 1, max = 1, type = "bool"},
    {id = "penalty_spec",      name = "Penalty Specialist",offset = 0x28, bit_start = 0, bit_length = 1, max = 1, type = "bool"},
    {id = "gk_penalty_saver",  name = "GK Penalty Saver",  offset = 0x28, bit_start = 1, bit_length = 1, max = 1, type = "bool"},
    {id = "gamesmanship",      name = "Gamesmanship",      offset = 0x27, bit_start = 0, bit_length = 1, max = 1, type = "bool"},
    {id = "man_marking",       name = "Man Marking",       offset = 0x27, bit_start = 1, bit_length = 1, max = 1, type = "bool"},
    {id = "track_back",        name = "Track Back",        offset = 0x27, bit_start = 2, bit_length = 1, max = 1, type = "bool"},
    {id = "interception",      name = "Interception",      offset = 0x28, bit_start = 7, bit_length = 1, max = 1, type = "bool"},
    {id = "acrobatic_clear",   name = "Acrobatic Clear",   offset = 0x27, bit_start = 3, bit_length = 1, max = 1, type = "bool"},
    {id = "captaincy",         name = "Captaincy",         offset = 0x27, bit_start = 4, bit_length = 1, max = 1, type = "bool"},
    {id = "super_sub",         name = "Super-Sub",         offset = 0x27, bit_start = 5, bit_length = 1, max = 1, type = "bool"},
    {id = "fighting_spirit",   name = "Fighting Spirit",   offset = 0x27, bit_start = 6, bit_length = 1, max = 1, type = "bool"},
}

local COM_SKILL_MAP = {
    {id = "trickster",         name = "Trickster",         offset = 0x1B, bit_start = 7, bit_length = 1, max = 1, type = "bool"},
    {id = "mazing_run",        name = "Mazing Run",        offset = 0x1F, bit_start = 7, bit_length = 1, max = 1, type = "bool"},
    {id = "speeding_bullet",   name = "Speeding Bullet",   offset = 0x23, bit_start = 6, bit_length = 1, max = 1, type = "bool"},
    {id = "incisive_run",      name = "Incisive Run",      offset = 0x23, bit_start = 7, bit_length = 1, max = 1, type = "bool"},
    {id = "long_ball_expert",  name = "Long Ball Expert",  offset = 0x24, bit_start = 0, bit_length = 1, max = 1, type = "bool"},
    {id = "early_cross",       name = "Early Cross",       offset = 0x24, bit_start = 1, bit_length = 1, max = 1, type = "bool"},
    {id = "long_ranger",       name = "Long Ranger",       offset = 0x24, bit_start = 2, bit_length = 1, max = 1, type = "bool"},
}

local TEAM_RELATED_MAP = {
    {id = "team_role",        name = "Team Role",        offset = 0x150, bit_start = 0, bit_length = 5, max = 22, type = "select", labels = {
        [0]="-", [1]="Youth Prospect", [2]="Protégé", [3]="Team Player", [4]="Playmaker", [5]="Star Player", [6]="Leader", [7]="General", [8]="Creator", [9]="Maestro", [10]="Workhorse", [11]="Smart Player", [12]="Fighter", [13]="Key Player", [14]="Superstar", [15]="Hero", [16]="Virtuoso", [17]="Conductor", [18]="Bandiera", [19]="Legend", [20]="Rising Star", [21]="Bad Boy", [22]="Risk-Taker"
    }},
    {id = "role_level",       name = "Role Level",       offset = 0x143, bit_start = 6, bit_length = 2, max = 3,  type = "int"},
    {id = "lone_wolf",        name = "Team Player/Wolf", offset = 0x151, bit_start = 0, bit_length = 8, signed = true, type = "int"},
    {id = "passion_comp",     name = "Passion/Composure",offset = 0x152, bit_start = 0, bit_length = 8, signed = true, type = "int"},
    {id = "tech_strength",    name = "Tech/Strength",    offset = 0x153, bit_start = 0, bit_length = 8, signed = true, type = "int"},
    {id = "insight_inst",     name = "Insight/Instinct", offset = 0x154, bit_start = 0, bit_length = 8, signed = true, type = "int"},
    {id = "impact",           name = "Impact",           offset = 0x155, bit_start = 0, bit_length = 8, max = 255, type = "int"},
    {id = "affection",        name = "Affection",        offset = 0x13E, bit_start = 0, bit_length = 8, max = 255, type = "int"},
    {id = "max_affection",    name = "Max Affection (?)",offset = 0x13F, bit_start = 0, bit_length = 1, max = 1,   type = "bool"},
    {id = "period_unavail",   name = "Period Unavail.",  offset = 0x148, bit_start = 0, bit_length = 8, max = 255, type = "int"},
}

local DAY_TO_DAY_MAP = {
    {id = "stamina_bar",      name = "Stamina Bar",      offset = 0x146, bit_start = 0, bit_length = 7, max = 127, type = "int"},
    {id = "match_form",       name = "Match Form Arrow", offset = 0x147, bit_start = 0, bit_length = 3, max = 4,   type = "select", labels = {
        [0]="Terrible Form", [1]="Poor Form", [2]="Normal Form", [3]="Good Form", [4]="Top Form"
    }},
    {id = "blink_form",       name = "Blinking Form",    offset = 0x146, bit_start = 7, bit_length = 1, max = 1,   type = "bool"},
    {id = "unavail_repeat",   name = "Period Unavail.",  offset = 0x148, bit_start = 0, bit_length = 8, max = 255, type = "int"},
}

local FINANCIAL_MAP = {
    {id = "market_value",     name = "Market Value (€)", offset = 0x174, bit_start = 0, bit_length = 32, max = 2000000000, type = "int"},
    {id = "annual_salary",    name = "Annual Salary (€)",offset = 0x15C, bit_start = 0, bit_length = 32, max = 2000000000, type = "int"},
    {id = "contract_year",    name = "Contract Ends Yr", offset = 0x138, bit_start = 0, bit_length = 16, max = 3000, type = "int"},
    {id = "contract_month",   name = "Contract Ends Mo", offset = 0x13A, bit_start = 0, bit_length = 8, max = 12,   type = "int"},
    {id = "contract_day",     name = "Contract Ends Day",offset = 0x13B, bit_start = 0, bit_length = 8, max = 31,   type = "int"},
    {id = "transfer_listed",  name = "Transfer Listed",  offset = 0x14A, bit_start = 1, bit_length = 1, max = 1,   type = "bool"},
    {id = "loan_listed",      name = "Loan Listed",      offset = 0x14A, bit_start = 2, bit_length = 1, max = 1,   type = "bool"},
}

local CATEGORIES = {
    {name = "Player Info", map = INFO_MAP},
    {name = "Positions",   map = POSITION_MAP},
    {name = "Abilities",   map = ABILITY_MAP},
    {name = "Skills",      map = SKILL_MAP},
    {name = "COM Skills",  map = COM_SKILL_MAP},
    {name = "Team Related",map = TEAM_RELATED_MAP},
    {name = "Day to Day",  map = DAY_TO_DAY_MAP},
    {name = "Financial",   map = FINANCIAL_MAP},
}

local current_cat = 1
local current_index = 1
local press_start_time = 0

local hook_addr, cave_addr, data_addr = nil, nil, nil

local ASM_SAVE_RDX_SAFE = "\x83\xF8\x02\x75\x07\x48\x89\x15\x24\x00\x00\x00"
local ASM_JMP_ABS = "\xFF\x25\x00\x00\x00\x00"
local ASM_HOOK_JMP = "\xFF\x25\x00\x00\x00\x00"

local function extract_bits(value, start_bit, num_bits)
    return math.floor(value / (2^start_bit)) % (2^num_bits)
end

local function replace_bits(original, new_value, start_bit, num_bits)
    local current = extract_bits(original, start_bit, num_bits)
    local cleared = original - (current * (2^start_bit))
    local clamped = new_value % (2^num_bits)
    return cleared + (clamped * (2^start_bit))
end

-- NOTE: Bit manipulation and reading functions are also available in attribute-manager.lua

local function read_player_name(player_addr)
    if not player_addr or player_addr == 0 then return "Unknown" end
    local name_bytes = memory.read(player_addr + 0x38, 15)
    if not name_bytes then return "Unknown" end
    local name = string.match(name_bytes, '[^%z]*')
    return (name and name ~= "") and name or "Unknown"
end

local function read_attribute(player_addr, attr_def)
    if not player_addr or player_addr == 0 then return 0 end
    local addr = player_addr + attr_def.offset

    if attr_def.type == "string" then
        local bytes = memory.read(addr, attr_def.length or 15)
        return string.match(bytes or "", '[^%z]*') or ""
    end

    local value = 0
    local bytes_needed = math.ceil((attr_def.bit_start + attr_def.bit_length) / 8)
    local data = memory.read(addr, math.max(bytes_needed, 4)) -- Read at least 4 for u32
    if not data then return 0 end

    if bytes_needed == 1 then
        value = memory.unpack("u8", data:sub(1,1))
    elseif bytes_needed == 2 then
        value = memory.unpack("u16", data:sub(1,2))
    else
        value = memory.unpack("u32", data:sub(1,4))
    end

    local extracted = extract_bits(value, attr_def.bit_start, attr_def.bit_length)

    if attr_def.signed then
        local max_val = 2^attr_def.bit_length
        if extracted >= max_val / 2 then
            extracted = extracted - max_val
        end
    end

    return extracted
end

local function write_attribute(player_addr, attr_def, new_value)
    if not player_addr or player_addr == 0 then return end
    if attr_def.type == "string" then return end -- Strings are read-only for now

    local addr = player_addr + attr_def.offset
    local min_val = attr_def.min or 0
    local max_val = attr_def.max or (2^attr_def.bit_length - 1)
    
    if attr_def.signed then
        min_val = -(2^(attr_def.bit_length-1))
        max_val = 2^(attr_def.bit_length-1) - 1
    end
    
    local clamped_value = math.max(min_val, math.min(max_val, new_value))
    local store_value = clamped_value
    if attr_def.signed and store_value < 0 then
        store_value = store_value + 2^attr_def.bit_length
    end

    local bytes_needed = math.ceil((attr_def.bit_start + attr_def.bit_length) / 8)
    if bytes_needed == 1 then
        local byte_val = memory.unpack("u8", memory.read(addr, 1))
        byte_val = replace_bits(byte_val, store_value, attr_def.bit_start, attr_def.bit_length)
        memory.write(addr, memory.pack("u8", byte_val))
    elseif bytes_needed == 2 then
        local word_val = memory.unpack("u16", memory.read(addr, 2))
        word_val = replace_bits(word_val, store_value, attr_def.bit_start, attr_def.bit_length)
        memory.write(addr, memory.pack("u16", word_val))
    else
        local dword_val = memory.unpack("u32", memory.read(addr, 4))
        dword_val = replace_bits(dword_val, store_value, attr_def.bit_start, attr_def.bit_length)
        memory.write(addr, memory.pack("u32", dword_val))
    end
end

function m.key_down(ctx, vkey)
    if not data_addr then return end
    local r_data = memory.read(data_addr, 8)
    if not r_data or #r_data ~= 8 then return end
    local player_addr = memory.unpack("u64", r_data)
    if not player_addr or player_addr == 0 then return end

    local cat = CATEGORIES[current_cat]
    local map = cat.map

    -- Category Switching
    if vkey == KEY_PREV_CAT then
        current_cat = current_cat - 1
        if current_cat < 1 then current_cat = #CATEGORIES end
        current_index = 1
        return
    elseif vkey == KEY_NEXT_CAT then
        current_cat = current_cat + 1
        if current_cat > #CATEGORIES then current_cat = 1 end
        current_index = 1
        return
    end

    -- Navigation
    if vkey == KEY_PAGEUP then
        current_index = current_index - 1
        if current_index < 1 then current_index = #map end
        press_start_time = 0
        return
    elseif vkey == KEY_PAGEDOWN then
        current_index = current_index + 1
        if current_index > #map then current_index = 1 end
        press_start_time = 0
        return
    end

    -- Values
    if vkey == KEY_HOME or vkey == KEY_END then
        local attr_def = map[current_index]
        if attr_def.type == "bool" then
            -- Toggle boolean
            local current_val = read_attribute(player_addr, attr_def)
            write_attribute(player_addr, attr_def, (current_val == 1) and 0 or 1)
        elseif attr_def.type == "string" then
            -- Strings are read-only
            return
        else
            -- Integer / Select
            if press_start_time == 0 then press_start_time = os.clock() end
            local held_seconds = os.clock() - press_start_time
            local multiplier = 1
            if held_seconds > 5.0 then multiplier = 10
            elseif held_seconds > 3.0 then multiplier = 5
            elseif held_seconds > 1.0 then multiplier = 2 end

            local current_val = read_attribute(player_addr, attr_def)
            local new_val = current_val
            local min_val = attr_def.min or 0
            if vkey == KEY_HOME then
                new_val = math.min(attr_def.max, current_val + multiplier)
            else
                new_val = math.max(min_val, current_val - multiplier)
            end
            write_attribute(player_addr, attr_def, new_val)
        end
    end
end

function m.key_up(ctx, vkey)
    if vkey == KEY_HOME or vkey == KEY_END then
        press_start_time = 0
    end
end

local function format_value(attr_def, value)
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

local MAX_VISIBLE_ITEMS = 20

-- NOTE: UI presentation, list formatting, and viewport logic are also available in ui-presenter.lua

function m.overlay_on(ctx)
    local player_addr = 0
    if data_addr then
        local r_data = memory.read(data_addr, 8)
        if r_data and #r_data == 8 then
            player_addr = memory.unpack("u64", r_data)
        end
    end

    local cat = CATEGORIES[current_cat]
    local map = cat.map
    local total_items = #map
    
    local separator_fn = (ctx.ui_helpers and ctx.ui_helpers.separator) or function(len) return string.rep("-", len) end
    local header_sep = (ctx.ui_helpers and ctx.ui_helpers.separator) and ctx.ui_helpers.separator(70, "═") or string.rep("=", 30)

    local header_text = string.format("%s | %s v%s", CATEGORY, MODULE_NAME, m.version)
    if m.author then
        header_text = header_text .. " by " .. m.author
    end
    local header = string.format("%s\n%s", header_text, header_sep)
    
    local lines = {}
    table.insert(lines, string.format("Category: %-18s (%d/%d)", cat.name, current_cat, #CATEGORIES))
    table.insert(lines, separator_fn(70))

    if player_addr == 0 then
        table.insert(lines, "WAITING FOR PLAYER DATA...")
    else
        -- Header: #Number - Name
        local p_name = read_player_name(player_addr)
        local p_number = read_attribute(player_addr, INFO_MAP[3]) -- Shirt Number
        table.insert(lines, string.format("PLAYER: #%d - %s", p_number, p_name))
        table.insert(lines, separator_fn(70))

        -- Calculate viewport
        local start_idx = 1
        local end_idx = total_items
        
        if total_items > MAX_VISIBLE_ITEMS then
            start_idx = math.max(1, current_index - math.floor(MAX_VISIBLE_ITEMS / 2))
            end_idx = start_idx + MAX_VISIBLE_ITEMS - 1
            
            if end_idx > total_items then
                end_idx = total_items
                start_idx = end_idx - MAX_VISIBLE_ITEMS + 1
            end
        end

        if start_idx > 1 then
            table.insert(lines, "      [... more above ...]")
        end

        for i = start_idx, end_idx do
            local attr_def = map[i]
            local value = read_attribute(player_addr, attr_def)
            local marker = (i == current_index) and " <--" or ""
            local val_str = format_value(attr_def, value)
            table.insert(lines, string.format("%-25s: %s%s", attr_def.name, val_str, marker))
        end

        if end_idx < total_items then
            table.insert(lines, "      [... more below ...]")
        end
    end

    table.insert(lines, "")
    table.insert(lines, "Controls: [SPACE] Toggle overlay | [ [ / ] ] Category | [PgUp/Dn] Navigate | [Home/End] Edit")
    
    return string.format("%s\n%s", header, table.concat(lines, "\n"))
end

function m.init(ctx)
    local PLAYER_AOB_1 = '\xCB\xB8\x02\x00\x00\x00\x0F\x1F\x40\x00\x66\x0F\x1F\x84\x00\x00\x00\x00\x00\x0F\x10\x02\x0F\x11\x01'
    local INJECT_OFFSET_1 = 0x13
    local addr1 = memory.search_process(PLAYER_AOB_1)
    if not addr1 then return end
    
    hook_addr = addr1 + INJECT_OFFSET_1
    local orig_bytes_14 = "\x0F\x10\x02\x0F\x11\x01\x0F\x10\x4A\x10\x0F\x11\x49\x10"
    cave_addr = memory.allocate_codecave(128)
    data_addr = cave_addr + 0x30
    local ret_addr = hook_addr + 14
    local cave_code = ASM_SAVE_RDX_SAFE .. orig_bytes_14 .. ASM_JMP_ABS .. memory.pack("u64", ret_addr)
    memory.write(cave_addr, cave_code)
    memory.write(hook_addr, ASM_HOOK_JMP .. memory.pack("u64", cave_addr))

    ctx.register("key_down", m.key_down)
    ctx.register("key_up", m.key_up)
    ctx.register("overlay_on", m.overlay_on)
end

return m

