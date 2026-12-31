"""Independent native checks, outside the timed interval."""

from measure import D, cc, profiles
import check

check.D = D
check.CC = cc.copy()
check.check_lengths(profiles)
table = check.check_table(("prev", "speed"))
expected = check.compile_run("clang", "study/arm64/probes.c", "probe", "-O0")
for k in ("speed", "size"):
    print(k, flush=True)
    assert check.compile_run(k, "study/arm64/probes.c", "probe") == expected
    print(
        "periodic copies, padding, symbol lanes, prefix, width and side effects passed"
    )
    check.CC["candidate"] = cc[k]
    check.check_patterns()
