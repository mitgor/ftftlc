// MIT License, see LICENSE
// Included by the native driver, after the ISA tables.
namespace CpuProfile {
using namespace Ftl;

// The compact, versioned exchange format deliberately accepts only a flat
// object of unsigned integers. Unknown or repeated keys are errors.
struct Profile {
    u64 arch = target_is_x64 ? 64 : 1, isa = 0;
    u64 line = 0, l1d = 0, l1i = 0, l2 = 0, l3 = 0, max_l3 = 0;
    u64 other_l1d = 0, other_l1i = 0, other_l2 = 0;
    u64 tree_nodes = 0, probe_group = 0;
};
struct Field {
    const char* name;
    u64 Profile::*member;
};
constexpr Field fields[] = {
    {"arch", &Profile::arch}, {"isa", &Profile::isa}, {"line_bytes", &Profile::line},
    {"l1d_kib", &Profile::l1d}, {"l1i_kib", &Profile::l1i}, {"l2_kib", &Profile::l2},
    {"l3_kib", &Profile::l3}, {"max_l3_kib", &Profile::max_l3},
    {"other_l1d_kib", &Profile::other_l1d}, {"other_l1i_kib", &Profile::other_l1i},
    {"other_l2_kib", &Profile::other_l2}, {"tree_nodes", &Profile::tree_nodes},
    {"probe_group", &Profile::probe_group},
};
String encode(const Profile& p) {
    String out = "{\n  \"ftftlc_cpu\": 1";
    for (const Field& f : fields)
        out += ",\n  \"" + String(f.name) + "\": " + std::to_string(p.*f.member);
    return out + "\n}\n";
}
Profile decode(const String& path) {
    String file;
    if (!read_regular_file(path, file) || file.size() > 4096)
        option_error("cannot read CPU profile '%s' (maximum 4096 bytes)", path.c_str());
    StringView s(file);
    auto error = [&]() { option_error("malformed or unsupported CPU profile '%s'", path.c_str()); };
    auto space = [&]() {
        while (!s.empty() && (s[0] == ' ' || s[0] == '\t' || s[0] == '\n' || s[0] == '\r')) s.remove_prefix(1);
    };
    auto eat = [&](char ch) {
        space();
        if (s.empty() || s[0] != ch) return false;
        s.remove_prefix(1);
        return true;
    };
    Profile p;
    unsigned seen = 0;
    if (!eat('{')) error();
    do {
        if (!eat('"')) error();
        usize end = s.find('"');
        if (end == StringView::npos) error();
        auto key = s.substr(0, end);
        s.remove_prefix(end + 1);
        if (!eat(':')) error();
        space();
        usize n = 0;
        u64 value = 0;
        while (n < s.size() && s[n] >= '0' && s[n] <= '9') {
            if (n >= 15 || (n && s[0] == '0')) error();
            value = value * 10 + (s[n++] - '0');
        }
        if (!n) error();
        s.remove_prefix(n);
        unsigned bit = 1;
        if (key == "ftftlc_cpu") {
            if (value != 1) error();
        } else {
            bool found = false;
            for (const Field& f : fields) {
                bit <<= 1;
                if (f.name == key) {
                    p.*f.member = value;
                    found = true;
                    break;
                }
            }
            if (!found) error();
        }
        if (seen & bit) error();
        seen |= bit;
    } while (eat(','));
    if (!eat('}')) error();
    space();
    if (!s.empty() || seen != (2u << (sizeof(fields) / sizeof(fields[0]))) - 1) error();
    return p;
}

#if defined(__ftl_windows__) && defined(FTL_ARCH_X64)
// SYSTEM_LOGICAL_PROCESSOR_INFORMATION_EX, RelationCache. Walk all
// records because different chiplets can expose different shared caches.
static void windows_caches(Profile& p) {
    using Query = int (*)(unsigned, void*, unsigned*);
    auto query = reinterpret_cast<Query>(dlsym(nullptr, "GetLogicalProcessorInformationEx"));
    unsigned n = 0;
    if (!query || query(2, nullptr, &n) || !n || n > (1u << 24)) return;
    Vec<u8> data(n);
    if (!query(2, data.data(), &n) || n > data.size()) return;
    for (unsigned pos = 0; n - pos >= 20;) {
        const u8* r = data.data() + pos;
        u32 size, bytes, type;
        u16 line;
        std::memcpy(&size, r + 4, 4);
        std::memcpy(&line, r + 10, 2);
        std::memcpy(&bytes, r + 12, 4);
        std::memcpy(&type, r + 16, 4);
        if (size < 20 || size > n - pos) return;
        pos += size;
        auto lower = [](u64& field, u64 value) {
            if (value && (!field || value < field)) field = value;
        };
        lower(p.line, line);
        if (r[8] == 1 && type == 1) lower(p.l1i, bytes / 1024);
        if (r[8] == 1 && type == 2) lower(p.l1d, bytes / 1024);
        if (r[8] == 2 && type == 0) lower(p.l2, bytes / 1024);
        if (r[8] == 3 && type == 0) {
            lower(p.l3, bytes / 1024);
            p.max_l3 = max(p.max_l3, u64(bytes / 1024));
        }
    }
}
#endif

Profile detect() {
    Profile p;
#if defined(__APPLE__) && defined(FTL_ARCH_A64)
    auto get = [](const char* key) -> u64 {
        u64 value = 0;
        unsigned long bytes = sizeof(value);
        return sysctlbyname(key, &value, &bytes, nullptr, 0) ? 0 : value;
    };
    p.line = get("hw.cachelinesize");
    p.l1d = get("hw.perflevel0.l1dcachesize") / 1024;
    p.l1i = get("hw.perflevel0.l1icachesize") / 1024;
    p.l2 = get("hw.perflevel0.l2cachesize") / 1024;
    p.other_l1d = get("hw.perflevel1.l1dcachesize") / 1024;
    p.other_l1i = get("hw.perflevel1.l1icachesize") / 1024;
    p.other_l2 = get("hw.perflevel1.l2cachesize") / 1024;
#elif defined(__x86_64__) && defined(FTL_ARCH_X64)
    p.isa = isa_native();
#if defined(__ftl_windows__)
    windows_caches(p);
#elif defined(__linux__)
    // Linux exposes the topology of one logical CPU in sysfs.
    for (int i = 0; i < 16; ++i) {
        String base = "/sys/devices/system/cpu/cpu0/cache/index" + std::to_string(i) + "/";
        auto get = [&](const char* key) {
            String data;
            FILE* f = std::fopen((base + key).c_str(), "r");
            char buf[64];
            if (f) {
                if (std::fgets(buf, sizeof(buf), f)) data = buf;
                std::fclose(f);
            }
            return data;
        };
        String level = get("level"), type = get("type");
        if (level.empty()) break;
        u64 size = std::strtoull(get("size").c_str(), nullptr, 10);
        if (level[0] == '1' && type.starts_with("Data")) {
            p.l1d = size;
            p.line = std::strtoull(get("coherency_line_size").c_str(), nullptr, 10);
        }
        if (level[0] == '1' && type.starts_with("Instruction")) p.l1i = size;
        if (level[0] == '2') p.l2 = size;
        if (level[0] == '3') p.l3 = p.max_l3 = size;
    }
#endif
#else
    option_error("native CPU profiles require x64 or Apple Silicon");
#endif
    return p;
}

String identity;
struct Request {
    String source, file, output;
    bool lock = false, report = false, explicit_arch = false;
    bool parse(const String& a) {
        if (a.starts_with("-march=") || a.starts_with("-mcpu=")) explicit_arch = true;
        if (a == "--detect-cpu") report = true;
        else if (a.starts_with("--export-profile=")) {
            output = a.substr(17);
            if (output.empty()) option_error("missing profile output path");
        } else if (a.starts_with("-mcpu-profile=")) {
            if (!file.empty()) option_error("duplicate CPU profile");
            file = a.substr(14);
            if (file.empty()) option_error("missing CPU profile path");
        } else if (a == "-lockcputype" || a.starts_with("-lockcputype=")) {
            if (lock) option_error("duplicate CPU lock");
            lock = true;
            if (a != "-lockcputype") {
                if (!source.empty()) option_error("duplicate CPU selection");
                source = a.substr(13);
                if (source.empty()) option_error("missing CPU name");
            }
        } else if ((target_is_x64 || target_os_macos) &&
                   (a == "-mtune=native" || a == "-mtune=znver5" || a == "-mtune=apple-m4")) {
            if (!source.empty()) option_error("duplicate CPU selection");
            source = a.substr(7);
        } else return false;
        return true;
    }

