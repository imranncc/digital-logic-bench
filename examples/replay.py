"""Compare pre-edge RTL samples with a transaction queue."""
from collections import deque
from pathlib import Path
from random import Random
from subprocess import run
from tempfile import TemporaryDirectory
import sys

ROOT = Path(__file__).resolve().parents[1]


def traffic():
    # Each bit offers a new word only when that sender is idle.
    yield from [(1, 3, 1), (0, 3, 0), (0, 3, 0), (0, 2, 0),
                (0, 1, 0), (0, 0, 1), (0, 0, 1), (1, 3, 1), (0, 0, 1)]
    rng = Random(815)
    for i in range(4096):
        yield int(i % 173 == 172), rng.randrange(4), rng.randrange(2)
    for _ in range(5):
        yield 0, 0, 1


def model():
    queue = deque()
    pending = [None, None]
    counters = [0, 100]
    priority = 0
    held = None
    for cycle, (reset, arrivals, ready) in enumerate(traffic()):
        for lane in range(2):
            if pending[lane] is None and arrivals & (1 << lane):
                pending[lane] = counters[lane]
                counters[lane] = (counters[lane] + 1) % 256
        bits = sum(1 << i for i in range(2) if pending[i] is not None)
        inputs = (reset, bits, pending[0] or 0, pending[1] or 0, ready)
        if reset:
            queue.clear()
            pending = [None, None]
            priority, held = 0, None
        valid = int(bool(queue))
        head = queue[0] if valid else 0
        if ready and valid:
            queue.popleft()
        accepted = 0
        if bits and not reset:
            if held is None:
                held = priority if pending[priority] is not None else 1 - priority
            if len(queue) < 2:
                accepted = 1 << held
                queue.append(held * 256 + pending[held])
                pending[held] = None
                priority, held = 1 - held, None
        yield inputs, (cycle, accepted, valid, head)
    if queue or any(x is not None for x in pending):
        raise RuntimeError("drain incomplete")


def main():
    rows = list(model())
    with TemporaryDirectory() as folder:
        binary = Path(folder) / "sim"
        vectors = Path(folder) / "inputs"
        vectors.write_text("".join("%d %d %d %d %d\n" % x for x, _ in rows))
        run(["iverilog", "-g2012", "-Wall", "-s", "merge_test", "-o", str(binary),
             *sorted(map(str, (ROOT / "rtl").glob("*.sv"))),
             str(ROOT / "examples/merge.sv")], check=True)
        lines = run(["vvp", str(binary), f"+vectors={vectors}"], check=True,
                    stdout=-1, text=True, timeout=15).stdout.splitlines()
    if len(lines) != len(rows):
        sys.exit(f"expected {len(rows)} samples, got {len(lines)}")
    print("cycle reset request left right ready | take valid tagged")
    for (inputs, expected), line in zip(rows, lines):
        if line.split() != list(map(str, expected)):
            sys.exit(f"inputs {inputs}, expected {expected}, observed {line}")
        if expected[0] < 9:
            print(expected[0], *inputs, "|", *expected[1:])
    print(f"PASS merge {len(rows)} cycles")


if __name__ == "__main__":
    main()
