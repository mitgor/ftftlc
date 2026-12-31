#include <libproc.h>
#include <mach/mach_time.h>
#include <sys/resource.h>
#include <stdint.h>

int snapshot(int pid, uint64_t *values) {
    struct rusage_info_v6 r;
    mach_timebase_info_data_t tb;
    if (mach_timebase_info(&tb) ||
        proc_pid_rusage(pid, RUSAGE_INFO_V6, (rusage_info_t *)&r)) return -1;
    values[0] = (r.ri_user_time + r.ri_system_time) * tb.numer / tb.denom;
    values[1] = r.ri_instructions;
    values[2] = r.ri_cycles;
    values[3] = r.ri_pinstructions;
    return 0;
}
