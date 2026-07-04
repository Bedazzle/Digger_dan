#!/usr/bin/env python3
"""Verify the built game binary against the ORIGINAL tape ("Digger Dan.tzx").

recompile/dan0.bin (the disassembly's output) must equal the tape's "dan0"
payload byte-for-byte.
"""
import os
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
PROJ = os.path.dirname(HERE)


def tzx_payloads(path):
    d = open(path, 'rb').read()
    assert d[:8] == b'ZXTape!\x1a', 'not a TZX'
    i, blocks = 10, []
    while i < len(d):
        bid = d[i]
        i += 1
        if bid == 0x10:
            ln = struct.unpack('<H', d[i + 2:i + 4])[0]
            blocks.append(d[i + 4:i + 4 + ln])
            i += 4 + ln
        elif bid == 0x11:
            ln = d[i + 15] | d[i + 16] << 8 | d[i + 17] << 16
            blocks.append(d[i + 18:i + 18 + ln])
            i += 18 + ln
        elif bid == 0x30:
            i += 1 + d[i]
        elif bid == 0x32:
            i += 2 + struct.unpack('<H', d[i:i + 2])[0]
        else:
            sys.exit('unhandled TZX block id 0x%02X' % bid)
    payloads, pending = {}, None
    for b in blocks:
        if b[0] == 0x00 and len(b) == 19:
            pending = b[2:12].decode('ascii').strip()
        elif b[0] == 0xFF:
            payloads[pending] = b[1:-1]
    return payloads


def check(name, path, addr, want):
    got = open(path, 'rb').read()
    if len(got) != len(want):
        print('FAIL "%s": size %d != tape %d' % (name, len(got), len(want)))
        return 1
    diffs = [j for j in range(len(want)) if want[j] != got[j]]
    if diffs:
        print('FAIL "%s": %d differences' % (name, len(diffs)))
        for j in diffs[:10]:
            print('   $%04X tape %02X != build %02X' % (addr + j, want[j], got[j]))
        return 1
    print('OK   "%s" %5d bytes == tape' % (name, len(want)))
    return 0


def main():
    tape = tzx_payloads(os.path.join(PROJ, 'orig', 'Digger Dan.tzx'))
    if check('dan0', os.path.join(PROJ, 'recompile', 'dan0.bin'),
             0x6000, tape['dan0']):
        sys.exit(1)


if __name__ == '__main__':
    main()
