# Sider Overlay Previewer (SOP)

A web-based tool for previewing and testing Sider 7 Lua modules' overlay output without needing to run the game or have a local Lua installation.

## Components

- **[index.html](file:///Users/lucaspadovan/workspace/sider7/preview/index.html)**: The main web interface. It uses [Fengari](https://fengari.io/) (Lua VM for the web) to run the scripts.
- **[sider_mock.lua](file:///Users/lucaspadovan/workspace/sider7/preview/sider_mock.lua)**: A mockup of the Sider 7 global environment (`memory`, `_G.log`, `ctx`, etc.), allowing modules to initialize and run in a browser.

## How to Use

1. **Start a local server**:
   Navigate to the `preview/` directory and run:
   ```bash
   python3 -m http.server 8080
   ```
2. **Open in Browser**:
   Visit [http://localhost:8080](http://localhost:8080)
3. **Paste & Run**:
   - Paste the code of a Sider module (e.g., `PlayerAttributesNavigator.lua`) into the textarea.
   - Click **Initialize & Render**.
4. **Interact**:
   - Use the **PageUp/PageDown** buttons to simulate navigation between attributes.
   - Use the **Home/End** buttons to simulate value increases/decreases.

## Key Features

- **Real-time Rendering**: Re-renders the `overlay_on` string whenever a key press is simulated.
- **Mock Memory**: Simulates a basic memory space so modules can "read" and "write" values.
- **Console Logging**: Redirects Lua `log()` calls to an on-screen log area for easier debugging.

## Limitations

- Basic `memory.pack/unpack` support (u8, u16, u64).
- No actual PES memory access (uses a mock buffer starting at fake addresses).
- FFI is mocked with empty functions/tables.
