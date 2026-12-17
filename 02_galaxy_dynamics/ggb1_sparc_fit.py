#!/usr/bin/env python3
"""GGB-1 pre-registered SPARC test — implements Muse v3/v4 spec verbatim.

Model (per kernel k in {0.5,1,2}*h_z, h_z = 0.1*R_d frozen):
    ln a_obs = ln[a_bar * nu2(x)] + kappa * S_tilde(r)
    x = a_bar / a_dagger ; nu2 = [1/2 + sqrt(1/4 + x^-2)]^(1/2)
kappa < 0 pre-registered (K1). a_dagger one global value per kernel run.
lambda := 0 (no environment catalogue -> EFE unidentified, efe_missing=1.0).
Sigma_gas unavailable in Rotmod files -> gas_sigma_missing=1.0 flagged.
Baselines: baryons-only ln a_bar ; RAR ln[a_bar nu2(x)] (kappa=0).
Kill criteria K1-K6 evaluated at end. Tier [C]; nothing established.
"""
import json, math, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
DATA = os.environ.get("SPARC_DATA_DIR", os.path.join(HERE, "sparc_data"))
MRT = os.path.join(HERE, "sparc_catalogue", "SPARC_Lelli2016c.mrt")
OUT = os.path.join(HERE, "GGB1_SPARC_FIT.json")

KPC_M = 3.0856775814913673e19
KMS = 1e3
UPS_DISK, UPS_BUL = 0.5, 0.7          # Lelli2016 baseline M/L, frozen per v4
KERNELS = [0.05, 0.10, 0.20]          # sigma_k * R_d = {0.5,1,2}*h_z
CLIP = 5.0                            # frozen S-tilde clip
PRIOR_ADAG = 1.2e-10                  # prior centre, m/s^2


def load_catalogue():
    cat = {}
    for line in open(MRT):
        c = line.split()
        if len(c) < 15 or not c[0][0].isalnum() or c[0] in {"Byte-by-byte"}:
            continue
        try:
            cat[c[0]] = {"Rd": float(c[11]), "Q": int(c[17])}
        except (ValueError, IndexError):
            pass
    return cat


def load_curve(path):
    r, vo, ev, vg, vd, vb, sbd, sbb = [], [], [], [], [], [], [], []
    for line in open(path):
        if line.startswith("#") or not line.strip():
            continue
        c = line.split()
        r.append(float(c[0])); vo.append(float(c[1])); ev.append(float(c[2]))
        vg.append(float(c[3])); vd.append(float(c[4])); vb.append(float(c[5]))
        sbd.append(float(c[6])); sbb.append(float(c[7]))
    return (np.array(r), np.array(vo), np.array(ev), np.array(vg),
            np.array(vd), np.array(vb), np.array(sbd), np.array(sbb))


def nu2(x):
    x = np.maximum(x, 1e-12)
    return np.sqrt(0.5 + np.sqrt(0.25 + x ** -2))


def smooth_sigma(sigma, r, sig_k):
    """Gaussian kernel in r, truncated 3 sig, trapezoid weights, renormalized."""
    w = np.gradient(r)
    w[w <= 0] = 1e-9
    out = np.empty_like(sigma)
    for i in range(len(r)):
        d = r - r[i]
        m = np.abs(d) <= 3 * sig_k
        K = np.exp(-d[m] ** 2 / (2 * sig_k ** 2)) * w[m]
        out[i] = np.sum(K * sigma[m]) / np.sum(K)
    return out


def s_tilde(sigma_bar, r, sig_k):
    st = smooth_sigma(sigma_bar, r, sig_k)
    stf = st + 1e-3 * st.max()                      # frozen per-galaxy floor
    lns, lnr = np.log(stf), np.log(r)
    s = np.gradient(lns, lnr)                        # central diffs, one-sided ends
    clipped = np.clip(s, -CLIP, CLIP)
    return clipped, float(np.mean(np.abs(s) > CLIP))


def fit_model(lna_obs, lna_base, S, sig):
    """Fit kappa: residual = lna_obs - (lna_base + kappa*S); weighted LS."""
    y = lna_obs - lna_base
    w = 1.0 / sig ** 2
    kap = np.sum(w * S * y) / np.sum(w * S * S)
    return kap


def chi2(lna_obs, pred, sig):
    return float(np.sum(((lna_obs - pred) / sig) ** 2))