    void resolve(IsaState& isa, bool inputs) const {
        if (!lock && source.empty() && file.empty() && !report && output.empty()) return;
        if (!(target_is_x64 || (target_has_neon && target_os_macos)))
            option_error("CPU profiles require x64 or Apple Silicon");
        if (lock && explicit_arch) option_error("use either -lockcputype or -march/-mcpu");
        if (!file.empty() && !source.empty()) option_error("choose a CPU name or a profile file");
        if ((report || !output.empty()) && inputs) option_error("export CPU profiles separately from compilation");
        Profile p;
        if (!file.empty()) p = decode(file);
        else if (source.empty() || source == "native") p = detect();
        else if (source == "znver5" && target_is_x64) {
            p.line = 64;
            p.l1d = 48;
            p.l1i = 32;
            p.l2 = 1024;
            for (const IsaArch& cpu : isa_arches)
                if (source == cpu.name) p.isa = cpu.bits;
        } else if (source == "apple-m4" && target_os_macos) {
            p.line = 128;
            p.l1d = 128;
            p.l1i = 192;
            p.l2 = 16384;
        } else option_error("unsupported CPU profile '%s' for this target", source.c_str());
        if (p.arch != (target_is_x64 ? 64 : 1) || (p.line && p.line != 32 && p.line != 64 && p.line != 128) ||
            p.l1d > 4096 || p.l1i > 4096 || p.l2 > (1 << 20) || p.l3 > (1 << 23) || p.max_l3 < p.l3 ||
            p.max_l3 > (1 << 23) || p.other_l1d > 4096 || p.other_l1i > 4096 || p.other_l2 > (1 << 20) ||
            p.tree_nodes > 2304 || (p.tree_nodes && !target_is_x64) ||
            (p.probe_group && (p.probe_group & (p.probe_group - 1))) ||
            (p.probe_group && (target_is_x64 ? p.probe_group < 16 || p.probe_group > 64
                                            : p.probe_group < 64 || p.probe_group > 512)) ||
            (target_is_x64 ? (!(p.isa & Sse2) || p.isa >> 46) : p.isa != 0))
            option_error("invalid cache geometry, tuning parameters or architecture in CPU profile");
        identity = encode(p);
        if (!output.empty() && write_file_atomically(output, identity)) option_error("cannot write CPU profile '%s'", output.c_str());
        if (report || !output.empty()) {
            if (report) std::fputs(identity.c_str(), stdout);
            std::exit(0);
        }
        identity += lock ? "locked" : "tuned";
        cpu_tune.line = p.line ? int(p.line) : 64;
        cpu_tune.l1i = int(p.l1i);
        cpu_tune.l1d = int(p.l1d);
        cpu_tune.l2 = int(p.l2);
        cpu_tune.l3 = int(p.l3);
        cpu_tune.tree_nodes = int(p.tree_nodes);
        cpu_tune.probe_group = int(p.probe_group);
        if (lock && target_is_x64) {
            // Reserve ZMM16..31 for the Windows late vector passes. General
            // allocation stays at AVX2, as required by private_zmm_bank.
            isa.base = target_os_windows ? p.isa & ~isa_zmm_state : p.isa;
            u64 bits = p.isa & ~isa.off;
            auto has = [&](u64 mask) { return (bits & mask) == mask; };
            cpu_tune.dispatch = 0;
            if (has(Avx | Avx2 | AvxVnni)) {
                cpu_tune.dispatch = 16;
                if (has(Avx512 | Avx512Vnni)) {
                    cpu_tune.dispatch |= 1;
                    if (has(Avx512Icl | Popcnt)) cpu_tune.dispatch |= 2;
                }
            }
        }
    }
};
} // namespace CpuProfile
