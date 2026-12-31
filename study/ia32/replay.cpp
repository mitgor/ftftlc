// Trace-driven core timing estimates for 386DX, 486DX and original P5.
// See README for the explicit approximations and sensitivity scenario.
#include <algorithm>
#include <cassert>
#include <cstdint>
#include <cstdio>
#include <fstream>
#include <string>
#include <vector>
using namespace std;
struct Ins {
    int pc = 0, size = 0, components = 0, cost[3] = {}, reads = 0, writes = 0, address = 0, indexed = 0, stack = 0,
        branch = 0, u = 0, v = 0, prefix = 0, rep = 0, freq = 0;
};
static vector<unsigned> load(const string &path) {
    ifstream f(path, ios::binary | ios::ate);
    assert(f && f.tellg() % 4 == 0);
    vector<unsigned> v(f.tellg() / 4);
    f.seekg(0);
    f.read((char *)v.data(), v.size() * 4);
    assert(f);
    return v;
}
// True LRU. The first entry in each set is the most recently used.
struct Cache {
    int ways, sets, linesize;
    unsigned tags[128][4] = {};
    bool touch(unsigned a, bool allocate = true) {
        unsigned key = a / linesize + 1;
        auto &row = tags[(key - 1) % sets];
        int n = 0;
        while (n < ways && row[n] != key)
            ++n;
        bool miss = n == ways;
        if (miss && !allocate) return true;
        for (int j = min(n, ways - 1); j > 0; --j)
            row[j] = row[j - 1];
        row[0] = key;
        return miss;
    }
};
struct Predictor {
    struct Entry {
        int tag = 0, target = 0, counter = 0;
    };
    Entry table[64][4] = {};
    bool miss(int pc, int next, bool taken, bool flushed) {
        auto &row = table[pc & 63];
        int n = 0;
        while (n < 4 && row[n].tag != pc)
            ++n;
        if (n == 4 && !taken) return false;
        Entry e = n == 4 ? Entry{} : row[n];
        bool predicted = !flushed && e.counter >= 2;
        bool bad = (predicted != taken) || (taken && e.target != next);
        e.counter = (!e.counter && taken) ? 3 : clamp(e.counter + (taken ? 1 : -1), 0, 3);
        if (taken) e.target = next;
        e.tag = pc;
        for (int j = min(n, 3); j > 0; --j)
            row[j] = row[j - 1];
        row[0] = e;
        return bad;
    }
};
static bool pairable(const Ins &a, const Ins &b) {
    if (!a.u || !b.v) return false;
    int hazard = a.writes & (b.reads | b.writes);
    if ((a.stack == 1 && (b.stack == 1 || b.stack == 3)) || (a.stack == 2 && b.stack == 2)) hazard &= ~128;
    return !hazard;
}
int main(int argc, char **argv) {
    assert(argc == 15 || argc == 16);
    bool issueTwo = argc == 15;
    assert(issueTwo || string(argv[15]) == "--single");
    string file = argv[1];
    int cpu = stoi(argv[2]);
    vector<Ins> code(0x20000);
    vector<int> order;
    ifstream desc(file + ".desc");
    Ins entry;
    while (desc >> entry.pc >> entry.size >> entry.components >> entry.cost[0] >> entry.cost[1] >> entry.cost[2] >>
           entry.reads >> entry.writes >> entry.address >> entry.indexed >> entry.stack >> entry.branch >> entry.u >>
           entry.v >> entry.prefix >> entry.rep) {
        code.at(entry.pc) = entry;
        order.push_back(entry.pc);
    }
    auto pc = load(file + ".pc"), mem = load(file + ".mem");
    vector<int> banks(pc.size());
    size_t mi = 0;
    for (size_t p = 0; p < mem.size(); p += 2)
        banks.at(mem[p]) |= 1 << ((mem[p + 1] >> 2) & 7);
    Cache unified{4, 128, 16}, ic{2, 128, 32}, dc{2, 128, 32};
    Predictor btb;
    for (int row = 0; row < 8; ++row) {
        int begin = stoi(argv[3 + (row / 2) * 3 + row % 2]);
        int end = stoi(argv[4 + (row / 2) * 3 + row % 2]);
        int cycles = 0, n = 0, bytes = 0, agi = 0, split = 0, pairs = 0, taken = 0, bad = 0, branches = 0, reps = 0, hooks = 0,
            reads = 0, writes = 0, misses = 0, bank = 0, prefix = 0, prev = 0, prevTime = 1, transactions = 0;
        int previousU = 0;
        bool flushed = false;
        for (int j = begin; j < end;) {
            int currentU = pc[j];
            bool redirect = false;
            Ins &a = code.at(pc[j]);
            bool pair = issueTwo && cpu == 2 && j + 1 < end && pairable(a, code.at(pc[j + 1]));
            int last = 0, time = 0, penalty = 0, wait = 0;
            if (pair) {
                ++pairs;
                if (banks[j] & banks[j + 1]) ++bank, ++penalty;
            }
            for (int lane = 0; lane <= int(pair); ++lane) {
                Ins &i = code.at(pc[j]);
                assert(i.size && i.cost[cpu]);
                ++i.freq;
                ++n;
                bytes += i.size;
                int ticks = i.cost[cpu];
                if (cpu == 0) ticks += i.indexed;
                if (cpu && (i.address & prev)) wait = 1;
                last |= i.stack ? i.writes & ~128 : i.writes;
                if (cpu == 2 && i.prefix && prevTime == 1) ++prefix, ++penalty;
                if (cpu) {
                    Cache &c = cpu == 1 ? unified : ic;
                    misses += c.touch(i.pc);
                    if (i.pc / c.linesize != (i.pc + i.size - 1) / c.linesize) misses += c.touch(i.pc + i.size - 1);
                }
                int k = j + 1;
                if (i.rep) {
                    while (k < end && pc[k] == pc[j])
                        ++k;
                    // REPE can terminate on a mismatch without a final
                    // zero-count hook. Count elements from data accesses.
                    size_t stop = mi;
                    while (stop < mem.size() && mem[stop] < unsigned(k)) stop += 2;
                    int accesses = (stop - mi) / 2, each = i.rep == 2 ? 1 : 2;
                    int count = accesses / each;
                    assert(count * each == accesses);
                    assert(count == k - j - 1 || (i.rep == 3 && count == k - j));
                    hooks += k - j - 1;
                    reps += count;
                    static constexpr int per[4][3] = {{}, {4,3,1}, {5,4,1}, {9,7,4}};
                    if (cpu == 1 && count == 0) ticks = 5;
                    else if (cpu == 1 && i.rep == 1 && count == 1) ticks = 13;
                    else ticks += count * per[i.rep][cpu];
                }
                if (i.branch) {
                    ++branches;
                    bool jump = i.branch != 1 || (k < end && pc[k] != unsigned(i.pc + i.size));
                    if (jump) ++taken;
                    if (!cpu && jump) {
                        if (i.branch == 1) ticks += 4;
                        ticks += k < end ? code.at(pc[k]).components : 0;
                    }
                    if (cpu == 1 && jump && i.branch == 1) ticks += 2;
                    if (cpu == 2 && k < end && (previousU ? btb.miss(previousU, pc[k], jump, flushed) : jump)) {
                        ++bad;
                        penalty += 3 + lane;
                        redirect = true;
                    }
                }
                while (mi < mem.size() && mem[mi] < unsigned(k)) {
                    assert(mem[mi] >= unsigned(j));
                    unsigned m = mem[mi + 1], addr = m & 0xffffff, len = (m >> 24) & 127;
                    bool wr = m >> 31;
                    wr ? ++writes : ++reads;
                    bool unaligned = (addr & 3) + len > 4;
                    transactions += 1 + unaligned;
                    if (unaligned) ++split, penalty += (cpu == 2 ? 3 : 2);
                    if (cpu) {
                        Cache &c = cpu == 1 ? unified : dc;
                        if (c.touch(addr, !wr) && !wr) ++misses;
                        if (addr / c.linesize != (addr + len - 1) / c.linesize && c.touch(addr + len - 1, !wr) && !wr)
                            ++misses;
                    }
                    mi += 2;
                }
                time = max(time, ticks);
                j = k;
            }
            previousU = currentU;
            flushed = redirect;
            agi += wait;
            prevTime = time + wait + penalty;
            cycles += prevTime;
            prev = last;
        }
        // A separate board sensitivity check, not an assertion about actual RAM.
        int stress = cycles + (cpu ? 6 * misses : transactions + (bytes + 3) / 4);
        printf("{\"instructions\":%d,\"cycles\":%d,\"stress\":%d,\"bytes\":%d,\"reads\":%d,\"writes\":%d,"
               "\"pairs\":%d,\"agi\":%d,\"branches\":%d,\"taken\":%d,\"mispredict\":%d,\"split\":%d,"
               "\"misses\":%d,\"prefix\":%d,\"bank\":%d,\"rep_iterations\":%d,\"rep_hooks\":%d}\n",
               n, cycles, stress, bytes, reads, writes, pairs, agi, branches, taken, bad, split, misses, prefix, bank,
               reps, hooks);
    }
    assert(mi == mem.size() && stoi(argv[14]) == int(pc.size()));
    ofstream freq(file + ".freq");
    for (int a : order)
        freq << code.at(a).freq << "\n";
}