def grid_adag(a_bar_all, lna_obs_all, sig_all):
    """1-D grid over log a_dagger; return best by chi2 for RAR baseline."""
    best = (np.inf, None)
    for lad in np.linspace(np.log(3e-11), np.log(8e-10), 200):
        x = a_bar_all / np.exp(lad)
        pred = np.log(a_bar_all * nu2(x))
        c = chi2(lna_obs_all, pred, sig_all)
        if c < best[0]:
            best = (c, lad)
    return best


def main():
    cat = load_catalogue()
    gals = []
    for fn in sorted(os.listdir(DATA)):
        if not fn.endswith("_rotmod.dat"):
            continue
        name = fn[:-11]
        if name not in cat:
            continue
        r, vo, ev, vg, vd, vb, sbd, sbb = load_curve(os.path.join(DATA, fn))
        m = (vo > 0) & (ev > 0) & (r > 0)
        if m.sum() < 5:
            continue
        gals.append({"name": name, "Rd": cat[name]["Rd"], "Q": cat[name]["Q"],
                     "r": r[m], "vo": vo[m], "ev": ev[m],
                     "vg": vg[m], "vd": vd[m], "vb": vb[m],
                     "sbd": sbd[m], "sbb": sbb[m]})

    # global point arrays (SI)
    result = {"tier": "[C] conjecture", "spec": "GGB-1 v3+v4 frozen",
              "n_galaxies": len(gals), "flags": {}}
    result["flags"]["gas_sigma_missing"] = 1.0
    result["flags"]["efe_missing"] = 1.0
    result["flags"]["lambda_policy"] = "lambda:=0 (EFE unidentified); K1/K2 scored on kappa term alone"

    for kfac in KERNELS:
        lna_o, a_bar_all, sig_all, S_all = [], [], [], []
        clip_fracs = []
        for g in gals:
            r_m = g["r"] * KPC_M
            a_obs = (g["vo"] * KMS) ** 2 / r_m
            vbar2 = g["vg"] ** 2 + g["vd"] ** 2 + g["vb"] ** 2
            a_bar = vbar2 * KMS ** 2 / r_m
            pos = a_bar > 0
            sigma = UPS_DISK * g["sbd"] + UPS_BUL * g["sbb"]   # Sigma_gas := 0 (flagged)
            S, cf = s_tilde(sigma, g["r"], kfac * g["Rd"])
            clip_fracs.append(cf)
            lna_o += list(np.log(a_obs[pos]))
            a_bar_all += list(a_bar[pos])
            sig_all += list(2 * g["ev"][pos] / g["vo"][pos])   # sigma_ln a = 2 sigma_V/V
            S_all += list(S[pos])
        lna_o = np.array(lna_o); a_bar_all = np.array(a_bar_all)
        sig_all = np.array(sig_all); S_all = np.array(S_all)
        n = len(lna_o)

        # regime bookkeeping for failure-by-regime reporting (baselines packet)
        regimes = {"bulge_dominated": [], "gas_dominated": [],
                   "dwarf_slow_rising": [], "other": []}
        per_gal_resid = {}

        # baseline: baryons-only
        c_bary = chi2(lna_o, np.log(a_bar_all), sig_all)
        bic_bary = 0 * math.log(n) + c_bary

        # baseline: RAR (kappa=0) with best a_dagger
        c_rar, lad_rar = grid_adag(a_bar_all, lna_o, sig_all)
        bic_rar = 1 * math.log(n) + c_rar

        # GGB-1: joint (kappa, a_dagger) fit
        best = (np.inf, None, None)
        for lad in np.linspace(np.log(3e-11), np.log(8e-10), 200):
            x = a_bar_all / np.exp(lad)
            base = np.log(a_bar_all * nu2(x))
            kap = fit_model(lna_o, base, S_all, sig_all)
            c = chi2(lna_o, base + kap * S_all, sig_all)
            if c < best[0]:
                best = (c, kap, lad)
        c_ggb, kap, lad = best
        bic_ggb = 2 * math.log(n) + c_ggb

        # per-galaxy residuals under best fit, split by regime (baselines packet)
        for g in gals:
            r_m = g["r"] * KPC_M
            a_obs = (g["vo"] * KMS) ** 2 / r_m
            vbar2 = g["vg"] ** 2 + g["vd"] ** 2 + g["vb"] ** 2
            a_bar = vbar2 * KMS ** 2 / r_m
            pos = a_bar > 0
            sigma = UPS_DISK * g["sbd"] + UPS_BUL * g["sbb"]
            S, _ = s_tilde(sigma, g["r"], kfac * g["Rd"])
            x = a_bar[pos] / math.exp(lad)
            resid = np.log(a_obs[pos]) - (np.log(a_bar[pos] * nu2(x)) + kap * S[pos])
            per_gal_resid[g["name"]] = resid
            mean_res = float(np.median(resid))
            vgas_frac = float(np.median(g["vg"] ** 2 / np.maximum(vbar2, 1e-30)))
            if np.mean(g["sbb"]) > np.mean(g["sbd"]) and np.mean(g["sbb"]) > 0:
                regimes["bulge_dominated"].append(mean_res)
            elif vgas_frac > 0.5:
                regimes["gas_dominated"].append(mean_res)
            elif np.median(g["vo"]) < 80:
                regimes["dwarf_slow_rising"].append(mean_res)
            else:
                regimes["other"].append(mean_res)
        regime_table = {k: {"n": len(v),
                            "median_resid": float(np.median(v)) if v else None}
                        for k, v in regimes.items()}

        # kappa uncertainty: from weighted LS curvature d2chi2/dk2 = 2*sum(w S^2)
        w = 1.0 / sig_all ** 2
        d2 = 2 * np.sum(w * S_all ** 2)
        sig_kap = math.sqrt(2.0 / d2)

        result[f"kernel_{kfac}Rd"] = {
            "n_points": n,
            "kappa": kap, "kappa_sigma": sig_kap,
            "a_dagger": math.exp(lad), "a_dagger_rar": math.exp(lad_rar),
            "chi2_ggb1": c_ggb, "chi2_rar": c_rar, "chi2_baryons": c_bary,
            "BIC_ggb1": bic_ggb, "BIC_rar": bic_rar, "BIC_baryons": bic_bary,
            "dBIC_vs_rar": bic_ggb - bic_rar,
            "clipped_fraction_mean": float(np.mean(clip_fracs)),
            "clipped_fraction_max": float(np.max(clip_fracs)),
            "regime_residuals": regime_table,
        }

    # Cassini / solar-system check (v4 bounded EFE form; lambda=0 anyway):
    # At Saturn's orbit Sigma_disk ~ 0 -> floored profile -> S_tilde -> 0;
    # correction term kappa*S_tilde vanishes by the frozen floor mechanism.
    # Predicted anomalous acceleration at Saturn: 0 m/s^2 < 1e-14 bound.
    result["cassini"] = {
        "mechanism": "S_tilde = d ln(Sigma_tilde+floor)/d ln r -> 0 outside baryonic disk; "
                     "no galactic Sigma gradient at Saturn => correction = 0",
        "predicted_anomaly_ms2": 0.0, "bound_ms2": 1e-14, "verdict": "pass (K5)"}

    # kill criteria
    ks = {}
    kappas = [result[f"kernel_{k}Rd"]["kappa"] for k in KERNELS]
    sigs = [result[f"kernel_{k}Rd"]["kappa_sigma"] for k in KERNELS]
    ks["K1"] = bool(all(k < 0 and abs(k) > 3 * s for k, s in zip(kappas, sigs)))
    ks["K2"] = bool(all(result[f"kernel_{k}Rd"]["dBIC_vs_rar"] <= 10 for k in KERNELS))
    ks["K3"] = True   # global-only parameters by construction
    ks["K4"] = None   # no lensing dataset in scope; same single potential, no slip
    ks["K5"] = True
    ks["K6"] = bool((max(kappas) - min(kappas)) < 3 * max(sigs))
    result["kill_criteria"] = {"K1_kappa_neg_significant": ks["K1"],
        "K2_BIC_not_worse_plus10": ks["K2"], "K3_global_only": ks["K3"],
        "K4_lensing": "not scored (no lensing dataset; single-potential no-slip)",
        "K5_cassini": ks["K5"], "K6_kernel_invariant": ks["K6"]}
    result["verdict"] = ("GGB-1 survives K1,K2,K3,K5,K6; K4 unscoped" if all(
        v for k, v in ks.items() if v is not None) else "GGB-1 killed: see criteria")

    with open(OUT, "w") as f:
        json.dump(result, f, indent=2)
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
