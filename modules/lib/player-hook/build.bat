@echo off
REM Build script for player_hook.dll
REM Requires Visual Studio 2019 or later with C++ tools installed

echo ========================================
echo Building player_hook.dll for PES 2021
echo ========================================
echo.

REM Check if CMake is available
where cmake >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: CMake not found in PATH
    echo Please install CMake from https://cmake.org/download/
    pause
    exit /b 1
)

REM Create build directory
if not exist build mkdir build
cd build

echo Configuring with CMake...
cmake .. -G "Visual Studio 16 2019" -A x64
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: CMake configuration failed
    echo Make sure Visual Studio 2019 or later is installed
    cd ..
    pause
    exit /b 1
)

echo.
echo Building Release version...
cmake --build . --config Release
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: Build failed
    cd ..
    pause
    exit /b 1
)

cd ..

echo.
echo ========================================
echo Build successful!
echo ========================================
echo.
echo DLL location: modules\lib\database\player_hook.dll
echo.
echo You can now use this DLL from master-league.lua
echo.
pause

