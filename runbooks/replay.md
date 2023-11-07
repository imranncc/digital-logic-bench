# Diagnose a mismatch

Run both README commands from a clean copy. If a tool is missing, check `iverilog -V`, `vvp -V` and `python3 -V` first. A missing sample or an unknown control bit is a failure. Stop before interpreting later rows.

The first mismatched line gives reset, request mask, left, right and ready. Compare the expected and observed cycle, take mask, valid and tagged output before the edge. An incorrect take points to priority, reservation or space. For a wrong head, walk back to the last reset and list accepted words. Remove the head on each valid and ready edge before appending a simultaneous arrival.

Keep the seed and original failure. Reduce the input prefix in a disposable copy, preserving held requests. Restore the full replay and rerun both commands after the change. Share the tool versions and shortest synthetic reproducer. Exclude local paths and unrelated waveforms.
