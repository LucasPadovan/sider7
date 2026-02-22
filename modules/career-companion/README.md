# Career Companion Modules

This folder contains modules that enhance the career mode experience in PES 2021.

## Modules

### 1. Master League Companion (`master-league.lua`)

**Category**: 🏆 CAREER: Master League  
**Version**: 1.0

Displays real-time information about the currently selected player in Master League mode by reading data directly from game memory.

#### Features

- **Player Name Display**: Shows the name of the currently selected player
- **Player ID**: Displays the unique player identifier
- **Memory Reading**: Uses AOB (Array of Bytes) patterns from Aranaktu's Cheat Table to locate player data in memory

#### How It Works

The module uses the same memory scanning techniques as Cheat Engine:

1. **AOB Pattern Scanning**: Searches for a unique byte pattern in PES2021.exe memory
2. **Pointer Capture**: Locates the player data structure pointer
3. **Memory Reading**: Reads player information from known offsets:
   - `+0x30`: Player ID (4 bytes, unsigned integer)
   - `+0x34`: Commentary ID (4 bytes)
   - `+0x38`: Player Name (15 bytes, null-terminated string)

#### Usage

1. Start PES 2021 with Sider7 loaded
2. Enter Master League mode
3. Select a player (in squad management, transfers, etc.)
4. Press `[SPACE]` to open the overlay
5. Navigate to "Master League Companion" using `[1]` or `[~]`
6. View the selected player's information

#### Technical Details

**Memory Pattern**: `CB B8 02 00 00 00 0F 1F 40 00 66 0F 1F 84 00 00 00 00 00 0F 10 02 0F 11 01`

This pattern is from Aranaktu's PES 2021 Cheat Table (v21.1.0) and is used to locate the player data structure.

**Limitations**:
- Currently reads player name and ID only
- Requires player to be actively selected in-game
- Memory pointer may need to be recaptured after game updates

#### Future Enhancements

Potential additions for future versions:
- Player attributes (speed, shooting, passing, etc.)
- Physical stats (height, weight, age)
- Contract information (salary, years remaining)
- Form and condition
- Team and nationality
- Position and playing style

## Future Modules

This folder is designed to contain multiple career mode companions:

- **Become a Legend Companion**: Track your player's career progression
- **Transfer Market Helper**: Enhanced transfer market information
- **Youth Academy Tracker**: Monitor youth player development
- **Season Statistics**: Detailed season and career statistics

## Credits

- **Memory patterns**: Aranaktu's PES 2021 Cheat Table (v21.1.0)
- **Sider7 Framework**: juce
- **Module Development**: Based on Sider7 module architecture

## References

- [Aranaktu's Patreon](https://www.patreon.com/xAranaktu)
- Cheat Table: `PES 2021 - v21.1.0.CT`
- Documentation: `CHEAT_TABLE_REFERENCE.md`

