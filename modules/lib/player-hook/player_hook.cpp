/*
 * Player Hook DLL for PES 2021
 * Captures player pointer using assembly injection (based on Aranaktu's Cheat Table)
 * 
 * This DLL replicates what Cheat Engine does:
 * 1. Finds AOB patterns in PES2021.exe
 * 2. Allocates memory for code cave
 * 3. Injects assembly to capture RDX/RAX registers
 * 4. Exposes captured pointer to Lua via exported functions
 */

#include <windows.h>
#include <psapi.h>
#include <cstdint>
#include <cstring>

// Global storage for captured player pointer
static uint64_t g_ptrPlayer = 0;

// Injection state
static void* g_codecave1 = nullptr;
static void* g_codecave2 = nullptr;
static void* g_injection_addr1 = nullptr;
static void* g_injection_addr2 = nullptr;
static uint8_t g_original_bytes1[6] = {0};
static uint8_t g_original_bytes2[7] = {0};
static bool g_injection_active = false;

// AOB patterns from Cheat Table
static const uint8_t PLAYER_AOB_1[] = {
    0xCB, 0xB8, 0x02, 0x00, 0x00, 0x00, 0x0F, 0x1F, 0x40, 0x00,
    0x66, 0x0F, 0x1F, 0x84, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x0F, 0x10, 0x02, 0x0F, 0x11, 0x01
};
static const size_t PLAYER_AOB_1_SIZE = sizeof(PLAYER_AOB_1);
static const size_t INJECT_OFFSET_1 = 0x13; // Offset to 0F 10 02 0F 11 01

static const uint8_t PLAYER_AOB_2[] = {
    0x48, 0x8B, 0x40, 0x2C, 0x48, 0x89, 0x02
};
static const size_t PLAYER_AOB_2_SIZE = sizeof(PLAYER_AOB_2);
static const size_t INJECT_OFFSET_2 = 0;

// Find pattern in memory
void* FindPattern(const uint8_t* pattern, size_t pattern_size) {
    MODULEINFO module_info;
    HMODULE hModule = GetModuleHandleA("PES2021.exe");
    
    if (!hModule) {
        return nullptr;
    }
    
    if (!GetModuleInformation(GetCurrentProcess(), hModule, &module_info, sizeof(module_info))) {
        return nullptr;
    }
    
    uint8_t* base = (uint8_t*)module_info.lpBaseOfDll;
    size_t size = module_info.SizeOfImage;
    
    for (size_t i = 0; i < size - pattern_size; i++) {
        bool found = true;
        for (size_t j = 0; j < pattern_size; j++) {
            if (base[i + j] != pattern[j]) {
                found = false;
                break;
            }
        }
        if (found) {
            return (void*)(base + i);
        }
    }
    
    return nullptr;
}

// Change memory protection
bool SetMemoryProtection(void* address, size_t size, DWORD new_protect, DWORD* old_protect) {
    return VirtualProtect(address, size, new_protect, old_protect) != 0;
}

// Inject hook at pattern 1
// Original: 0F 10 02 0F 11 01 (movups xmm0,[rdx]; movups [rcx],xmm0)
// We need to capture RDX when EAX == 2
bool InjectHook1(void* injection_point) {
    // Allocate executable memory for code cave
    g_codecave1 = VirtualAlloc(nullptr, 256, MEM_COMMIT | MEM_RESERVE, PAGE_EXECUTE_READWRITE);
    if (!g_codecave1) {
        return false;
    }
    
    uint8_t* cave = (uint8_t*)g_codecave1;
    size_t offset = 0;
    
    // Assembly code to inject:
    // cmp eax, 2
    // jne skip_capture
    // mov [g_ptrPlayer], rdx
    // skip_capture:
    // movups xmm0, [rdx]      ; Original instruction
    // movups [rcx], xmm0      ; Original instruction
    // jmp return_address
    
    // cmp eax, 2
    cave[offset++] = 0x83;  // cmp eax, imm8
    cave[offset++] = 0xF8;
    cave[offset++] = 0x02;
    
    // jne skip_capture (jump +10 bytes)
    cave[offset++] = 0x75;
    cave[offset++] = 0x0A;
    
    // mov [g_ptrPlayer], rdx (48 89 15 XX XX XX XX)
    cave[offset++] = 0x48;
    cave[offset++] = 0x89;
    cave[offset++] = 0x15;
    // Calculate relative offset to g_ptrPlayer
    int32_t rel_offset = (int32_t)((uint8_t*)&g_ptrPlayer - (cave + offset + 4));
    memcpy(cave + offset, &rel_offset, 4);
    offset += 4;
    
    // skip_capture:
    // movups xmm0, [rdx]
    cave[offset++] = 0x0F;
    cave[offset++] = 0x10;
    cave[offset++] = 0x02;
    
    // movups [rcx], xmm0
    cave[offset++] = 0x0F;
    cave[offset++] = 0x11;
    cave[offset++] = 0x01;
    
    // jmp return_address (E9 XX XX XX XX)
    cave[offset++] = 0xE9;
    void* return_addr = (uint8_t*)injection_point + 6; // After our 6-byte patch
    int32_t jmp_offset = (int32_t)((uint8_t*)return_addr - (cave + offset + 4));
    memcpy(cave + offset, &jmp_offset, 4);
    offset += 4;
    
    // Now patch the original code to jump to our cave
    DWORD old_protect;
    if (!SetMemoryProtection(injection_point, 6, PAGE_EXECUTE_READWRITE, &old_protect)) {
        VirtualFree(g_codecave1, 0, MEM_RELEASE);
        g_codecave1 = nullptr;
        return false;
    }
    
    // Save original bytes
    memcpy(g_original_bytes1, injection_point, 6);
    
    // Write JMP to codecave (E9 XX XX XX XX + NOP)
    uint8_t* patch = (uint8_t*)injection_point;
    patch[0] = 0xE9; // JMP rel32
    int32_t patch_offset = (int32_t)((uint8_t*)g_codecave1 - (patch + 5));
    memcpy(patch + 1, &patch_offset, 4);
    patch[5] = 0x90; // NOP
    
    SetMemoryProtection(injection_point, 6, old_protect, &old_protect);
    
    g_injection_addr1 = injection_point;
    return true;
}

