# Sider7 Module Categories

Complete categorization of all modules in the `modules/` folder.

---

## 📚 **Libraries & Common Functions**

Core libraries that provide shared functionality to other modules.

| Module | Purpose | Type |
|--------|---------|------|
| `lib/CommonLib.lua` | Common utility functions for all modules | Library |
| `lib/nesalib.lua` | Nesa's library with helper functions | Library |

---

## 🎮 **Gameplay Modifications**

Modules that alter gameplay mechanics, difficulty, and match behavior.

| Module | Purpose | Enabled |
|--------|---------|---------|
| `Dynamic_Difficulty.lua` | Adjusts AI difficulty dynamically during matches | ✅ |
| `AI_Tweaks.lua` | Modifies AI behavior and tactics | ✅ |
| `AI_Tweaks.ini` | Configuration file for AI_Tweaks | Config |
| `awaygoals.lua` | Away goals rule implementation | ❌ (commented) |
| `timeaccel.lua` | Accelerates match time for non-exhibition matches | ❌ (commented) |
| `snow.lua` | Forces snow weather conditions | ❌ (commented) |

---

## 🎨 **Content Servers (Asset Replacement)**

Modules that replace game assets based on teams, competitions, or context.

### Kit & Uniform Servers
| Module | Purpose | Enabled |
|--------|---------|---------|
| `kserv.lua` | Kit server - replaces team uniforms | ✅ |
| `kitglobal.lua` | Global kit settings and configurations | ✅ |
| `kitglobal.ini` | Configuration for kitglobal | Config |
| `RefKitServer.lua` | Referee kit replacement | ✅ |
| `BibServer.lua` | Training bib assignment by tournament | ✅ |
| `SleeveBadge-ArmbandServer.lua` | Sleeve badges and armbands | ✅ |

### Match Equipment Servers
| Module | Purpose | Enabled |
|--------|---------|---------|
| `BallServer.lua` | Ball assignment by team/competition | ✅ |
| `Nets-Server.lua` | Goal net replacement | ✅ |

### Stadium & Environment Servers
| Module | Purpose | Enabled |
|--------|---------|---------|
| `StadiumServer.lua` | Stadium assignment | ✅ |
| `ScoreboardServer.lua` | Scoreboard graphics replacement | ✅ |
| `ScoreboardServer_.lua` | Alternative scoreboard server | ❌ |
| `P4ScoreboardServer.lua` | PES 4 style scoreboard | ✅ |
| `Stadium_Banner.lua` | Stadium banner replacement | ✅ |
| `Stadium_Board.lua` | Advertising boards replacement | ✅ |
| `Stadium_CornerFlag.lua` | Corner flag replacement | ✅ |
| `Stadiumscreen.lua` | Stadium screen content | ✅ |
| `Stadiumscreen_italy.lua` | Italy-specific stadium screens | ✅ |
| `FansServer.lua` | Fan/crowd asset replacement | ✅ |
| `BallBoysServer.lua` | Ball boys and bench players | ✅ |

### Audio & Visual Servers
| Module | Purpose | Enabled |
|--------|---------|---------|
| `commentary-server.lua` | Commentary pack replacement | ✅ |
| `commentary-server.lua.bak` | Backup of commentary server | Backup |
| `GoalSongServer.lua` | Goal celebration music | ❌ (commented) |
| `MenuServer.lua` | Menu background/music replacement | ✅ |
| `randomMenu.lua` | Random menu background selector | ✅ |

### Match Presentation Servers
| Module | Purpose | Enabled |
|--------|---------|---------|
| `IntroServer.lua` | Match intro video replacement | ✅ |
| `Entrance.lua` | Team entrance sequences | ✅ |
| `Entrance_fix.lua` | Fix for entrance sequences | ✅ |
| `tunnel.lua` | Tunnel walk sequences | ✅ |
| `tournament_anth_tunnel.lua` | Tournament-specific anthems and tunnels | ✅ |
| `CutScenes.lua` | Custom cutscene replacement | ❌ (commented) |
| `trophy.lua` | Trophy celebration scenes | ❌ (not loaded) |

### Competition Mods
| Module | Purpose | Enabled |
|--------|---------|---------|
| `Custom Euro and AFC CL.lua` | Custom Euro and AFC Champions League | ✅ |

---

## 📹 **Camera Modifications**

