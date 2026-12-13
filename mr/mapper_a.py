#!/usr/bin/env python3
import sys
for l in sys.stdin:
    f = l.rstrip("\n").split(",")
    if f[2] and not f[2].startswith("OWID") and f[5]:
        print(f"{f[0]}\t{f[5]}")
