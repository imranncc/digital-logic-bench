# ADR 4 · Observe the sender at the interface

Proposed simulation check. Include sim/stream_guard.sv once and attach a guard to each channel. Sample fault before the rising edge. Bit 0 reports withdrawal, bit 1 reports a changed stalled word and bit 2 reports unknown reset, control or valid data. Ignore idle data. Reset cancels a previous hold. Start with a reset edge and stop on the first unexpected fault because later state may be unknown.

A final output comparison cannot locate a sender that changes data before acceptance. The guard compares adjacent samples, including the edge that ends a stall. It costs a saved word per channel in simulation and cannot establish progress or ordering. Use a transaction scoreboard for those. The guard bench injects withdrawal, substitution, unknown data and high impedance. Run sh tests/run.sh.