Modules that modify camera angles, zoom, and behavior during matches.

| Module | Purpose | Enabled |
|--------|---------|---------|
| `CommonCam.lua` | Common camera settings | ✅ |
| `BroadCastCam.lua` | Broadcast camera angle | ✅ |
| `DynamicWideCam.lua` | Dynamic wide camera | ✅ |
| `FanViewCam.lua` | Fan view camera angle | ✅ |
| `PenaltyCam.lua` | Penalty kick camera | ✅ |
| `ReplayCam.lua` | Replay camera settings | ✅ |
| `StadiumCam.lua` | Stadium-specific cameras | ✅ |
| `VerticalCam.lua` | Vertical camera angle | ✅ |
| `camera.lua` | Generic camera module | ❌ (commented) |

---

## 🔧 **Utilities & Tools**

Helper modules for debugging, testing, and system functions.

### Environment & Debugging
| Module | Purpose | Enabled |
|--------|---------|---------|
| `env.lua` | Prints globals and context (debugging) | ✅ |
| `etrace.lua` | Event tracer - logs all events | ✅ |
| `tracer.lua` | Alternative tracer module | ❌ (commented) |
| `pointers.lua` | Memory pointer utilities | ❌ (commented) |

### Testing & Demos
| Module | Purpose | Enabled |
|--------|---------|---------|
| `jittest.lua` | JIT compiler testing | ✅ |
| `zlibtest.lua` | Zlib compression testing | ✅ |
| `gc64test.lua` | 64-bit garbage collector test | ❌ (commented) |
| `inputdemo.lua` | Input/gamepad demonstration | ❌ (commented) |
| `overdemo.lua` | Overlay demonstration | ❌ (not loaded) |
| `audiodemo.lua` | Audio playback demo | ❌ (not loaded) |
| `audiodemo2.lua` | Audio playback demo v2 | ❌ (not loaded) |
| `cr7_audio.lua` | CR7 audio demo | ❌ (not loaded) |
| `fsdemo.lua` | File system demo | ❌ (not loaded) |

### File Operations
| Module | Purpose | Enabled |
|--------|---------|---------|
| `cpkdump.lua` | CPK file dumping utility | ❌ (not loaded) |
| `facedump.lua` | Face file dumping | ❌ (commented) |
| `filedump.lua` | Generic file dumping | ❌ (not loaded) |
| `filedump2.lua` | File dumping v2 | ❌ (commented) |
| `kitrewrite.lua` | Kit file rewriting | ❌ (commented) |

---

## 🌐 **Network & System**

Modules that interact with network or system-level functions.

| Module | Purpose | Enabled |
|--------|---------|---------|
| `netblock.lua` | Blocks game network connections | ✅ |
| `matchset.lua` | Match settings configuration | ✅ |

---

## 📊 **Statistics & Data**

Modules for tracking and displaying match/player statistics.

| Module | Purpose | Enabled |
|--------|---------|---------|
| `mstats.lua` | Match statistics display | ❌ (commented) |
| `stadswitch.lua` | Stadium switching utility | ❌ (not loaded) |

---

## 📁 **Documentation**

| File | Purpose |
|------|---------|
| `docs/COMMENTARY_SERVER_GUIDE.md` | Guide for commentary server module |

---

## Summary Statistics

| Category | Total Modules | Enabled | Disabled/Commented |
|----------|---------------|---------|-------------------|
| Libraries | 2 | 2 | 0 |
| Gameplay | 6 | 2 | 4 |
| Content Servers | 31 | 26 | 5 |
| Cameras | 9 | 8 | 1 |
| Utilities | 18 | 5 | 13 |
| Network | 2 | 2 | 0 |
| Statistics | 2 | 0 | 2 |
| **TOTAL** | **70** | **45** | **25** |

---

## Module Loading Order (from sider.ini)

The order matters for some modules (e.g., libraries must load first):

1. **Libraries** (CommonLib, nesalib)
2. **Competition Mods** (Custom Euro and AFC CL)
3. **Content Servers** (Scoreboards, Intros, Stadiums, Kits, Balls, etc.)
4. **Camera Mods** (All camera modules)
5. **Utilities** (env, etrace, jittest, zlibtest, matchset, netblock)
6. **Gameplay** (Dynamic_Difficulty, AI_Tweaks, commentary-server)

