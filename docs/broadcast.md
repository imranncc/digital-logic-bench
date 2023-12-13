# ADR 5 · Remember who still needs each word

Proposed for broadcast_pair. Present one shared payload with two valid bits. A receiver consumes only on its own valid and ready edge. Space allows admission when empty or when all outstanding copies leave on this edge. Reset suppresses both channels and cancels any remaining copy. It cannot undo a delivery.

Requiring simultaneous readiness can deadlock receivers that alternate. Driving both valid bits until both acknowledge can duplicate a word. Store one payload and clear each pending bit independently. A new admission reloads both bits even when one receiver stayed ready.

Run sh tests/run.sh. Receiver zero takes 7 and stays ready. Only receiver one should still see 7. Its acceptance must admit 8 on the same edge. The faster receiver may lead by one word. Consider separate queues if more skew is needed. Ready remains combinational back to space.
