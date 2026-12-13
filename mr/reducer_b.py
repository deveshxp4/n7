#!/usr/bin/env python3
import sys
def flush(k, c, e):
    if k and c is not None and e: print(f"{k}\t{c/e:.4f}")   # Mt / TWh = kg CO2 per kWh
cur=c=e=None
for l in sys.stdin:
    k, v = l.strip().split("\t")
    if k != cur:
        flush(cur, c, e); cur, c, e = k, None, None
    t, x = v.split(":"); x = float(x)
    if t=="C": c = x
    else: e = x
flush(cur, c, e)
