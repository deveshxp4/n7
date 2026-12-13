#!/usr/bin/env python3
import sys
cur, tot = None, 0.0
for l in sys.stdin:
    k, v = l.strip().split("\t")
    if k != cur:
        if cur: print(f"{cur}\t{tot:.2f}")
        cur, tot = k, 0.0
    tot += float(v)
if cur: print(f"{cur}\t{tot:.2f}")
