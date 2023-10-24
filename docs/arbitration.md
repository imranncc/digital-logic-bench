# ADR 2 · Reserve a stalled selection

Proposed for turn_mux. Use one clock. Lane zero drives left and lane one drives right. Each sender independently asserts its request bit and holds the payload until the corresponding take bit is high at a rising edge. Assert reset across an initial edge. Reset cancels outstanding requests and restores left priority.

The mux offers a word whenever a sender requests service outside reset. Its upper bit identifies the sender. The lower WIDTH bits carry the payload. Space permits acceptance. At most one take bit can be high.

Recomputing the winner each cycle costs less state but lets a late arrival replace an offered word. Hold the owner through a stall, then give the opposite lane priority after each acceptance. A stalled right offer must survive a new left request even when left has priority. With both continuously requesting, each wins once per pair of acceptances. There is no cycle bound when space stays low.

Run `sh tests/run.sh`. The mux bench checks the late arrival, eight contested pairs and reset during a reservation. Revisit this interface if senders need to withdraw requests. That requires an explicit cancellation rule or storage for the offered payload.
