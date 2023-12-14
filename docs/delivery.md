# ADR 6 · Compare deliveries against two independent queues

Proposed for dual_feed. A FIFO buffers two words and a broadcast register holds a third. With empty storage, the first word admitted at edge n can be consumed at n + 2. At capacity, the final outstanding receiver can make room for another input on the same edge. The combinational ready path crosses both stages. Avoid feedback from take to request or from ready to valid.

The alternative is to check only the final sequences after draining. That misses a late transfer, a duplicated stalled offer, or a reset that erases evidence of a missed delivery. Instead append each accepted word to two model queues with the acceptance cycle. A receiver may see the oldest word after two cycles if its queue is at least as long as its peer's. A shorter queue means that receiver already took the current word. Reset clears both queues and the pending senders. No rollback is attempted.

| Before edge | Ready mask | Valid mask | Result |
|---|---:|---:|---|
| Both owe A | 1 | 3 | Receiver zero takes A |
| Only one owes A | 1 | 2 | No duplicate |
| Only one owes A | 2 | 2 | Receiver one takes A and frees the slot |

Run python3 examples/feed.py. Each width uses 6,561 four-cycle patterns over nonzero arrival and ready masks. Each pattern starts with reset and ends with one drain edge. An arrival only fills an idle sender. Seed 194 adds 3,000 cycles including zero masks and periodic resets, then eight drain edges. The three widths share traffic. Their payloads exercise different tag positions.

Counts include words later canceled by reset, so totals alone cannot establish delivery. The checker compares every cycle and requires full exchanges, partial resets and independent deliveries. For a mismatch inspect the width, cycle, request and ready masks first. Guard faults list input zero, input one, output zero and output one in that order. Stop at the first violation and reproduce with the same seed. This is bounded simulation. Revisit the age rule if a pipeline stage changes.
