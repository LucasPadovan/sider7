# Adding Category Titles to Overlay

Guide for adding prominent category headers to each module's overlay display.

---

## 🎯 Goal

Add a clear, prominent category title at the top of each module's overlay display, matching the categories from `sider.ini`.

---

## 📋 Implementation Strategy

### Option 1: Add Category Header to Each Module (Recommended)

Modify each module's `overlay_on()` function to include a category banner at the top.

**Example Pattern:**
```lua
function m.overlay_on(ctx)
    local category = "🎮 GAMEPLAY MODIFICATION"
    local separator = "═══════════════════════════════════════════════════════"
    
    -- Original overlay content
    local content = string.format("Your module info here...")
    
    -- Return with category header
    return string.format("%s\n%s\n\n%s", category, separator, content)
end
```

### Option 2: Use Module Metadata

Add a category field to each module and display it automatically:

```lua
local m = {
    version = "1.0",
    category = "🎮 GAMEPLAY",
    name = "Dynamic Difficulty"
}

function m.overlay_on(ctx)
    local header = string.format("╔═══ %s: %s ═══╗", m.category, m.name)
    local content = "Your module info..."
    return string.format("%s\n%s", header, content)
end
```

---

## 📝 Category Definitions

Based on `sider.ini` organization:

```lua
-- Category constants (add to each module)
local CATEGORIES = {
    LIBRARY = "📚 LIBRARY",
    GAMEPLAY = "🎮 GAMEPLAY",
    CONTENT_COMPETITION = "🎨 CONTENT: Competition",
    CONTENT_KIT = "🎨 CONTENT: Kits & Uniforms",
    CONTENT_EQUIPMENT = "🎨 CONTENT: Match Equipment",
    CONTENT_STADIUM = "🎨 CONTENT: Stadium & Environment",
    CONTENT_AUDIO = "🎨 CONTENT: Audio & Visual",
    CONTENT_PRESENTATION = "🎨 CONTENT: Match Presentation",
    CAMERA = "📹 CAMERA",
    NETWORK = "🌐 NETWORK & SYSTEM",
    UTILITY = "🔧 UTILITY"
}
```

---

## 🔨 Implementation Examples

### Example 1: Dynamic_Difficulty.lua

**Before:**
```lua
local function overlay_on(ctx)
    return string.format("\nThe two values represent boosts...\nCurrent values set by the mod:\nValue1 = %d\nValue2 = %d...", 
        now_value1, now_value2, set_value1, set_value2)
end
```

**After:**
```lua
local CATEGORY = "🎮 GAMEPLAY MODIFICATION"
local MODULE_NAME = "Dynamic Difficulty"

local function overlay_on(ctx)
    local header = string.format("╔═══════════════════════════════════════════════════════╗\n║  %s  ║\n║  %s  ║\n╚═══════════════════════════════════════════════════════╝", 
        CATEGORY, MODULE_NAME)
    
    local content = string.format("\nThe two values represent boosts for the two teams (To Be Confirmed).\n\nCurrent values set by the mod:\nValue1 = %d\nValue2 = %d\n\n\nTo change values for the next match press '9' and '0' to decrease/increase the first value, and '-' and '+' for the second value.\n*Note that the set values will not update instantly*\nNext Value1 = %d\nNext Value2 = %d\n\nOnly values between 0 and 5 are considered 'safe' to use for now. For NO boosting, similar to Local Match, use 0 and 0", 
        now_value1, now_value2, set_value1, set_value2)
    
    return string.format("%s\n%s", header, content)
end
```

### Example 2: BallServer.lua

**Before:**
```lua
local function overlay_on(ctx)
    -- ... complex overlay logic
    return string.format("version %s\n...", version)
end
```

**After:**
```lua
local CATEGORY = "🎨 CONTENT SERVER: Match Equipment"
local MODULE_NAME = "Ball Server"

local function overlay_on(ctx)
    local header = string.format("═══ %s ═══\n%s v%s", CATEGORY, MODULE_NAME, version)
    
    -- ... rest of original overlay logic
    local content = string.format("...")
    
    return string.format("%s\n\n%s", header, content)
end
```

### Example 3: CommonCam.lua (uses nesalib helper)

For camera modules using `helper.overlay_on`, we need to modify the helper or wrap it:

**Option A: Modify nesalib.lua helper**
```lua
-- In lib/nesalib.lua
function helper.overlay_on(ctx)
    local category = helper.category or "📹 CAMERA"
    local header = string.format("═══ %s ═══\n%s", category, helper.module_name or "Camera Module")
    
    -- ... original helper overlay logic
    local content = string.format("...")
    
    return string.format("%s\n\n%s", header, content)
end
```

