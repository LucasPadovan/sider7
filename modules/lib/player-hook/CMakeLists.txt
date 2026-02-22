cmake_minimum_required(VERSION 3.15)
project(PlayerHook)

# Set C++ standard
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Build as 64-bit (PES 2021 is 64-bit)
if(NOT CMAKE_SIZEOF_VOID_P EQUAL 8)
    message(FATAL_ERROR "This project must be built as 64-bit (x64)")
endif()

# Create the DLL
add_library(player_hook SHARED
    player_hook.cpp
)

# Link against required Windows libraries
target_link_libraries(player_hook
    psapi  # For GetModuleInformation
)

# Set output name
set_target_properties(player_hook PROPERTIES
    OUTPUT_NAME "player_hook"
    PREFIX ""
    SUFFIX ".dll"
)

# Set output directory to modules/lib/database (next to sqlite3.dll)
set_target_properties(player_hook PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY "${CMAKE_SOURCE_DIR}/../database"
    RUNTIME_OUTPUT_DIRECTORY_DEBUG "${CMAKE_SOURCE_DIR}/../database"
    RUNTIME_OUTPUT_DIRECTORY_RELEASE "${CMAKE_SOURCE_DIR}/../database"
)

# Compiler flags
if(MSVC)
    # Optimize for size in release
    target_compile_options(player_hook PRIVATE
        $<$<CONFIG:Release>:/O1 /GL>
    )
    target_link_options(player_hook PRIVATE
        $<$<CONFIG:Release>:/LTCG>
    )
endif()

