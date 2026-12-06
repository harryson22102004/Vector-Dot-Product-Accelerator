# Design specification — vector dot-product engine

The block computes one signed dot product of two `VECTOR_LEN` vectors. Each element is a signed `DATA_WIDTH`-bit integer. It consumes one pair per active clock while `busy`, accumulates into a signed `ACC_WIDTH`-bit register, and pulses `done` when the final term is committed. `start` is accepted only while idle. `saturate` selects clamping to the signed accumulator limit on detected signed overflow; otherwise the accumulator wraps at `ACC_WIDTH`.

The current interface supplies the vectors as unpacked input arrays. This keeps the exercise focused on arithmetic and sequencing; a memory-streaming interface with ready/valid flow control is a natural next microarchitecture revision.
