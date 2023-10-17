# ADR 1 · Exchange words at full occupancy

Proposed for the single-clock pair_fifo. Run `sh tests/run.sh` with Icarus Verilog in SystemVerilog mode. The FIFO test reports `PASS fifo`.

A producer holds offer and word_in until space is high at a rising edge. A consumer samples word_out when valid and ready are both high. Assert reset through a rising edge before use. Reset masks space and valid and drops both entries. It leaves invalid data unspecified.

| Words before edge | Append only | Remove only | Both |
|---|---|---|---|
| Empty | A | unavailable | unavailable |
| X | X, A | empty | A |
| X, Y | unavailable | Y | Y, A |

The output is registered. A word accepted into an empty queue first becomes visible after the edge. A full queue can replace a departing word immediately. Deriving space from occupancy alone would break the ready path but stall admission for a cycle after a full queue starts draining.

The directed bench holds 56 behind 12 and 34, then checks admission on the very edge that retires 12. It checks 34 before 56. Revisit the combinational ready path if it limits timing or creates a loop in a larger design.
