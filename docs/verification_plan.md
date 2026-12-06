# Verification plan — vector dot-product accelerator

| ID | Scenario | Checker / evidence |
|---|---|---|
| DOT-01 | all-zero vectors | independent arithmetic model |
| DOT-02 | positive / negative products | signed reference model |
| DOT-03 | minimum and maximum operands | boundary vectors |
| DOT-04 | alternating signs | arithmetic reference model |
| DOT-05 | accumulator overflow | overflow flag and wrap result |
| DOT-06 | saturation enabled | clamp to signed range |
| DOT-07 | reset during computation | reset contract and busy/done state |
| DOT-08 | start while busy | command ignored; no state corruption |
| DOT-09 | back-to-back operations | done pulse and re-acceptance |
| DOT-10 | latency / throughput | cycle counters; fixed latency should equal VECTOR_LEN |

The supplied SystemVerilog test is a directed functional smoke test. The Python model checks 1,000 deterministic random cases. RTL overflow corner cases, saturation behavior and reset-abort tests still require simulator-based verification.
