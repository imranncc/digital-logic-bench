"""Predict delivery from acceptance age and each receiver's outstanding work."""
from collections import Counter, deque
from itertools import product
from pathlib import Path
from random import Random
from subprocess import run, PIPE
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]


def traffic():
    # Enumerate four cycles of nonzero arrival and ready masks after reset.
    # Use a smaller alphabet here to isolate competing arrivals and skew.
    for pattern in product(product((1, 2, 3), (1, 2, 3)), repeat=4):
        yield 1, 0, 0
        for arrivals, ready in pattern:
            yield 0, arrivals, ready
        yield 0, 0, 3
    rng = Random(194)
    for i in range(3000):
        yield int(i % 137 == 0), rng.randrange(4), rng.randrange(4)
    for _ in range(8):
        yield 0, 0, 3


def predict(width, counts):
    owed = [deque(), deque()]
    pending = [None, None]
    winner = None
    turn = 0
    mask = (1 << width) - 1
    for cycle, (reset, arrivals, ready) in enumerate(traffic()):
        if reset:
            if len(owed[0]) != len(owed[1]):
                counts["partial_reset"] += 1
            owed = [deque(), deque()]
            pending = [None, None]
            winner = None
            turn = 0
        for lane in range(2):
            if pending[lane] is None and arrivals & (1 << lane):
                pending[lane] = (cycle * 37 + lane * 11) & mask
        request = sum(1 << i for i in range(2) if pending[i] is not None)
        inputs = (reset, request, pending[0] or 0, pending[1] or 0, ready)
        valid = take = word = 0
        if not reset:
            depth = max(map(len, owed))
            for lane, queue in enumerate(owed):
                # The faster receiver waits for its peer to catch up.
                if queue and len(queue) == depth and cycle - queue[0][0] >= 2:
                    valid |= 1 << lane
                    word = queue[0][1]
                    if ready & (1 << lane):
                        queue.popleft()
                        counts[f"delivered{lane}"] += 1
            if valid in (1, 2):
                counts["one_pending"] += 1
            if request and winner is None:
                winner = turn if pending[turn] is not None else 1 - turn
            if winner is not None and max(map(len, owed)) < 3:
                take = 1 << winner
                item = (cycle, (winner << width) | pending[winner])
                for queue in owed:
                    queue.append(item)
                pending[winner] = None
                turn = 1 - winner
                winner = None
                counts["accepted"] += 1
                if depth == 3:
                    counts["full_exchange"] += 1
        yield inputs, (cycle, take, valid, word)
    if any(owed) or any(p is not None for p in pending):
        raise RuntimeError("undrained stream")


def replay(width):
    counts = Counter()
    rows = list(predict(width, counts))
    with TemporaryDirectory() as folder:
        binary = Path(folder) / "feed"
        vectors = Path(folder) / "vectors"
        vectors.write_text("".join("%d %d %d %d %d\n" % x for x, _ in rows))
        run(["iverilog", "-g2012", "-Wall", "-s", "feed_test",
             f"-Pfeed_test.WIDTH={width}", "-o", str(binary),
             *sorted(map(str, (ROOT / "rtl").glob("*.sv"))),
             "examples/feed.sv"], check=True, cwd=ROOT)
        result = run(["vvp", str(binary), f"+vectors={vectors}"],
                     text=True, stdout=PIPE, timeout=30)
    if result.returncode:
        raise SystemExit(result.stdout[-300:])
    lines = result.stdout.splitlines()
    if len(lines) != len(rows):
        raise SystemExit(f"expected {len(rows)} samples, saw {len(lines)}")
    for (inputs, expected), line in zip(rows, lines):
        if line.split() != list(map(str, expected)):
            raise SystemExit(f"width {width} inputs {inputs} expected {expected} saw {line}")
    for event in ("partial_reset", "one_pending", "full_exchange", "delivered0", "delivered1"):
        if not counts[event]:
            raise SystemExit(f"missing coverage for {event}")
    print(f"PASS feed width={width} cycles={len(rows)}", dict(counts))


if __name__ == "__main__":
    for bits in (1, 8, 17):
        replay(bits)
