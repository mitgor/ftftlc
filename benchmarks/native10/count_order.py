"""Apply the native differential instruction counter to the order probe."""
import json
import run
import trace


if __name__ == "__main__":
    if not __debug__ or not run.WIN:
        raise RuntimeError("Run on Windows with assertions")
    probe = json.loads((run.D / "order.json").read_text())
    trace.F = run.F = run.D / "order"
    result = {}
    for name in probe["results"]:
        result[name] = {}
        for label, digest in probe["binaries"].items():
            assert run.sha((run.D / (label + ".exe")).read_bytes()) == digest
            result[name][label] = [
                [trace.count(label, name, n) for n in (32, 288)] for _ in range(3)
            ]
    (run.D / "order-counts.json").write_text(json.dumps(result, indent=2) + "\n")
