#!/usr/bin/env python3
"""Fetch, verify and extract the MaNGA DynPop columns used by run_dynpop_anchor.py.

Sources (CC-BY-4.0, pinned by md5):
  JAM catalogue v2: Zenodo record 17518315, SDSSDR17_MaNGA_JAM_v2.fits
      (Zhu et al. 2023, MNRAS 522, 6326, Paper I; PL models from Lu et al. 2024, MNRAS 530, 4474, Paper V)
  Stellar-population catalogue v2: Zenodo record 15742825, DynPop2_SP_SFH_v2.hdf5(.zip)
      (Lu et al. 2023, MNRAS 526, 1022, Paper II)

Needs numpy and h5py (h5py only for the stellar-population file). Prints counts and checks only;
it never prints model values.  Writes dynpop_extract.csv (10296 rows, JAM-catalogue order) and
EXTRACT_PROVENANCE.json into --out (default: this folder).

Usage: python3 extract_dynpop.py [--cache DIR] [--out DIR]
"""

import argparse
import csv
import hashlib
import json
import os
import sys
import urllib.request
import zipfile
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fits_bintable as FB  # noqa: E402

JAM = ("SDSSDR17_MaNGA_JAM_v2.fits", "88f7dc25f6cadb2c5a2de4b190d00329",
       "https://zenodo.org/api/records/17518315/files/SDSSDR17_MaNGA_JAM_v2.fits/content")
SPZ = ("DynPop2_SP_SFH_v2.hdf5.zip", "870368917b3a7c30f2da7598f21bdb2c",
       "https://zenodo.org/api/records/15742825/files/DynPop2_SP_SFH_v2.hdf5.zip/content")
SPH = ("DynPop2_SP_SFH_v2.hdf5", "543bc4d28dc5d33e1244a7c33bd631b6")

# HDU index -> short model tag (data model, Table 1 of SDSSDR17_MaNGA_JAM_v2_datamodel.pdf)
HALO = {4: "NFWcyl", 5: "NFWsph", 6: "fNFWcyl", 7: "fNFWsph", 8: "gNFWcyl", 9: "gNFWsph"}
GLOBAL = ["plateifu", "Qual", "drp3qual", "z", "DA", "Re_arcsec_MGE", "Sigma_Re", "Lambda_Re",
          "nsa_elpetro_mass", "nsa_sersic_n"]


def md5(path, chunk=1 << 22):
    h = hashlib.md5()
    with open(path, "rb") as fh:
        for b in iter(lambda: fh.read(chunk), b""):
            h.update(b)
    return h.hexdigest()


def fetch(cache, name, want, url):
    p = cache / name
    if not (p.exists() and md5(p) == want):
        print("downloading", name)
        urllib.request.urlretrieve(url, p)
    got = md5(p)
    assert got == want, (name, got, want)
    return p


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--cache", default=os.path.expanduser("~/.cache/res-nova/dynpop"))
    ap.add_argument("--out", default=str(HERE))
    a = ap.parse_args()
    cache, out = Path(a.cache), Path(a.out)
    cache.mkdir(parents=True, exist_ok=True)

    jam = fetch(cache, *JAM)
    FB.selfcheck(jam)
    g = FB.read_table(jam, 1, GLOBAL)
    cols = {k: g[k] for k in GLOBAL}
    for hdu, tag in ((10, "PLcyl"), (11, "PLsph")):
        t = FB.read_table(jam, hdu, ["log_Mt_Re", "log_ML_dyn_Re", "rhalf_arcsec", "log_Mt_rhalf"])
        cols["logMt_Re_" + tag] = t["log_Mt_Re"]
        cols["logMLdyn_Re_" + tag] = t["log_ML_dyn_Re"]
        cols["rhalf_arcsec_" + tag] = t["rhalf_arcsec"]
        cols["logMt_rhalf_" + tag] = t["log_Mt_rhalf"]
    for hdu, tag in HALO.items():
        t = FB.read_table(jam, hdu, ["fdm_Re", "log_Mt_Re"])
        cols["fdm_Re_" + tag] = t["fdm_Re"]
        cols["logMt_Re_" + tag] = t["log_Mt_Re"]

    spz = fetch(cache, *SPZ)
    sph = cache / SPH[0]
    if not (sph.exists() and md5(sph) == SPH[1]):
        with zipfile.ZipFile(spz) as z:
            # the archive stores the file as 'SP_SFH_v2.hdf5' (plus a __MACOSX resource fork);
            # its md5 is checked below against the registered md5 of DynPop2_SP_SFH_v2.hdf5
            members = [m for m in z.namelist()
                       if m.endswith("SP_SFH_v2.hdf5") and not m.startswith("__MACOSX")]
            assert len(members) == 1, members
            with z.open(members[0]) as src, open(sph, "wb") as dst:
                for b in iter(lambda: src.read(1 << 22), b""):
                    dst.write(b)
    assert md5(sph) == SPH[1], "hdf5 md5 mismatch"

    import h5py  # only needed here
    with h5py.File(sph, "r") as f:
        keys = sorted(f.keys())
        assert len(keys) == 10296 and keys[0] == "00000" and keys[-1] == "10295"
        def scal(k, name):
            v = np.asarray(f[k][name][()]).ravel()[0]
            return v.decode("utf-8") if isinstance(v, bytes) else v
        sp_id = np.array([scal(k, "plateIFU") for k in keys])
        ml_obs = np.array([float(scal(k, "ML_obs_Re")) for k in keys])
        snr = np.array([float(scal(k, "SNR_Re")) for k in keys])
    assert np.array_equal(np.char.strip(sp_id.astype("U")), cols["plateifu"]), "ID order differs"
    cols["logMLobs_Re_SPS_Salp"] = ml_obs
    cols["SNR_Re_SPS"] = snr

    out.mkdir(parents=True, exist_ok=True)
    csvp = out / "dynpop_extract.csv"
    names = list(cols)
    with open(csvp, "w", newline="") as fh:
        w = csv.writer(fh)
        w.writerow(names)
        for i in range(10296):
            w.writerow([cols[n][i] if cols[n].dtype.kind == "U" else repr(float(cols[n][i]))
                        for n in names])
    prov = {
        "sources": {
            "jam_v2": {"zenodo_record": 17518315, "file": JAM[0], "md5": JAM[1]},
            "sp_v2": {"zenodo_record": 15742825, "file": SPZ[0], "md5": SPZ[1],
                      "hdf5": SPH[0], "hdf5_md5": SPH[1]},
        },
        "rows": 10296,
        "columns": names,
        "csv_md5": md5(csvp),
    }
    (out / "EXTRACT_PROVENANCE.json").write_text(json.dumps(prov, indent=2) + "\n")
    print("wrote", csvp, "rows 10296 columns", len(names), "md5", prov["csv_md5"])


if __name__ == "__main__":
    main()