// Inject hook at pattern 2
// Original: 48 8B 40 2C 48 89 02 (mov rax,[rax+2C]; mov [rdx],rax)
// We need to capture RAX
bool InjectHook2(void* injection_point) {
    // Similar to Hook1 but captures RAX instead of RDX
    // For brevity, implementing simplified version
    
    g_codecave2 = VirtualAlloc(nullptr, 256, MEM_COMMIT | MEM_RESERVE, PAGE_EXECUTE_READWRITE);
    if (!g_codecave2) {
        return false;
    }
    
    uint8_t* cave = (uint8_t*)g_codecave2;
    size_t offset = 0;
    
    // mov [g_ptrPlayer], rax
    cave[offset++] = 0x48;
    cave[offset++] = 0x89;
    cave[offset++] = 0x05;
    int32_t rel_offset = (int32_t)((uint8_t*)&g_ptrPlayer - (cave + offset + 4));
    memcpy(cave + offset, &rel_offset, 4);
    offset += 4;
    
    // Original instructions
    // mov rax, [rax+2C]
    cave[offset++] = 0x48;
    cave[offset++] = 0x8B;
    cave[offset++] = 0x40;
    cave[offset++] = 0x2C;
    
    // mov [rdx], rax
    cave[offset++] = 0x48;
    cave[offset++] = 0x89;
    cave[offset++] = 0x02;
    
    // jmp return
    cave[offset++] = 0xE9;
    void* return_addr = (uint8_t*)injection_point + 7;
    int32_t jmp_offset = (int32_t)((uint8_t*)return_addr - (cave + offset + 4));
    memcpy(cave + offset, &jmp_offset, 4);
    
    // Patch original code
    DWORD old_protect;
    if (!SetMemoryProtection(injection_point, 7, PAGE_EXECUTE_READWRITE, &old_protect)) {
        VirtualFree(g_codecave2, 0, MEM_RELEASE);
        g_codecave2 = nullptr;
        return false;
    }
    
    memcpy(g_original_bytes2, injection_point, 7);
    
    uint8_t* patch = (uint8_t*)injection_point;
    patch[0] = 0xE9;
    int32_t patch_offset = (int32_t)((uint8_t*)g_codecave2 - (patch + 5));
    memcpy(patch + 1, &patch_offset, 4);
    patch[5] = 0x90;
    patch[6] = 0x90;
    
    SetMemoryProtection(injection_point, 7, old_protect, &old_protect);
    
    g_injection_addr2 = injection_point;
    return true;
}

// Exported functions for Lua FFI
extern "C" {
    
    __declspec(dllexport) bool InitializeHooks() {
        if (g_injection_active) {
            return true; // Already initialized
        }
        
        // Find pattern 1
        void* pattern1 = FindPattern(PLAYER_AOB_1, PLAYER_AOB_1_SIZE);
        if (pattern1) {
            void* inject1 = (uint8_t*)pattern1 + INJECT_OFFSET_1;
            if (InjectHook1(inject1)) {
                g_injection_active = true;
            }
        }
        
        // Find pattern 2
        void* pattern2 = FindPattern(PLAYER_AOB_2, PLAYER_AOB_2_SIZE);
        if (pattern2) {
            void* inject2 = (uint8_t*)pattern2 + INJECT_OFFSET_2;
            InjectHook2(inject2);
        }
        
        return g_injection_active;
    }
    
    __declspec(dllexport) uint64_t GetPlayerPointer() {
        return g_ptrPlayer;
    }
    
    __declspec(dllexport) bool IsActive() {
        return g_injection_active;
    }
    
    __declspec(dllexport) void Cleanup() {
        // Restore original bytes
        if (g_injection_addr1) {
            DWORD old_protect;
            SetMemoryProtection(g_injection_addr1, 6, PAGE_EXECUTE_READWRITE, &old_protect);
            memcpy(g_injection_addr1, g_original_bytes1, 6);
            SetMemoryProtection(g_injection_addr1, 6, old_protect, &old_protect);
        }
        
        if (g_injection_addr2) {
            DWORD old_protect;
            SetMemoryProtection(g_injection_addr2, 7, PAGE_EXECUTE_READWRITE, &old_protect);
            memcpy(g_injection_addr2, g_original_bytes2, 7);
            SetMemoryProtection(g_injection_addr2, 7, old_protect, &old_protect);
        }
        
        if (g_codecave1) {
            VirtualFree(g_codecave1, 0, MEM_RELEASE);
            g_codecave1 = nullptr;
        }
        
        if (g_codecave2) {
            VirtualFree(g_codecave2, 0, MEM_RELEASE);
            g_codecave2 = nullptr;
        }
        
        g_injection_active = false;
        g_ptrPlayer = 0;
    }
}

// DLL entry point
BOOL APIENTRY DllMain(HMODULE hModule, DWORD ul_reason_for_call, LPVOID lpReserved) {
    switch (ul_reason_for_call) {
        case DLL_PROCESS_ATTACH:
            DisableThreadLibraryCalls(hModule);
            break;
        case DLL_PROCESS_DETACH:
            Cleanup();
            break;
    }
    return TRUE;
}

