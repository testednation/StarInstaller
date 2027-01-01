// =============================================================================
// StarPatcher — Native Win32 Retro Game Drop-in Patcher, 4GB LAA Tool,
// CPU ISA / Illegal-Instruction Inspector & StarInstaller Diagnostics
// =============================================================================
// Zero external dependencies, Windows XP SP3 through Windows 11 (x86 & x64).
// Compiled strictly with baseline ISA (-mno-avx -mno-sse3 on x64; -mno-sse2 on x86)
// so this tool itself NEVER triggers STATUS_ILLEGAL_INSTRUCTION (0xC000001D).
// =============================================================================

#ifndef UNICODE
#define UNICODE
#endif
#ifndef _UNICODE
#define _UNICODE
#endif
#define WIN32_LEAN_AND_MEAN

#include <windows.h>
#include <commdlg.h>
#include <shellapi.h>
#if defined(_MSC_VER)
#include <intrin.h>
#pragma comment(lib, "user32.lib")
#pragma comment(lib, "gdi32.lib")
#pragma comment(lib, "comdlg32.lib")
#pragma comment(lib, "shell32.lib")
#endif
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <cstdint>
#include <string>
#include <vector>
#include <algorithm>
#include <fstream>
#include <sstream>

static const wchar_t* kVersion = L"2026.4";

// -----------------------------------------------------------------------------
// Host CPU Feature Detection (via raw CPUID, works on XP..11, x86 & x64)
// -----------------------------------------------------------------------------
struct CpuFeatures {
    char vendor[13] = {0};
    bool sse = false, sse2 = false, sse3 = false, ssse3 = false;
    bool sse41 = false, sse42 = false, popcnt = false;
    bool avx = false, avx2 = false, fma = false, f16c = false;
    bool bmi1 = false, bmi2 = false, avx512f = false;
};

static void do_cpuid(uint32_t leaf, uint32_t subleaf, uint32_t out[4]) {
#if defined(_MSC_VER)
    __cpuidex(reinterpret_cast<int*>(out), static_cast<int>(leaf), static_cast<int>(subleaf));
#elif defined(__GNUC__) || defined(__clang__)
    uint32_t a = 0, b = 0, c = 0, d = 0;
#if defined(__i386__)
    __asm__ __volatile__(
        "xchgl %%ebx, %1\n\t"
        "cpuid\n\t"
        "xchgl %%ebx, %1\n\t"
        : "=a"(a), "=r"(b), "=c"(c), "=d"(d)
        : "a"(leaf), "c"(subleaf)
    );
#else
    __asm__ __volatile__(
        "cpuid"
        : "=a"(a), "=b"(b), "=c"(c), "=d"(d)
        : "a"(leaf), "c"(subleaf)
    );
#endif
    out[0] = a; out[1] = b; out[2] = c; out[3] = d;
#endif
}

static CpuFeatures detect_cpu() {
    CpuFeatures f;
    uint32_t r[4] = {0};
    do_cpuid(0, 0, r);
    uint32_t max_leaf = r[0];
    memcpy(f.vendor + 0, &r[1], 4);
    memcpy(f.vendor + 4, &r[3], 4);
    memcpy(f.vendor + 8, &r[2], 4);
    f.vendor[12] = '\0';

    if (max_leaf >= 1) {
        do_cpuid(1, 0, r);
        f.sse    = (r[3] & (1u << 25)) != 0;
        f.sse2   = (r[3] & (1u << 26)) != 0;
        f.sse3   = (r[2] & (1u << 0))  != 0;
        f.ssse3  = (r[2] & (1u << 9))  != 0;
        f.fma    = (r[2] & (1u << 12)) != 0;
        f.sse41  = (r[2] & (1u << 19)) != 0;
        f.sse42  = (r[2] & (1u << 20)) != 0;
        f.popcnt = (r[2] & (1u << 23)) != 0;
        bool osxsave = (r[2] & (1u << 27)) != 0;
        bool avx_bit = (r[2] & (1u << 28)) != 0;
        f.f16c   = (r[2] & (1u << 29)) != 0;
        f.avx    = osxsave && avx_bit;
    }
    if (max_leaf >= 7) {
        do_cpuid(7, 0, r);
        f.bmi1    = (r[1] & (1u << 3))  != 0;
        f.avx2    = f.avx && ((r[1] & (1u << 5)) != 0);
        f.bmi2    = (r[1] & (1u << 8))  != 0;
        f.avx512f = f.avx && ((r[1] & (1u << 16)) != 0);
    }
    return f;
}

static std::wstring to_lower_w(std::wstring s) {
    for (auto& ch : s) {
        if (ch >= L'A' && ch <= L'Z') ch = static_cast<wchar_t>(ch - L'A' + L'a');
    }
    return s;
}

static std::string to_lower_a(std::string s) {
    for (auto& ch : s) {
        if (ch >= 'A' && ch <= 'Z') ch = static_cast<char>(ch - 'A' + 'a');
    }
    return s;
}

static std::wstring utf8_to_wide(const std::string& s) {
    if (s.empty()) return L"";
    int n = MultiByteToWideChar(CP_UTF8, 0, s.c_str(), static_cast<int>(s.size()), nullptr, 0);
    std::wstring w(n, L'\0');
    MultiByteToWideChar(CP_UTF8, 0, s.c_str(), static_cast<int>(s.size()), &w[0], n);
    return w;
}

static bool file_exists_w(const std::wstring& path) {
    DWORD a = GetFileAttributesW(path.c_str());
    return (a != INVALID_FILE_ATTRIBUTES) && !(a & FILE_ATTRIBUTE_DIRECTORY);
}

static bool dir_exists_w(const std::wstring& path) {
    DWORD a = GetFileAttributesW(path.c_str());
    return (a != INVALID_FILE_ATTRIBUTES) && (a & FILE_ATTRIBUTE_DIRECTORY);
}

static std::wstring get_exe_dir() {
    wchar_t buf[MAX_PATH] = {0};
    GetModuleFileNameW(nullptr, buf, MAX_PATH);
    std::wstring p(buf);
    size_t pos = p.find_last_of(L"\\/");
    return (pos == std::wstring::npos) ? L"." : p.substr(0, pos);
}

static std::wstring get_starinstaller_root() {
    std::wstring dir = get_exe_dir();
    if (dir_exists_w(dir + L"\\XPGameFixes")) return dir;
    size_t pos = dir.find_last_of(L"\\/");
    if (pos != std::wstring::npos) {
        std::wstring parent = dir.substr(0, pos);
        if (dir_exists_w(parent + L"\\XPGameFixes")) return parent;
    }
    if (dir_exists_w(L"C:\\Program Files\\StarInstaller\\XPGameFixes"))
        return L"C:\\Program Files\\StarInstaller";
    if (dir_exists_w(L"C:\\Program Files (x86)\\StarInstaller\\XPGameFixes"))
        return L"C:\\Program Files (x86)\\StarInstaller";
    return dir;
}

