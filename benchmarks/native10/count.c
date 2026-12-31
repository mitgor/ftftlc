/* Dynamically count original application instructions, including CRT calls.
   Separate from timed execution. Only the single-threaded worker is traced. */
#include "dr_api.h"

static uint64 total;

static void add(uint n) {
    total += n;
}

static dr_emit_flags_t instrument(void *ctx, void *tag, instrlist_t *bb,
                                  bool trace, bool translating) {
    uint n = 0;
    for (instr_t *i = instrlist_first_app(bb); i; i = instr_get_next_app(i))
        ++n;
    if (n)
        dr_insert_clean_call(ctx, bb, instrlist_first_app(bb), (void *)add,
                             false, 1, OPND_CREATE_INT32(n));
    return DR_EMIT_DEFAULT;
}

static void finish(void) {
    file_t out = dr_open_file("instructions.txt", DR_FILE_WRITE_OVERWRITE);
    DR_ASSERT(out != INVALID_FILE);
    dr_fprintf(out, "%llu\n", (unsigned long long)total);
    dr_close_file(out);
}

DR_EXPORT void dr_client_main(client_id_t id, int argc, const char *argv[]) {
    dr_register_exit_event(finish);
    dr_register_bb_event(instrument);
}
