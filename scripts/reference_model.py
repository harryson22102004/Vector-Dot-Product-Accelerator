#!/usr/bin/env python3
"""Fixed-width reference model for the sequential signed dot-product RTL."""
from __future__ import annotations
from random import Random


def signed_wrap(value: int, width: int) -> int:
    if width < 1:
        raise ValueError("width must be positive")
    mask = (1 << width) - 1
    value &= mask
    return value - (1 << width) if value & (1 << (width - 1)) else value


def dot_product(a: list[int], b: list[int], data_width: int,
                acc_width: int, saturate: bool = False) -> tuple[int, bool]:
    if not a or len(a) != len(b):
        raise ValueError("vectors must have the same non-zero length")
    if data_width < 1 or acc_width < 2 * data_width:
        raise ValueError("invalid data/accumulator width")
    lo, hi = -(1 << (acc_width - 1)), (1 << (acc_width - 1)) - 1
    acc, overflow = 0, False
    for x, y in zip(a, b):
        exact = acc + signed_wrap(x, data_width) * signed_wrap(y, data_width)
        if exact < lo or exact > hi:
            overflow = True
            acc = min(max(exact, lo), hi) if saturate else signed_wrap(exact, acc_width)
        else:
            acc = exact
    return acc, overflow


def main() -> None:
    width, length, acc_width = 8, 8, 16
    lo, hi = -(1 << (width - 1)), (1 << (width - 1)) - 1
    directed = [
        ([-128] * length, [-128] * length),
        ([-128] * length, [127] * length),
        ([91, -91] * 4, [73] * length),
        ([0] * length, [hi] * length),
    ]
    for a, b in directed:
        for sat in (False, True):
            result, _ = dot_product(a, b, width, acc_width, sat)
            assert -(1 << 15) <= result <= (1 << 15) - 1

    rng = Random(20261207)
    for case in range(10000):
        a = [rng.randint(lo, hi) for _ in range(length)]
        b = [rng.randint(lo, hi) for _ in range(length)]
        for sat in (False, True):
            got, overflow = dot_product(a, b, width, acc_width, sat)
            ref, ref_overflow = 0, False
            for x, y in zip(a, b):
                exact = ref + x * y
                step_overflow = exact < -(1 << 15) or exact > (1 << 15) - 1
                ref_overflow |= step_overflow
                if step_overflow and sat:
                    ref = min(max(exact, -(1 << 15)), (1 << 15) - 1)
                else:
                    ref = signed_wrap(exact, acc_width)
            assert (got, overflow) == (ref, ref_overflow), (case, sat, got, ref)
    print("PASS: 10,000 deterministic vectors in both wrap/saturate modes")


if __name__ == "__main__":
    main()
