#!/usr/bin/env python3
"""Independent integer reference model for signed fixed-width dot products."""
from random import Random


def signed(value: int, width: int) -> int:
    value &= (1 << width) - 1
    return value - (1 << width) if value & (1 << (width - 1)) else value


def dot(a: list[int], b: list[int], data_width: int, acc_width: int) -> tuple[int, bool]:
    if len(a) != len(b) or not a:
        raise ValueError("vectors must have equal, non-zero length")
    lo, hi = -(1 << (acc_width - 1)), (1 << (acc_width - 1)) - 1
    total = 0
    overflow = False
    for x, y in zip(a, b):
        x, y = signed(x, data_width), signed(y, data_width)
        nxt = total + x * y
        overflow |= not (lo <= nxt <= hi)
        total = signed(nxt, acc_width)
    return total, overflow


def main() -> None:
    rng = Random(20261206)
    for case in range(1000):
        a = [rng.randrange(-(1 << 15), 1 << 15) for _ in range(8)]
        b = [rng.randrange(-(1 << 15), 1 << 15) for _ in range(8)]
        got, ov = dot(a, b, 16, 36)
        exact = sum(x * y for x, y in zip(a, b))
        assert got == signed(exact, 36), (case, got, exact)
        assert ov == (not (-(1 << 35) <= exact <= (1 << 35) - 1)), (case, ov, exact)
    print("PASS: 1000 deterministic reference-model cases")


if __name__ == "__main__":
    main()