**Option B: Wrap helper in each module**
```lua
-- In CommonCam.lua
local CATEGORY = "📹 CAMERA MODIFICATION"
local MODULE_NAME = "Common Camera"

local function my_overlay_on(ctx)
    local header = string.format("═══ %s ═══\n%s v%s", CATEGORY, MODULE_NAME, m.version)
    local helper_content = helper.overlay_on(ctx)
    return string.format("%s\n\n%s", header, helper_content)
end

-- In init:
ctx.register("overlay_on", my_overlay_on)  -- instead of helper.overlay_on
```

---

## 🎨 Visual Styles

### Style 1: Box with Double Lines
```
╔═══════════════════════════════════════════════════════╗
║  🎮 GAMEPLAY MODIFICATION  ║
║  Dynamic Difficulty v1.0  ║
╚═══════════════════════════════════════════════════════╝
```

### Style 2: Simple Banner
```
═══════════════════════════════════════════════════════
🎮 GAMEPLAY MODIFICATION
Dynamic Difficulty v1.0
═══════════════════════════════════════════════════════
```

### Style 3: Compact Header
```
═══ 🎮 GAMEPLAY ═══
Dynamic Difficulty v1.0
```

### Style 4: Minimal (Recommended for readability)
```
🎮 GAMEPLAY | Dynamic Difficulty v1.0
───────────────────────────────────────────────────────
```

---

## 📦 Module-to-Category Mapping

### Gameplay Modifications
- Dynamic_Difficulty.lua → `🎮 GAMEPLAY`
- AI_Tweaks.lua → `🎮 GAMEPLAY`
- awaygoals.lua → `🎮 GAMEPLAY`

### Content Servers - Competition
- Custom Euro and AFC CL.lua → `🎨 CONTENT: Competition`

### Content Servers - Kits & Uniforms
- kitglobal.lua → `🎨 CONTENT: Kits`
- kserv.lua → `🎨 CONTENT: Kits`
- RefKitServer.lua → `🎨 CONTENT: Kits`
- BibServer.lua → `🎨 CONTENT: Kits`
- SleeveBadge-ArmbandServer.lua → `🎨 CONTENT: Kits`

### Content Servers - Match Equipment
- BallServer.lua → `🎨 CONTENT: Equipment`
- Nets-Server.lua → `🎨 CONTENT: Equipment`

### Content Servers - Stadium & Environment
- StadiumServer.lua → `🎨 CONTENT: Stadium`
- ScoreboardServer.lua → `🎨 CONTENT: Stadium`
- P4ScoreboardServer.lua → `🎨 CONTENT: Stadium`
- Stadium_Banner.lua → `🎨 CONTENT: Stadium`
- Stadium_Board.lua → `🎨 CONTENT: Stadium`
- Stadium_CornerFlag.lua → `🎨 CONTENT: Stadium`
- Stadiumscreen.lua → `🎨 CONTENT: Stadium`
- Stadiumscreen_italy.lua → `🎨 CONTENT: Stadium`
- FansServer.lua → `🎨 CONTENT: Stadium`
- BallBoysServer.lua → `🎨 CONTENT: Stadium`

### Content Servers - Audio & Visual
- commentary-server.lua → `🎨 CONTENT: Audio`
- MenuServer.lua → `🎨 CONTENT: Visual`
- randomMenu.lua → `🎨 CONTENT: Visual`
- GoalSongServer.lua → `🎨 CONTENT: Audio`

### Content Servers - Match Presentation
- IntroServer.lua → `🎨 CONTENT: Presentation`
- Entrance_fix.lua → `🎨 CONTENT: Presentation`
- Entrance.lua → `🎨 CONTENT: Presentation`
- tunnel.lua → `🎨 CONTENT: Presentation`
- tournament_anth_tunnel.lua → `🎨 CONTENT: Presentation`
- CutScenes.lua → `🎨 CONTENT: Presentation`
- trophy.lua → `🎨 CONTENT: Presentation`

### Camera Modifications
- CommonCam.lua → `📹 CAMERA`
- BroadCastCam.lua → `📹 CAMERA`
- DynamicWideCam.lua → `📹 CAMERA`
- FanViewCam.lua → `📹 CAMERA`
- PenaltyCam.lua → `📹 CAMERA`
- ReplayCam.lua → `📹 CAMERA`
- StadiumCam.lua → `📹 CAMERA`
- VerticalCam.lua → `📹 CAMERA`

### Utilities
- env.lua → `🔧 UTILITY: Debug`
- etrace.lua → `🔧 UTILITY: Debug`
- jittest.lua → `🔧 UTILITY: Test`
- zlibtest.lua → `🔧 UTILITY: Test`
- inputdemo.lua → `🔧 UTILITY: Demo`
- pointers.lua → `🔧 UTILITY: Debug`
- mstats.lua → `🔧 UTILITY: Stats`

