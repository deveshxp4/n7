#!/usr/bin/env python3
import sys, os
src = "C" if "co2" in os.environ.get("mapreduce_map_input_file", os.environ.get("map_input_file","")) else "E"
for l in sys.stdin:
    f = l.rstrip("\n").split(",")
    if not f[2] or f[2].startswith("OWID"): continue
    val = f[5] if src=="C" else f[3]
    if val: print(f"{f[0]}|{f[1]}\t{src}:{val}")
