#include <libproc.h>
#include <sys/resource.h>
#include <stdint.h>
int counters(int pid, uint64_t *out) {
    struct rusage_info_v6 r;
    if (proc_pid_rusage(pid, RUSAGE_INFO_V6, (rusage_info_t *)&r))
        return -1;
    out[0] = r.ri_instructions;
    out[1] = r.ri_cycles;
    out[2] = r.ri_pinstructions;
    return 0;
}
