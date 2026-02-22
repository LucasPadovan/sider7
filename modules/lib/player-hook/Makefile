# Makefile for player_hook.dll
# Supports both MinGW-w64 (cross-compile on macOS/Linux) and MSVC (Windows)

# Detect OS
ifeq ($(OS),Windows_NT)
    # Windows with MSVC
    CXX = cl
    CXXFLAGS = /std:c++17 /O2 /GL /EHsc /MD
    LDFLAGS = /DLL /LTCG psapi.lib
    OUTPUT = ../database/player_hook.dll
    RM = del /Q
    COMPILE = $(CXX) $(CXXFLAGS) player_hook.cpp /link $(LDFLAGS) /OUT:$(OUTPUT)
else
    # macOS/Linux with MinGW cross-compiler
    CXX = x86_64-w64-mingw32-g++
    CXXFLAGS = -std=c++17 -O2 -shared -static-libgcc -static-libstdc++
    LDFLAGS = -lpsapi
    OUTPUT = ../database/player_hook.dll
    RM = rm -f
    COMPILE = $(CXX) $(CXXFLAGS) player_hook.cpp -o $(OUTPUT) $(LDFLAGS)
endif

all: check-compiler $(OUTPUT)

check-compiler:
	@echo "Checking for compiler..."
ifeq ($(OS),Windows_NT)
	@where cl >nul 2>nul || (echo ERROR: MSVC compiler not found. Run from Visual Studio Developer Command Prompt && exit 1)
else
	@which $(CXX) >/dev/null 2>&1 || (echo "ERROR: MinGW cross-compiler not found. Install with: brew install mingw-w64" && exit 1)
endif

$(OUTPUT): player_hook.cpp
	@echo "Building player_hook.dll..."
	@mkdir -p ../database
	$(COMPILE)
	@echo "Build successful! DLL: $(OUTPUT)"

clean:
	$(RM) $(OUTPUT) *.obj *.o 2>/dev/null || true

install-mingw:
	@echo "Installing MinGW cross-compiler on macOS..."
	brew install mingw-w64

.PHONY: all clean check-compiler install-mingw

