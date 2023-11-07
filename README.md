# Digital Logic Bench

Merge two streams into one ordered output. The receiver can pause while the merger stores two words. Each word carries a source bit so you can see who won a contested transfer.

    left  ─┐
           ├─ turn_mux ── source + payload ── pair_fifo ── receiver
    right ─┘           ◀────── space ────────────────◀──── ready

## Try a stall

Use a POSIX shell, Icarus Verilog 13 with iverilog and vvp on PATH, and Python 3.9+ with its standard library. From the project root run

    sh tests/run.sh
    python3 examples/replay.py

The first command checks each component. The second prints nine samples and checks 4,110 cycles against a Python queue. Look for these pre-edge values in the trace.

| Cycle | take | valid | tagged | What happens at the edge |
|---|---:|---:|---:|---|
| 4 | 0 | 1 | 1 | Both senders wait behind a full queue |
| 5 | 1 | 1 | 1 | Left enters as the oldest word leaves |
| 6 | 2 | 1 | 357 | Right payload 101 leaves with its source bit set |
| 7 | 0 | 0 | 0 | Reset discards both buffered words |

## Connect a source

Instantiate stream_merge with positive WIDTH, default 8. Drive request bits 0 and 1 for left and right respectively. Hold each request and payload until its take bit pulses or reset cancels it. The receiver consumes word_out on a rising edge with valid and ready high. Bit WIDTH identifies the lane. Ignore the entire bus when valid is low. The trace prints zero for invalid data.

Assert active-high reset through a rising edge before traffic. Reset suppresses transfers immediately and clears control state at the edge. Keep all signals synchronous. Avoid combinational feedback from take to request. See the [selection rule](docs/arbitration.md) and [queue transitions](docs/buffering.md).

## What the replay covers

A fixed prefix fills the queue and resets it under load. Seed 815 drives 4,096 more cycles with periodic resets, followed by five drain cycles. The model generates legal senders and predicts both admission and delivery. A wrong take fails at that cycle even if the output later happens to match.

The replay uses eight-bit data and compliant senders. It provides simulation evidence only. Other widths, clock crossings, physical timing, synthesis and exhaustive correctness remain open. See [diagnosis](runbooks/replay.md) for a failing sample.