// -----------------------------------------------------------------------------
// PE Inspection + Lightweight Static CPU ISA Heuristic Scanner
// -----------------------------------------------------------------------------
struct PeReport {
    bool valid = false;
    bool is_16bit = false;
    bool is_pe64 = false;
    bool is_dll = false;
    bool is_laa = false;
    uint16_t machine = 0;
    uint16_t sub_major = 0;
    uint16_t sub_minor = 0;
    std::vector<std::string> imports;
    uint32_t vex_count = 0;     // AVX / AVX2 / FMA / BMI (0xC4 / 0xC5 VEX prefix patterns)
    uint32_t evex_count = 0;    // AVX-512 (0x62 EVEX prefix)
    uint32_t sse4_count = 0;    // 66 0F 38 / 66 0F 3A
    uint32_t popcnt_count = 0;  // F3 0F B8
    bool has_cpuid = false;     // 0F A2
    bool has_safedisc = false;  // .stxt / secdrv strings
};

static uint32_t rva_to_off(const uint8_t* data, size_t len, uint32_t rva,
                           uint32_t sec_off, uint16_t num_sec) {
    for (uint16_t i = 0; i < num_sec; ++i) {
        uint32_t o = sec_off + i * 40u;
        if (o + 40u > len) break;
        uint32_t vsize = *reinterpret_cast<const uint32_t*>(data + o + 8);
        uint32_t vaddr = *reinterpret_cast<const uint32_t*>(data + o + 12);
        uint32_t rsize = *reinterpret_cast<const uint32_t*>(data + o + 16);
        uint32_t rptr  = *reinterpret_cast<const uint32_t*>(data + o + 20);
        uint32_t span = (vsize > rsize) ? vsize : rsize;
        if (rva >= vaddr && rva < vaddr + span) {
            return rptr + (rva - vaddr);
        }
    }
    return 0;
}

