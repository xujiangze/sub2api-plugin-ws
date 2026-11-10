#!/usr/bin/env python3
"""Annotate disassembly archives with callee names resolved from pclntab."""
import re, sys, os

funcs = []
for line in open('/tmp/allfuncs.txt'):
    m = re.match(r'(0x[0-9a-f]+)-(0x[0-9a-f]+) (.+)', line.strip())
    if m:
        funcs.append((int(m.group(1), 16), int(m.group(2), 16), m.group(3)))
funcs.sort()

import bisect
starts = [f[0] for f in funcs]

def name_at(addr):
    i = bisect.bisect_right(starts, addr) - 1
    if i >= 0 and funcs[i][0] <= addr < funcs[i][1]:
        return funcs[i][2]
    return None

def short(name):
    # shorten runtime.* and common helpers
    for p in ('runtime.', 'internal/'):
        pass
    return name

DISASM = '/Users/dc/Desktop/点触/sub2api插件优化/sub2api_plugin_ws/disasm'
for fn in os.listdir(DISASM):
    if not fn.endswith('.s'):
        continue
    path = os.path.join(DISASM, fn)
    out = []
    for line in open(path):
        m = re.search(r'\bbl\s+(0x[0-9a-f]+)', line)
        if m:
            tgt = int(m.group(1), 16)
            n = name_at(tgt)
            if n:
                line = line.rstrip() + f'    ; -> {n}\n'
        m = re.search(r'\bb\s+(0x[0-9a-f]+)', line)
        if m and '->' not in line:
            tgt = int(m.group(1), 16)
            n = name_at(tgt)
            if n and not tgt == 0:
                line = line.rstrip() + f'    ; -> {n}\n'
        out.append(line)
    open(path.replace('.s', '.annot.s'), 'w').writelines(out)
    print(fn, '->', fn.replace('.s', '.annot.s'))
