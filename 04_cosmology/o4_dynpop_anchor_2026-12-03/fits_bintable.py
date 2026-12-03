#!/usr/bin/env python3
"""Minimal FITS binary-table reader (numpy only; no astropy in requirements.txt).

Handles the column types used by the MaNGA DynPop JAM catalogue (J, K, I, E, D, B, L, nA, nD).
read_table(path, hdu, cols) returns {name: native-endian numpy array}.
selfcheck(path) touches only non-outcome columns (row counts, record sizes, IDs, redshift).
"""

import numpy as np

_FMT = {"J": ">i4", "K": ">i8", "I": ">i2", "E": ">f4", "D": ">f8", "B": "u1", "L": "S1"}


def _hdus(path):
    out = []
    with open(path, "rb") as fh:
        pos = 0
        while True:
            fh.seek(pos)
            cards = []
            while True:
                blk = fh.read(2880)
                if len(blk) < 2880:
                    return out
                end = False
                for i in range(36):
                    c = blk[i * 80:(i + 1) * 80].decode("ascii", "replace")
                    cards.append(c)
                    if c.rstrip() == "END":
                        end = True
                        break
                if end:
                    break
            kv = {}
            for c in cards:
                if c[8:10] == "= ":
                    kv[c[:8].strip()] = c[10:].split(" /")[0].strip().strip("'").strip()
            hdr_len = ((len(cards) + 35) // 36) * 2880
            naxis = int(kv.get("NAXIS", 0))
            size = 0
            if naxis:
                size = 1
                for i in range(1, naxis + 1):
                    size *= int(kv["NAXIS%d" % i])
                size = size * abs(int(kv["BITPIX"])) // 8 + int(kv.get("PCOUNT", 0))
            out.append((pos + hdr_len, kv))
            pos += hdr_len + ((size + 2879) // 2880) * 2880


def read_table(path, hdu, cols=None):
    start, kv = _hdus(path)[hdu]
    assert kv.get("XTENSION") == "BINTABLE", kv.get("XTENSION")
    n = int(kv["TFIELDS"])
    names, fmts = [], []
    for i in range(1, n + 1):
        t = kv["TFORM%d" % i]
        rep = "".join(ch for ch in t if ch.isdigit())
        code = t.lstrip("0123456789")
        rep = int(rep) if rep else 1
        dt = ("S%d" % rep) if code == "A" else _FMT[code]
        names.append(kv["TTYPE%d" % i])
        fmts.append(dt if (code == "A" or rep == 1) else (dt, (rep,)))
    dtype = np.dtype({"names": names, "formats": fmts})
    assert dtype.itemsize == int(kv["NAXIS1"]), (dtype.itemsize, kv["NAXIS1"])
    arr = np.fromfile(path, dtype=dtype, count=int(kv["NAXIS2"]), offset=start)
    out = {}
    for c in (cols or names):
        a = arr[c]
        if a.dtype.kind == "S":
            out[c] = np.char.strip(a.astype("U"))
        else:
            out[c] = a.astype(a.dtype.newbyteorder("="))
    return out


def selfcheck(path):
    """Structure-only check: 12 HDUs, 10296 rows each, known first IDs and z range."""
    h = _hdus(path)
    assert len(h) == 12, len(h)
    for i in range(1, 12):
        assert int(h[i][1]["NAXIS2"]) == 10296, (i, h[i][1]["NAXIS2"])
    g = read_table(path, 1, ["plateifu", "z"])
    assert list(g["plateifu"][:3]) == ["7443-1901", "7443-6103", "7443-3702"], g["plateifu"][:3]
    assert -0.001 < float(np.nanmin(g["z"])) < 0.0 and 0.16 < float(np.nanmax(g["z"])) < 0.17
    return True


if __name__ == "__main__":
    import sys
    print("selfcheck", selfcheck(sys.argv[1]))