static PeReport inspect_pe_file(const std::wstring& path) {
    PeReport rep;
    HANDLE h = CreateFileW(path.c_str(), GENERIC_READ, FILE_SHARE_READ, nullptr,
                           OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
    if (h == INVALID_HANDLE_VALUE) return rep;
    LARGE_INTEGER li;
    if (!GetFileSizeEx(h, &li) || li.QuadPart < 64 || li.QuadPart > (256LL << 20)) {
        CloseHandle(h);
        return rep;
    }
    std::vector<uint8_t> buf(static_cast<size_t>(li.QuadPart));
    DWORD rd = 0;
    BOOL ok = ReadFile(h, buf.data(), static_cast<DWORD>(buf.size()), &rd, nullptr);
    CloseHandle(h);
    if (!ok || rd < 64 || buf[0] != 'M' || buf[1] != 'Z') return rep;

    uint32_t pe_off = *reinterpret_cast<const uint32_t*>(buf.data() + 0x3C);
    if (pe_off + 24 > buf.size()) {
        rep.valid = true;
        rep.is_16bit = true;
        return rep;
    }
    if (buf[pe_off] == 'N' && buf[pe_off + 1] == 'E') {
        rep.valid = true;
        rep.is_16bit = true;
        return rep;
    }
    if (memcmp(buf.data() + pe_off, "PE\0\0", 4) != 0) {
        rep.valid = true;
        rep.is_16bit = true;
        return rep;
    }

    rep.valid = true;
    rep.machine = *reinterpret_cast<const uint16_t*>(buf.data() + pe_off + 4);
    uint16_t num_sec = *reinterpret_cast<const uint16_t*>(buf.data() + pe_off + 6);
    uint16_t opt_sz  = *reinterpret_cast<const uint16_t*>(buf.data() + pe_off + 20);
    uint16_t chars   = *reinterpret_cast<const uint16_t*>(buf.data() + pe_off + 22);
    rep.is_dll = (chars & 0x2000) != 0;
    rep.is_laa = (chars & 0x0020) != 0;

    uint32_t opt_off = pe_off + 24;
    if (opt_off + 64 > buf.size()) return rep;
    uint16_t magic = *reinterpret_cast<const uint16_t*>(buf.data() + opt_off);
    rep.is_pe64 = (magic == 0x20B);
    rep.sub_major = *reinterpret_cast<const uint16_t*>(buf.data() + opt_off + 48);
    rep.sub_minor = *reinterpret_cast<const uint16_t*>(buf.data() + opt_off + 50);

    uint32_t sec_off = opt_off + opt_sz;

    // Parse import directory
    uint32_t dd_off = opt_off + (rep.is_pe64 ? 112u : 96u);
    if (dd_off + 16 <= buf.size()) {
        uint32_t imp_rva = *reinterpret_cast<const uint32_t*>(buf.data() + dd_off + 8);
        if (imp_rva) {
            uint32_t imp_off = rva_to_off(buf.data(), buf.size(), imp_rva, sec_off, num_sec);
            while (imp_off && imp_off + 20 <= buf.size()) {
                uint32_t name_rva = *reinterpret_cast<const uint32_t*>(buf.data() + imp_off + 12);
                if (!name_rva) break;
                uint32_t name_off = rva_to_off(buf.data(), buf.size(), name_rva, sec_off, num_sec);
                if (name_off && name_off < buf.size()) {
                    std::string dll;
                    for (uint32_t k = name_off; k < buf.size() && buf[k] && dll.size() < 128; ++k)
                        dll.push_back(static_cast<char>(buf[k]));
                    if (!dll.empty()) rep.imports.push_back(to_lower_a(dll));
                }
                imp_off += 20;
            }
        }
    }

    // Scan executable sections for SafeDisc signatures & CPU ISA indicators
    for (uint16_t i = 0; i < num_sec; ++i) {
        uint32_t o = sec_off + i * 40u;
        if (o + 40u > buf.size()) break;
        char sname[9] = {0};
        memcpy(sname, buf.data() + o, 8);
        if (strcmp(sname, ".stxt") == 0 || strcmp(sname, "stxt371") == 0 || strcmp(sname, "stxt774") == 0) {
            rep.has_safedisc = true;
        }
        uint32_t rsize = *reinterpret_cast<const uint32_t*>(buf.data() + o + 16);
        uint32_t rptr  = *reinterpret_cast<const uint32_t*>(buf.data() + o + 20);
        uint32_t sflags = *reinterpret_cast<const uint32_t*>(buf.data() + o + 36);
        if (!(sflags & 0x20000000u)) continue; // IMAGE_SCN_MEM_EXECUTE
        if (rptr >= buf.size()) continue;
        uint32_t end = (rptr + rsize <= buf.size()) ? (rptr + rsize) : static_cast<uint32_t>(buf.size());
        // Cap scan per section at 4 MB for snappy UI
        if (end - rptr > (4u << 20)) end = rptr + (4u << 20);

        for (uint32_t p = rptr; p + 4 < end; ++p) {
            uint8_t b0 = buf[p], b1 = buf[p + 1], b2 = buf[p + 2];
            if (b0 == 0x0F && b1 == 0xA2) {
                rep.has_cpuid = true;
            } else if (b0 == 0xF3 && b1 == 0x0F && b2 == 0xB8) {
                rep.popcnt_count++;
            } else if (b0 == 0x66 && b1 == 0x0F && (b2 == 0x38 || b2 == 0x3A)) {
                rep.sse4_count++;
            } else if (b0 == 0xC5 && (b1 == 0xF8 || b1 == 0xF9 || b1 == 0xFC || b1 == 0xFD || b1 == 0xFE || b1 == 0xFA)) {
                // Common 2-byte VEX (vzeroupper = C5 F8 77, vmov*, vpxor, etc.)
                if (b1 == 0xF8 && b2 == 0x77) rep.vex_count += 5; // unmistakable vzeroupper
                else if (b2 == 0x10 || b2 == 0x11 || b2 == 0x28 || b2 == 0x29 || b2 == 0x6F || b2 == 0x7F || b2 == 0xEF)
                    rep.vex_count++;
            } else if (b0 == 0xC4 && (b1 & 0x1F) >= 1 && (b1 & 0x1F) <= 3 && (b1 & 0xE0) != 0) {
                if (rep.is_pe64 || (b1 & 0xC0) == 0xC0) {
                    if (b2 == 0x7D || b2 == 0x79 || b2 == 0x7E || b2 == 0xFD || b2 == 0xF9)
                        rep.vex_count++;
                }
            } else if (rep.is_pe64 && b0 == 0x62 && (b1 & 0x0C) == 0 && (b2 & 0x04) == 0x04) {
                uint8_t b3 = buf[p + 3];
                if (b3 == 0x6F || b3 == 0x7F || b3 == 0x10 || b3 == 0x11)
                    rep.evex_count++;
            }
        }
    }
    return rep;
}

static bool has_import(const PeReport& r, const char* needle) {
    for (const auto& imp : r.imports) {
        if (imp.find(needle) != std::string::npos) return true;
    }
    return false;
}

static std::wstring format_inspection(const std::wstring& path, const PeReport& r, const CpuFeatures& cpu) {
    std::wstringstream ss;
    ss << L"File: " << path << L"\r\n";
    if (!r.valid) {
        ss << L"Status: Not a valid DOS/PE executable.\r\n";
        return ss.str();
    }
    if (r.is_16bit) {
        ss << L"Type: 16-bit DOS / Win16 Executable\r\n";
        ss << L"Recommended Fixes:\r\n";
        ss << L"  - 16-bit Windows app on x64 -> WineVDM (otvdmw.exe)\r\n";
        ss << L"  - 16-bit MS-DOS CLI app     -> MS-DOS Player (msdos.exe)\r\n";
        return ss.str();
    }

    ss << L"Architecture: " << (r.is_pe64 ? L"64-bit (x64)" : L"32-bit (x86)")
       << (r.is_dll ? L" DLL" : L" EXE")
       << L" | Subsystem: " << r.sub_major << L"." << r.sub_minor
       << L" | 4GB LAA: " << (r.is_laa ? L"Enabled" : L"Disabled") << L"\r\n";

    ss << L"CPU ISA Signals: "
       << L"VEX/AVX=" << r.vex_count
       << L", EVEX/AVX512=" << r.evex_count
       << L", SSE4=" << r.sse4_count
       << L", POPCNT=" << r.popcnt_count
       << L", CPUID=" << (r.has_cpuid ? L"Yes" : L"No") << L"\r\n";

    if ((r.vex_count > 0 && !cpu.avx) || (r.evex_count > 0 && !cpu.avx512f) || (r.popcnt_count > 0 && !cpu.popcnt)) {
        ss << L"[!] ILLEGAL INSTRUCTION RISK: Binary uses instructions absent on this CPU!\r\n";
        ss << L"    Fix: Launch or wrap via FastRedirect (`fastredirect launch --avx-redirect=spoof \"<exe>\"`)\r\n";
    }

    ss << L"Imports (" << r.imports.size() << L"): ";
    for (size_t i = 0; i < r.imports.size() && i < 16; ++i) {
        if (i) ss << L", ";
        ss << utf8_to_wide(r.imports[i]);
    }
    if (r.imports.size() > 16) ss << L", ...";
    ss << L"\r\n\r\nRecommended StarInstaller Fixes:\r\n";

    bool any = false;
    if (!r.is_pe64 && !r.is_dll && !r.is_laa) {
        ss << L"  * 4GB Large Address Aware Patch (--laa) to prevent 2 GB OOM crashes\r\n";
        any = true;
    }
    if (has_import(r, "ddraw")) {
        ss << L"  * DirectDraw detected -> cnc-ddraw, DDrawCompat, or dgVoodoo2\r\n";
        any = true;
    }
    if (has_import(r, "d3d8")) {
        ss << L"  * Direct3D 8 detected -> d3d8to9, DXVK, or dgVoodoo2\r\n";
        any = true;
    }
    if (has_import(r, "d3d9")) {
        ss << L"  * Direct3D 9 detected -> DXVK (Vulkan) or dgVoodoo2\r\n";
        any = true;
    }
    if (has_import(r, "d3drm")) {
        ss << L"  * Direct3D Retained Mode detected -> D3DRM drop-in\r\n";
        any = true;
    }
    if (has_import(r, "glide")) {
        ss << L"  * 3dfx Glide detected -> dgVoodoo2\r\n";
        any = true;
    }
    if (has_import(r, "dsound")) {
        ss << L"  * DirectSound detected -> DSOAL (3D Audio & EAX HRTF)\r\n";
        any = true;
    }
    if (has_import(r, "xlive")) {
        ss << L"  * Games for Windows - LIVE detected -> GFWL bypass (XDead xlive.dll)\r\n";
        any = true;
    }
    if (has_import(r, "dinput")) {
        ss << L"  * DirectInput detected -> Xidi (modern XInput controller bridge)\r\n";
        any = true;
    }
    if (r.has_safedisc) {
        ss << L"  * SafeDisc section detected -> Run via SafeDiscRun.cmd\r\n";
        any = true;
    }
    if (r.vex_count > 0 || r.sse4_count > 20) {
        ss << L"  * Modern SIMD detected -> FastRedirect (--avx-redirect) if running on older CPU\r\n";
        any = true;
    }
    if (!any) {
        ss << L"  * No special retro drop-in wrappers required.\r\n";
    }
    return ss.str();
}

// -----------------------------------------------------------------------------
// 4GB Large Address Aware (LAA) Patcher with PE Checksum Recalculation
// -----------------------------------------------------------------------------
typedef DWORD(WINAPI* PFN_CheckSumMappedFile)(PVOID, DWORD, PDWORD, PDWORD);

static bool patch_laa(const std::wstring& exe_path, bool enable, std::wstring& out_msg) {
    std::wstring bak_path = exe_path + L".laa.bak";
    if (!enable && file_exists_w(bak_path)) {
        if (CopyFileW(bak_path.c_str(), exe_path.c_str(), FALSE)) {
            DeleteFileW(bak_path.c_str());
            out_msg = L"Restored original executable from " + bak_path;
            return true;
        }
    }

    HANDLE h = CreateFileW(exe_path.c_str(), GENERIC_READ | GENERIC_WRITE, 0, nullptr,
                           OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
    if (h == INVALID_HANDLE_VALUE) {
        out_msg = L"Failed to open executable for writing (is it running or protected?).";
        return false;
    }
    LARGE_INTEGER li;
    if (!GetFileSizeEx(h, &li) || li.QuadPart < 0x100 || li.QuadPart > (256LL << 20)) {
        CloseHandle(h);
        out_msg = L"Invalid executable size.";
        return false;
    }
    std::vector<uint8_t> buf(static_cast<size_t>(li.QuadPart));
    DWORD rd = 0;
    if (!ReadFile(h, buf.data(), static_cast<DWORD>(buf.size()), &rd, nullptr) || rd != buf.size()) {
        CloseHandle(h);
        out_msg = L"Failed to read executable.";
        return false;
    }
    if (buf[0] != 'M' || buf[1] != 'Z') {
        CloseHandle(h);
        out_msg = L"Not a valid PE file.";
        return false;
    }
    uint32_t pe_off = *reinterpret_cast<uint32_t*>(buf.data() + 0x3C);
    if (pe_off + 24 > buf.size() || memcmp(buf.data() + pe_off, "PE\0\0", 4) != 0) {
        CloseHandle(h);
        out_msg = L"Missing PE signature.";
        return false;
    }
    uint16_t magic = *reinterpret_cast<uint16_t*>(buf.data() + pe_off + 24);
    if (magic == 0x20B) {
        CloseHandle(h);
        out_msg = L"Executable is already 64-bit (LAA patch is only needed for 32-bit x86 binaries).";
        return false;
    }

    uint16_t* chars = reinterpret_cast<uint16_t*>(buf.data() + pe_off + 22);
    bool already = (*chars & 0x0020) != 0;
    if (enable == already) {
        CloseHandle(h);
        out_msg = enable ? L"4GB Large Address Aware flag is already enabled."
                         : L"4GB Large Address Aware flag is already disabled.";
        return true;
    }

    if (enable && !file_exists_w(bak_path)) {
        CopyFileW(exe_path.c_str(), bak_path.c_str(), TRUE);
    }

    if (enable) *chars |= 0x0020;
    else        *chars &= static_cast<uint16_t>(~0x0020);

    // Recalculate PE optional header checksum if imagehlp.dll is available
    HMODULE himg = LoadLibraryW(L"imagehlp.dll");
    if (himg) {
        auto pCheck = reinterpret_cast<PFN_CheckSumMappedFile>(GetProcAddress(himg, "CheckSumMappedFile"));
        if (pCheck && pe_off + 24 + 68 <= buf.size()) {
            DWORD hdrSum = 0, newSum = 0;
            if (pCheck(buf.data(), static_cast<DWORD>(buf.size()), &hdrSum, &newSum)) {
                *reinterpret_cast<uint32_t*>(buf.data() + pe_off + 24 + 64) = newSum;
            }
        }
        FreeLibrary(himg);
    }

    SetFilePointer(h, 0, nullptr, FILE_BEGIN);
    DWORD wr = 0;
    BOOL ok = WriteFile(h, buf.data(), static_cast<DWORD>(buf.size()), &wr, nullptr);
    CloseHandle(h);
    if (!ok || wr != buf.size()) {
        out_msg = L"Failed to write patched executable.";
        return false;
    }
    out_msg = enable ? (L"Enabled 4GB Large Address Aware flag (backup saved to " + bak_path + L").")
                     : L"Disabled 4GB Large Address Aware flag.";
    return true;
}

// -----------------------------------------------------------------------------
// Drop-in Wrapper Deployer & Rollback
// -----------------------------------------------------------------------------
static bool copy_with_backup(const std::wstring& src, const std::wstring& dst,
                             std::vector<std::wstring>& deployed) {
    if (!file_exists_w(src)) return false;
    if (file_exists_w(dst) && !file_exists_w(dst + L".starbak")) {
        CopyFileW(dst.c_str(), (dst + L".starbak").c_str(), TRUE);
    }
    if (!CopyFileW(src.c_str(), dst.c_str(), FALSE)) return false;
    deployed.push_back(dst);
    return true;
}

static bool apply_fix(const std::wstring& fix_raw, const std::wstring& target_exe, std::wstring& out_msg) {
    std::wstring fix = to_lower_w(fix_raw);
    PeReport r = inspect_pe_file(target_exe);
    if (!r.valid) {
        out_msg = L"Target executable not found or invalid.";
        return false;
    }
    size_t slash = target_exe.find_last_of(L"\\/");
    std::wstring game_dir = (slash == std::wstring::npos) ? L"." : target_exe.substr(0, slash);
    std::wstring root = get_starinstaller_root();
    std::wstring kit = root + L"\\XPGameFixes";
    std::vector<std::wstring> deployed;

    if (fix == L"laa") return patch_laa(target_exe, true, out_msg);
    if (fix == L"d3d8to9") {
        copy_with_backup(kit + L"\\D3D8to9_DirectX8\\d3d8.dll", game_dir + L"\\d3d8.dll", deployed);
    } else if (fix == L"ddrawcompat") {
        copy_with_backup(kit + L"\\DDrawCompat\\ddraw.dll", game_dir + L"\\ddraw.dll", deployed);
    } else if (fix == L"cnc-ddraw") {
        copy_with_backup(kit + L"\\cnc-ddraw_DirectDraw\\ddraw.dll", game_dir + L"\\ddraw.dll", deployed);
        copy_with_backup(kit + L"\\cnc-ddraw_DirectDraw\\ddraw.ini", game_dir + L"\\ddraw.ini", deployed);
    } else if (fix == L"dgvoodoo2") {
        if (r.is_pe64) {
            copy_with_backup(kit + L"\\dgVoodoo2\\MS\\x64\\D3D9.dll", game_dir + L"\\D3D9.dll", deployed);
        } else {
            copy_with_backup(kit + L"\\dgVoodoo2\\MS\\x86\\DDraw.dll", game_dir + L"\\DDraw.dll", deployed);
            copy_with_backup(kit + L"\\dgVoodoo2\\MS\\x86\\D3DImm.dll", game_dir + L"\\D3DImm.dll", deployed);
            copy_with_backup(kit + L"\\dgVoodoo2\\MS\\x86\\D3D8.dll", game_dir + L"\\D3D8.dll", deployed);
            copy_with_backup(kit + L"\\dgVoodoo2\\MS\\x86\\D3D9.dll", game_dir + L"\\D3D9.dll", deployed);
        }
        copy_with_backup(kit + L"\\dgVoodoo2\\dgVoodoo.conf", game_dir + L"\\dgVoodoo.conf", deployed);
    } else if (fix == L"dxvk") {
        std::wstring arch = r.is_pe64 ? L"x64" : L"x32";
        copy_with_backup(kit + L"\\DXVK\\" + arch + L"\\d3d8.dll", game_dir + L"\\d3d8.dll", deployed);
        copy_with_backup(kit + L"\\DXVK\\" + arch + L"\\d3d9.dll", game_dir + L"\\d3d9.dll", deployed);
        copy_with_backup(kit + L"\\DXVK\\" + arch + L"\\d3d10core.dll", game_dir + L"\\d3d10core.dll", deployed);
        copy_with_backup(kit + L"\\DXVK\\" + arch + L"\\d3d11.dll", game_dir + L"\\d3d11.dll", deployed);
        copy_with_backup(kit + L"\\DXVK\\" + arch + L"\\dxgi.dll", game_dir + L"\\dxgi.dll", deployed);
    } else if (fix == L"dsoal") {
        std::wstring sub = r.is_pe64 ? L"DSOAL_DirectSound3D_x64" : L"DSOAL_DirectSound3D_x86";
        copy_with_backup(kit + L"\\" + sub + L"\\dsound.dll", game_dir + L"\\dsound.dll", deployed);
        copy_with_backup(kit + L"\\" + sub + L"\\dsoal-aldrv.dll", game_dir + L"\\dsoal-aldrv.dll", deployed);
        copy_with_backup(kit + L"\\" + sub + L"\\alsoft.ini", game_dir + L"\\alsoft.ini", deployed);
    } else if (fix == L"xidi") {
        std::wstring sub = r.is_pe64 ? L"x64" : L"Win32";
        std::wstring bits = r.is_pe64 ? L"64" : L"32";
        copy_with_backup(kit + L"\\DirectInput_to_XInput\\" + sub + L"\\dinput8.dll", game_dir + L"\\dinput8.dll", deployed);
        copy_with_backup(kit + L"\\DirectInput_to_XInput\\" + sub + L"\\dinput.dll", game_dir + L"\\dinput.dll", deployed);
        copy_with_backup(kit + L"\\DirectInput_to_XInput\\" + sub + L"\\Xidi." + bits + L".dll", game_dir + L"\\Xidi." + bits + L".dll", deployed);
        copy_with_backup(kit + L"\\DirectInput_to_XInput\\" + sub + L"\\Xidi.HookModule." + bits + L".dll", game_dir + L"\\Xidi.HookModule." + bits + L".dll", deployed);
    } else if (fix == L"gfwl") {
        copy_with_backup(kit + L"\\GFWL_xliveless\\xlive.dll", game_dir + L"\\xlive.dll", deployed);
    } else if (fix == L"d3drm") {
        copy_with_backup(kit + L"\\D3DRM\\d3drm.dll", game_dir + L"\\d3drm.dll", deployed);
        copy_with_backup(kit + L"\\D3DRM\\d3dxof.dll", game_dir + L"\\d3dxof.dll", deployed);
    } else if (fix == L"cdda") {
        copy_with_backup(kit + L"\\CDDA_Audio_winmm\\winmm.dll", game_dir + L"\\winmm.dll", deployed);
        copy_with_backup(kit + L"\\CDDA_Audio_winmm\\winmm.ini", game_dir + L"\\winmm.ini", deployed);
    } else if (fix == L"asiloader") {
        std::wstring sub = r.is_pe64 ? L"x64" : L"x86";
        copy_with_backup(kit + L"\\ASI_Loader\\" + sub + L"\\dinput8.dll", game_dir + L"\\dinput8.dll", deployed);
    } else if (fix == L"fastredirect") {
        std::wstring fr = root + L"\\FastRedirect";
        std::wstring sub = r.is_pe64 ? L"x64" : L"x86";
        std::wstring rt = r.is_pe64 ? L"fr_runtime64.dll" : L"fr_runtime32.dll";
        copy_with_backup(fr + L"\\proxy\\" + sub + L"\\version.dll", game_dir + L"\\version.dll", deployed);
        copy_with_backup(fr + L"\\" + rt, game_dir + L"\\" + rt, deployed);
    } else {
        out_msg = L"Unknown fix name: " + fix_raw +
                  L" (supported: dgvoodoo2, cnc-ddraw, ddrawcompat, d3d8to9, dxvk, dsoal, xidi, gfwl, d3drm, cdda, asiloader, fastredirect, laa)";
        return false;
    }

    if (deployed.empty()) {
        out_msg = L"No files copied (check that StarInstaller component '" + fix + L"' is installed under " + root + L").";
        return false;
    }

    // Record deployed files in manifest for clean rollback
    std::wstring man_path = game_dir + L"\\.starpatcher_deployed.txt";
    HANDLE mh = CreateFileW(man_path.c_str(), FILE_APPEND_DATA, FILE_SHARE_READ, nullptr,
                            OPEN_ALWAYS, FILE_ATTRIBUTE_NORMAL, nullptr);
    if (mh != INVALID_HANDLE_VALUE) {
        for (const auto& d : deployed) {
            int n = WideCharToMultiByte(CP_UTF8, 0, d.c_str(), -1, nullptr, 0, nullptr, nullptr);
            if (n > 1) {
                std::string u8(n - 1, '\0');
                WideCharToMultiByte(CP_UTF8, 0, d.c_str(), -1, &u8[0], n - 1, nullptr, nullptr);
                u8 += "\n";
                DWORD wr = 0;
                WriteFile(mh, u8.data(), static_cast<DWORD>(u8.size()), &wr, nullptr);
            }
        }
        CloseHandle(mh);
    }

    out_msg = L"Applied '" + fix + L"' (" + std::to_wstring(deployed.size()) + L" file(s)) to " + game_dir;
    return true;
}

static bool rollback_fixes(const std::wstring& target_exe, std::wstring& out_msg) {
    size_t slash = target_exe.find_last_of(L"\\/");
    std::wstring game_dir = (slash == std::wstring::npos) ? L"." : target_exe.substr(0, slash);
    std::wstring man_path = game_dir + L"\\.starpatcher_deployed.txt";
    int removed = 0, restored = 0;

    HANDLE mh = CreateFileW(man_path.c_str(), GENERIC_READ, FILE_SHARE_READ, nullptr,
                            OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
    if (mh != INVALID_HANDLE_VALUE) {
        LARGE_INTEGER li;
        if (GetFileSizeEx(mh, &li) && li.QuadPart > 0 && li.QuadPart < (1 << 20)) {
            std::string raw(static_cast<size_t>(li.QuadPart), '\0');
            DWORD rd = 0;
            ReadFile(mh, &raw[0], static_cast<DWORD>(raw.size()), &rd, nullptr);
            std::istringstream iss(raw);
            std::string line;
            while (std::getline(iss, line)) {
                while (!line.empty() && (line.back() == '\r' || line.back() == '\n')) line.pop_back();
                if (line.empty()) continue;
                std::wstring p = utf8_to_wide(line);
                std::wstring bak = p + L".starbak";
                if (file_exists_w(bak)) {
                    if (CopyFileW(bak.c_str(), p.c_str(), FALSE)) {
                        DeleteFileW(bak.c_str());
                        restored++;
                    }
                } else if (file_exists_w(p)) {
                    if (DeleteFileW(p.c_str())) removed++;
                }
            }
        }
        CloseHandle(mh);
        DeleteFileW(man_path.c_str());
    }

    if (file_exists_w(target_exe + L".laa.bak")) {
        if (CopyFileW((target_exe + L".laa.bak").c_str(), target_exe.c_str(), FALSE)) {
            DeleteFileW((target_exe + L".laa.bak").c_str());
            restored++;
        }
    }

    out_msg = L"Rollback complete: removed " + std::to_wstring(removed) +
              L" file(s), restored " + std::to_wstring(restored) + L" backup(s).";
    return true;
}

// -----------------------------------------------------------------------------
// SEH / VEH-Guarded DLL Loader (Catches STATUS_ILLEGAL_INSTRUCTION 0xC000001D!)
// -----------------------------------------------------------------------------
static volatile DWORD g_last_exc_code = 0;
static volatile uintptr_t g_last_exc_addr = 0;

static LONG CALLBACK veh_handler(PEXCEPTION_POINTERS ep) {
    DWORD code = ep->ExceptionRecord->ExceptionCode;
    if (code == EXCEPTION_ILLEGAL_INSTRUCTION || code == EXCEPTION_PRIV_INSTRUCTION) {
        g_last_exc_code = code;
        g_last_exc_addr = reinterpret_cast<uintptr_t>(ep->ExceptionRecord->ExceptionAddress);
        // Terminate cleanly with distinct exit code 29 so CI/caller immediately sees 0xC000001D
        ExitProcess(29);
    }
    return EXCEPTION_CONTINUE_SEARCH;
}

static int verify_dll_load(const std::wstring& dll_path) {
    PVOID veh = AddVectoredExceptionHandler(1, veh_handler);
    SetErrorMode(SEM_FAILCRITICALERRORS | SEM_NOOPENFILEERRORBOX);

    // Ensure sibling DLLs (e.g. DSOAL's dsoal-aldrv.dll next to dsound.dll) are discoverable
    size_t slash = dll_path.find_last_of(L"\\/");
    if (slash != std::wstring::npos) {
        std::wstring parent = dll_path.substr(0, slash);
        SetDllDirectoryW(parent.c_str());
    }

    HMODULE hm = LoadLibraryExW(dll_path.c_str(), nullptr, LOAD_WITH_ALTERED_SEARCH_PATH);
    DWORD err = GetLastError();
    if (hm) {
        FreeLibrary(hm);
    }
    SetDllDirectoryW(nullptr);
    if (veh) RemoveVectoredExceptionHandler(veh);

    if (hm) {
        wprintf(L"[OK]   Loaded %ls\n", dll_path.c_str());
        return 0;
    }
    wprintf(L"[FAIL] Failed to load %ls (Win32 error %lu)\n", dll_path.c_str(), static_cast<unsigned long>(err));
    return 1;
}

// -----------------------------------------------------------------------------
// System Health Diagnostics (--diag)
// -----------------------------------------------------------------------------
static std::wstring run_diagnostics() {
    std::wstringstream ss;
    CpuFeatures cpu = detect_cpu();
    std::wstring root = get_starinstaller_root();

    ss << L"===========================================================\r\n";
    ss << L"  StarInstaller System Diagnostics (StarPatcher v" << kVersion << L")\r\n";
    ss << L"===========================================================\r\n";
    ss << L"Process Arch : " << (sizeof(void*) == 8 ? L"64-bit (x64)" : L"32-bit (x86)") << L"\r\n";
    ss << L"CPU Vendor   : " << utf8_to_wide(cpu.vendor) << L"\r\n";
    ss << L"CPU ISA      : "
       << (cpu.sse ? L"SSE " : L"")
       << (cpu.sse2 ? L"SSE2 " : L"")
       << (cpu.sse3 ? L"SSE3 " : L"")
       << (cpu.ssse3 ? L"SSSE3 " : L"")
       << (cpu.sse41 ? L"SSE4.1 " : L"")
       << (cpu.sse42 ? L"SSE4.2 " : L"")
       << (cpu.popcnt ? L"POPCNT " : L"")
       << (cpu.avx ? L"AVX " : L"")
       << (cpu.avx2 ? L"AVX2 " : L"")
       << (cpu.fma ? L"FMA3 " : L"")
       << (cpu.bmi1 ? L"BMI1 " : L"")
       << (cpu.bmi2 ? L"BMI2 " : L"")
       << (cpu.avx512f ? L"AVX-512 " : L"")
       << L"\r\n";

    if (!cpu.avx || !cpu.avx2) {
        ss << L"[!] Notice   : Host CPU lacks AVX/AVX2. Use FastRedirect (`--avx-redirect=spoof`)\r\n";
        ss << L"               to prevent 0xC000001D Illegal Instruction crashes in modern apps.\r\n";
    }
    ss << L"Install Root : " << root << L"\r\n\r\n";

    wchar_t sysdir[MAX_PATH] = {0};
    GetSystemDirectoryW(sysdir, MAX_PATH);
    std::wstring sys(sysdir);

    struct Check { const wchar_t* label; std::wstring path; };
    std::vector<Check> checks = {
        { L"VC++ 2015-2026 (msvcp140.dll)",   sys + L"\\msvcp140.dll" },
        { L"VC++ Runtime (vcruntime140.dll)", sys + L"\\vcruntime140.dll" },
        { L"DirectX 9 (d3dx9_43.dll)",        sys + L"\\d3dx9_43.dll" },
        { L"DirectX 11 (d3dx11_43.dll)",      sys + L"\\d3dx11_43.dll" },
        { L"XAudio2 (XAudio2_7.dll)",         sys + L"\\XAudio2_7.dll" },
        { L"OpenAL (OpenAL32.dll)",           sys + L"\\OpenAL32.dll" },
        { L"Vulkan Loader (vulkan-1.dll)",    sys + L"\\vulkan-1.dll" },
        { L"LAV Filters (LAVVideo.ax)",       root + L"\\LAVFilters\\x86\\LAVVideo.ax" },
        { L"WineVDM (otvdmw.exe)",            root + L"\\WineVDM\\otvdmw.exe" },
        { L"FastRedirect CPU/GPU Engine",     root + L"\\FastRedirect\\fastredirect.exe" },
        { L"dgVoodoo 2 Drop-in",              root + L"\\XPGameFixes\\dgVoodoo2\\dgVoodooCpl.exe" },
        { L"DXVK (Vulkan D3D8-11)",           root + L"\\XPGameFixes\\DXVK\\x32\\d3d9.dll" },
        { L"DDrawCompat",                     root + L"\\XPGameFixes\\DDrawCompat\\ddraw.dll" },
        { L"Xidi (DirectInput->XInput)",      root + L"\\XPGameFixes\\DirectInput_to_XInput\\Win32\\dinput8.dll" },
        { L"GFWL Bypass (XDead xlive.dll)",   root + L"\\XPGameFixes\\GFWL_xliveless\\xlive.dll" },
        { L"Ruffle Flash Emulator",           root + L"\\Ruffle\\ruffle.exe" },
        { L"WinHlp32 Viewer",                 root + L"\\WinHlp32\\winhlp32.exe" },
    };

    int ok_cnt = 0;
    for (const auto& c : checks) {
        bool ok = file_exists_w(c.path);
        if (ok) ok_cnt++;
        ss << (ok ? L"  [OK]      " : L"  [MISSING] ") << c.label << L"\r\n";
    }
    ss << L"\r\nSummary: " << ok_cnt << L"/" << checks.size() << L" components present.\r\n";
    return ss.str();
}

// -----------------------------------------------------------------------------
// Simple Native Win32 GUI (No external frameworks, XP–11 compatible)
// -----------------------------------------------------------------------------
enum {
    IDC_PATH = 101, IDC_BROWSE = 102, IDC_FIXCOMBO = 103,
    IDC_INSPECT = 104, IDC_APPLY = 105, IDC_ROLLBACK = 106,
    IDC_LAA = 107, IDC_DIAG = 108, IDC_OUTPUT = 109
};

static HWND g_hPath, g_hCombo, g_hOut;
static const wchar_t* kFixes[] = {
    L"dgvoodoo2", L"cnc-ddraw", L"ddrawcompat", L"d3d8to9", L"dxvk",
    L"dsoal", L"xidi", L"gfwl", L"d3drm", L"cdda", L"asiloader", L"fastredirect"
};

static void set_out(const std::wstring& txt) {
    SetWindowTextW(g_hOut, txt.c_str());
}

static std::wstring get_path_text() {
    wchar_t buf[1024] = {0};
    GetWindowTextW(g_hPath, buf, 1024);
    return buf;
}

static LRESULT CALLBACK WndProc(HWND hwnd, UINT msg, WPARAM wp, LPARAM lp) {
    switch (msg) {
    case WM_CREATE: {
        HFONT hf = static_cast<HFONT>(GetStockObject(DEFAULT_GUI_FONT));
        CreateWindowW(L"STATIC", L"Target Game / App (.exe):", WS_CHILD | WS_VISIBLE,
                      12, 14, 160, 20, hwnd, nullptr, nullptr, nullptr);
        g_hPath = CreateWindowExW(WS_EX_CLIENTEDGE, L"EDIT", L"", WS_CHILD | WS_VISIBLE | ES_AUTOHSCROLL,
                                  12, 36, 510, 24, hwnd, reinterpret_cast<HMENU>(IDC_PATH), nullptr, nullptr);
        HWND hBrowse = CreateWindowW(L"BUTTON", L"Browse...", WS_CHILD | WS_VISIBLE,
                                     530, 35, 86, 26, hwnd, reinterpret_cast<HMENU>(IDC_BROWSE), nullptr, nullptr);

        CreateWindowW(L"STATIC", L"Drop-in Fix:", WS_CHILD | WS_VISIBLE,
                      12, 72, 80, 20, hwnd, nullptr, nullptr, nullptr);
        g_hCombo = CreateWindowW(L"COMBOBOX", L"", WS_CHILD | WS_VISIBLE | CBS_DROPDOWNLIST | WS_VSCROLL,
                                 96, 68, 160, 240, hwnd, reinterpret_cast<HMENU>(IDC_FIXCOMBO), nullptr, nullptr);
        for (auto f : kFixes) SendMessageW(g_hCombo, CB_ADDSTRING, 0, reinterpret_cast<LPARAM>(f));
        SendMessageW(g_hCombo, CB_SETCURSEL, 0, 0);

        HWND b1 = CreateWindowW(L"BUTTON", L"Inspect PE/ISA", WS_CHILD | WS_VISIBLE,
                                266, 67, 105, 26, hwnd, reinterpret_cast<HMENU>(IDC_INSPECT), nullptr, nullptr);
        HWND b2 = CreateWindowW(L"BUTTON", L"Apply Fix", WS_CHILD | WS_VISIBLE,
                                378, 67, 80, 26, hwnd, reinterpret_cast<HMENU>(IDC_APPLY), nullptr, nullptr);
        HWND b3 = CreateWindowW(L"BUTTON", L"4GB LAA", WS_CHILD | WS_VISIBLE,
                                465, 67, 72, 26, hwnd, reinterpret_cast<HMENU>(IDC_LAA), nullptr, nullptr);
        HWND b4 = CreateWindowW(L"BUTTON", L"Rollback", WS_CHILD | WS_VISIBLE,
                                544, 67, 72, 26, hwnd, reinterpret_cast<HMENU>(IDC_ROLLBACK), nullptr, nullptr);
        HWND b5 = CreateWindowW(L"BUTTON", L"System Diagnostics", WS_CHILD | WS_VISIBLE,
                                12, 102, 140, 26, hwnd, reinterpret_cast<HMENU>(IDC_DIAG), nullptr, nullptr);

        g_hOut = CreateWindowExW(WS_EX_CLIENTEDGE, L"EDIT", L"",
                                 WS_CHILD | WS_VISIBLE | ES_MULTILINE | ES_READONLY | WS_VSCROLL | WS_HSCROLL,
                                 12, 136, 604, 300, hwnd, reinterpret_cast<HMENU>(IDC_OUTPUT), nullptr, nullptr);

        HWND ctrls[] = { g_hPath, hBrowse, g_hCombo, b1, b2, b3, b4, b5, g_hOut };
        for (auto c : ctrls) SendMessageW(c, WM_SETFONT, reinterpret_cast<WPARAM>(hf), TRUE);
        DragAcceptFiles(hwnd, TRUE);
        set_out(run_diagnostics());
        return 0;
    }
    case WM_DROPFILES: {
        wchar_t path[MAX_PATH] = {0};
        if (DragQueryFileW(reinterpret_cast<HDROP>(wp), 0, path, MAX_PATH)) {
            SetWindowTextW(g_hPath, path);
            CpuFeatures cpu = detect_cpu();
            set_out(format_inspection(path, inspect_pe_file(path), cpu));
        }
        DragFinish(reinterpret_cast<HDROP>(wp));
        return 0;
    }
    case WM_COMMAND: {
        int id = LOWORD(wp);
        if (id == IDC_BROWSE) {
            wchar_t file[MAX_PATH] = {0};
            OPENFILENAMEW ofn = {};
            ofn.lStructSize = sizeof(ofn);
            ofn.hwndOwner = hwnd;
            ofn.lpstrFilter = L"Executables (*.exe;*.dll)\0*.exe;*.dll\0All Files\0*.*\0";
            ofn.lpstrFile = file;
            ofn.nMaxFile = MAX_PATH;
            ofn.Flags = OFN_FILEMUSTEXIST | OFN_PATHMUSTEXIST;
            if (GetOpenFileNameW(&ofn)) {
                SetWindowTextW(g_hPath, file);
                CpuFeatures cpu = detect_cpu();
                set_out(format_inspection(file, inspect_pe_file(file), cpu));
            }
        } else if (id == IDC_INSPECT) {
            std::wstring p = get_path_text();
            CpuFeatures cpu = detect_cpu();
            set_out(format_inspection(p, inspect_pe_file(p), cpu));
        } else if (id == IDC_APPLY) {
            int sel = static_cast<int>(SendMessageW(g_hCombo, CB_GETCURSEL, 0, 0));
            if (sel >= 0 && sel < static_cast<int>(sizeof(kFixes) / sizeof(kFixes[0]))) {
                std::wstring m;
                apply_fix(kFixes[sel], get_path_text(), m);
                set_out(m);
            }
        } else if (id == IDC_LAA) {
            std::wstring m;
            patch_laa(get_path_text(), true, m);
            set_out(m);
        } else if (id == IDC_ROLLBACK) {
            std::wstring m;
            rollback_fixes(get_path_text(), m);
            set_out(m);
        } else if (id == IDC_DIAG) {
            set_out(run_diagnostics());
        }
        return 0;
    }
    case WM_DESTROY:
        PostQuitMessage(0);
        return 0;
    }
    return DefWindowProcW(hwnd, msg, wp, lp);
}

static int run_gui() {
    WNDCLASSW wc = {};
    wc.lpfnWndProc = WndProc;
    wc.hInstance = GetModuleHandleW(nullptr);
    wc.hIcon = LoadIconW(wc.hInstance, MAKEINTRESOURCEW(1));
    wc.hCursor = LoadCursorW(nullptr, MAKEINTRESOURCEW(32512));
    wc.hbrBackground = reinterpret_cast<HBRUSH>(COLOR_BTNFACE + 1);
    wc.lpszClassName = L"StarPatcherMainWnd";
    RegisterClassW(&wc);

    HWND hwnd = CreateWindowExW(
        0, wc.lpszClassName, L"StarPatcher — StarInstaller Game Compatibility & ISA Toolkit",
        WS_OVERLAPPED | WS_CAPTION | WS_SYSMENU | WS_MINIMIZEBOX,
        CW_USEDEFAULT, CW_USEDEFAULT, 640, 488, nullptr, nullptr, wc.hInstance, nullptr);
    ShowWindow(hwnd, SW_SHOW);
    UpdateWindow(hwnd);
    MSG msg;
    while (GetMessageW(&msg, nullptr, 0, 0) > 0) {
        TranslateMessage(&msg);
        DispatchMessageW(&msg);
    }
    return 0;
}

static void print_usage() {
    wprintf(
        L"StarPatcher v%ls — StarInstaller Compatibility, LAA, ISA & Diagnostics Tool\n\n"
        L"Usage:\n"
        L"  StarPatcher.exe                          Open Win32 GUI\n"
        L"  StarPatcher.exe --diag                   Run system runtime & CPU ISA diagnostics\n"
        L"  StarPatcher.exe --inspect <file>         Inspect PE imports, LAA flag & CPU ISA risk\n"
        L"  StarPatcher.exe --laa <file.exe>         Enable 4GB Large Address Aware flag (with backup)\n"
        L"  StarPatcher.exe --unlaa <file.exe>       Restore / disable 4GB LAA flag\n"
        L"  StarPatcher.exe --apply <fix> <game.exe> Deploy drop-in fix (dgvoodoo2, cnc-ddraw,\n"
        L"                                           ddrawcompat, d3d8to9, dxvk, dsoal, xidi,\n"
        L"                                           gfwl, d3drm, cdda, asiloader, fastredirect)\n"
        L"  StarPatcher.exe --rollback <game.exe>    Remove deployed fixes and restore backups\n"
        L"  StarPatcher.exe --verify-dll <file.dll>  SEH-guarded LoadLibraryW test (catches 0xC000001D)\n",
        kVersion);
}

int wmain(int argc, wchar_t** argv) {
    if (argc <= 1) {
        return run_gui();
    }
    std::wstring cmd = to_lower_w(argv[1]);
    if (cmd == L"--help" || cmd == L"-h" || cmd == L"/?") {
        print_usage();
        return 0;
    }
    if (cmd == L"--diag") {
        wprintf(L"%ls\n", run_diagnostics().c_str());
        return 0;
    }
    if (cmd == L"--inspect" && argc >= 3) {
        CpuFeatures cpu = detect_cpu();
        PeReport r = inspect_pe_file(argv[2]);
        wprintf(L"%ls\n", format_inspection(argv[2], r, cpu).c_str());
        return r.valid ? 0 : 1;
    }
    if (cmd == L"--laa" && argc >= 3) {
        std::wstring m;
        bool ok = patch_laa(argv[2], true, m);
        wprintf(L"%ls\n", m.c_str());
        return ok ? 0 : 1;
    }
    if (cmd == L"--unlaa" && argc >= 3) {
        std::wstring m;
        bool ok = patch_laa(argv[2], false, m);
        wprintf(L"%ls\n", m.c_str());
        return ok ? 0 : 1;
    }
    if (cmd == L"--apply" && argc >= 4) {
        std::wstring m;
        bool ok = apply_fix(argv[2], argv[3], m);
        wprintf(L"%ls\n", m.c_str());
        return ok ? 0 : 1;
    }
    if (cmd == L"--rollback" && argc >= 3) {
        std::wstring m;
        bool ok = rollback_fixes(argv[2], m);
        wprintf(L"%ls\n", m.c_str());
        return ok ? 0 : 1;
    }
    if (cmd == L"--verify-dll" && argc >= 3) {
        return verify_dll_load(argv[2]);
    }
    print_usage();
    return 1;
}
