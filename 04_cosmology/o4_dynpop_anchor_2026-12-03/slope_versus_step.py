#!/usr/bin/env python3
"""Does the registered scale step at the darkest quartile, or slope with f?

Same Salpeter sample, keep gate, mu_std, and joint likelihood as R.fit.
The scale is a function of the observed dark fraction. Scatter and the
population prior on latent log g_bar stay shared.

  constant   one scale
  step       two scales, split at the 75th percentile of f
  slope      ln a0 = ln a_pivot + beta * (f - median f)
  quartiles  one scale in each quartile of f

The step is the top quartile against the other three, so it sits inside
the quartile model. beta = 0 is the constant model. Comparison lnL is the
profile maximum. The 95% cut 3.841 is the one already used for one
parameter; 5.991 and 7.815 are the same chi-square cut for two and three.
"""

from __future__ import annotations

import json
import math
import sys
from pathlib import Path

import numpy as np
from scipy import special

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "02_galaxy_dynamics"))

import highz_a0_method as M
import imf_zero
import run_dynpop_anchor as R

THR = {1: 3.841, 2: 5.991, 3: 7.815}
SIG = np.array([0.0, 0.05, 0.1, 0.2, 0.35])
JSON = (
    Path(__file__).resolve().parents[2]
    / "02_galaxy_dynamics"
    / "A0_DISTANCE_CORRECTED_2026-09-16.json"
)


def logA_vec(like, lna0, sig):
    """Per-galaxy log a0. Same sum as JointA0Likelihood.logA. Shape (S, n, U)."""
    sig = np.atleast_1d(np.asarray(sig, float))
    lna0 = np.asarray(lna0, float)
    u = like.u
    lngp = np.log(M.g_pred(np.exp(u)[None, :], np.exp(lna0)[:, None]))
    eps = math.sqrt(2.0) * sig[:, None] * like.t[None, :]
    lngt = lngp[None, :, :, None] + eps[:, None, None, :]
    D = like.d
    ft = 1.0 - np.exp(u[None, None, :, None] - lngt)
    sf = D["s_f"][None, :, None, None]
    sl = D["s_lng"][None, :, None, None]
    r1 = (D["f"][None, :, None, None] - ft) / sf
    r2 = (D["lng"][None, :, None, None] - lngt) / sl
    ll = -0.5 * (r1 * r1 + r2 * r2) - np.log(sf * sl) - math.log(2 * math.pi)
    return special.logsumexp(ll + like.lw[None, None, None, :], axis=3)


def contract(A, like, m, s):
    lp = -0.5 * ((like.u - m) / s) ** 2
    lp = lp - special.logsumexp(lp)
    return special.logsumexp(A + lp[None, None, None, :], axis=-1)


def galaxy_ln(A_sig, like, m, s):
    lp = -0.5 * ((like.u - m) / s) ** 2
    lp = lp - special.logsumexp(lp)
    return special.logsumexp(A_sig + lp[None, :], axis=1)


def precompute(like, grid, sig):
    rows = []
    for i, la in enumerate(grid):
        rows.append(like.logA(float(la), sig))
        if i % 40 == 0:
            print(f"precompute {i + 1}/{len(grid)}", flush=True)
    return np.stack(rows, axis=0)


def slope_surface(C, grid, beta, df):
    """Interpolated profile. Returns best_val[b, s], best_p[b, s], outside[b, s]."""
    G, S, n = C.shape
    step = float(grid[1] - grid[0])
    best_val = np.full((len(beta), S), -np.inf)
    best_p = np.zeros((len(beta), S), dtype=np.int32)
    outside = np.zeros((len(beta), S), dtype=bool)
    gal_axis = np.arange(n)
    for b0 in range(0, len(beta), 15):
        b = beta[b0 : b0 + 15]
        target = grid[None, :, None] + b[:, None, None] * df[None, None, :]
        pos = (target - grid[0]) / step
        out = (pos < -1e-6) | (pos > (G - 1) + 1e-6)
        pos_c = np.clip(pos, 0.0, G - 1.0)
        j0 = np.minimum(np.floor(pos_c).astype(np.int32), G - 2)
        t = pos_c - j0
        gal = np.broadcast_to(gal_axis, j0.shape)
        for s in range(S):
            mixed = (1.0 - t) * C[j0, s, gal] + t * C[j0 + 1, s, gal]
            val = mixed.sum(axis=-1)
            nb = int(np.argmax(val))
            # store the whole chunk, not only the winner
            best_val[b0 : b0 + len(b), s] = val.max(axis=1)
            best_p[b0 : b0 + len(b), s] = val.argmax(axis=1)
            outside[b0 : b0 + len(b), s] = out[
                np.arange(len(b)), val.argmax(axis=1)
            ].any(axis=1)
            if nb < 0:
                raise RuntimeError(nb)
    return best_val, best_p, outside


def walk_ci(xs, value, thr):
    i = int(np.argmax(value))
    dchi = 2.0 * (value[i] - value)
    lo = hi = None
    for j in range(i, 0, -1):
        if dchi[j - 1] > thr:
            lo = float(np.interp(thr, [dchi[j], dchi[j - 1]], [xs[j], xs[j - 1]]))
            break
    for j in range(i, len(xs) - 1):
        if dchi[j + 1] > thr:
            hi = float(np.interp(thr, [dchi[j], dchi[j + 1]], [xs[j], xs[j + 1]]))
            break
    return lo, hi, bool(i in (0, len(xs) - 1))


def assign_scores(C, masks):
    return np.stack([C[:, :, m].sum(axis=-1) for m in masks], axis=0)


def joint_from_scores(scores):
    """Max over scales at each sig, then over sig. Returns lnL, sig index, grid index per piece."""
    per_sig = np.stack(
        [scores[k].max(axis=0) for k in range(scores.shape[0])], axis=0
    ).sum(axis=0)
    s = int(np.argmax(per_sig))
    idx = [int(np.argmax(scores[k, :, s])) for k in range(scores.shape[0])]
    return float(per_sig[s]), s, idx


def ln_of_vec(like, lna_vec, sig, m, s):
    A = logA_vec(like, lna_vec, sig)
    return A, like._lnL_ms(A, m, s)


def fmt_ci(ci, scale):
    if ci is None:
        return None
    return [None if x is None else round(math.exp(x) / scale, 3) for x in ci]


def main() -> None:
    _search_selftest()
    canon = float(
        json.loads(JSON.read_text())["treatments"]["T1_baseline_175"]["a0_best"]
    )
    g, share = imf_zero.sample()
    f_all = 1.0 - share
    s_f = np.maximum(R.F_FLOOR, np.abs(share) * R.LN10 * R.SIG_LOGR_SPS)
    view = R.view(g, f_all, s_f)
    keep = (
        np.isfinite(view["f"])
        & np.isfinite(view["lng"])
        & (view["f"] > R.F_KEEP[0])
        & (view["f"] < R.F_KEEP[1])
    )
    vv = {k: np.asarray(x)[keep] for k, x in view.items()}
    fk = vv["f"]
    like = M.JointA0Likelihood(vv, "fdm")
    edges = np.quantile(fk, [0.0, 0.25, 0.5, 0.75, 1.0])
    bin_id = np.digitize(fk, edges[1:-1], right=False)
    masks = [bin_id == i for i in range(4)]
    step_masks = [bin_id < 3, bin_id == 3]
    f_pivot = float(np.median(fk))
    df = fk - f_pivot
    registered = R.fit(view)
    print(
        f"n_in {len(g)}  n_kept {int(keep.sum())}  dropped {int((~keep).sum())}"
        f"  f_edges " + " ".join(f"{x:.3f}" for x in edges) + f"  f_pivot {f_pivot:.3f}"
        f"  n_quartile {[int(m.sum()) for m in masks]}"
        f"  n_step {[int(m.sum()) for m in step_masks]}"
        f"  canon/A0_REF {canon / R.A0_REF:.4f}"
        f"  registered_a0/A0_REF {registered['a0'] / R.A0_REF:.3f}"
        f"  registered_sig {registered['sig_best']}  registered_at_edge {registered['at_edge']}",
        flush=True,
    )

    grid = R.GRID.copy()
    sig = SIG.copy()
    beta = np.linspace(-2.0, 12.0, 141)
    # Low side of the registered grid is 0.1. Q1 has previously sat on that edge.
    grid = np.concatenate(
        [
            grid[0] + np.arange(-int(round(math.log(10.0) / 0.03)), 0) * 0.03,
            grid,
        ]
    )
    A = precompute(like, grid, sig)
    # Scalar path on one node must match the vector path. Checked once, off the data timer.
    probe = int(np.argmin(np.abs(grid - math.log(R.A0_REF * 2.0))))
    got = logA_vec(like, np.full(fk.shape, grid[probe]), sig)
    if np.max(np.abs(got - A[probe])) > 1e-8:
        raise SystemExit("vector logA drifted from the registered logA")

    def models_at(Agrid, grid, sig, beta):
        return profile_all(
            like, Agrid, grid, sig, beta, fk, df, masks, step_masks, f_pivot
        )

    result = models_at(A, grid, sig, beta)
    if result["any_sig_top"]:
        print("sig at the top of the short grid; rebuilding on SIG_EXT", flush=True)
        sig = np.asarray(R.SIG_EXT, float)
        A = precompute(like, grid, sig)
        result = models_at(A, grid, sig, beta)
    result["registered"] = registered
    result["canon"] = canon
    result["edges"] = edges
    result["f_pivot"] = f_pivot
    result["bin_id"] = bin_id
    result["fk"] = fk
    result["g"] = g
    result["share"] = share
    result["keep"] = keep
    report(result)
    separate_quartiles(g, share, keep, bin_id)
    check(result, registered)
    print("slope_versus_step CHECK_OK", flush=True)
    print("NOT claimed: a slope or a step is a new mu", flush=True)


def profile_all(like, A, grid, sig, beta, fk, df, masks, step_masks, f_pivot):
    m0, s0 = like.m0, like.s0
    # Two refinements, one frozen evaluation, per model. Each model keeps its own (m, s).
    const = profile_pieces(like, A, grid, sig, [np.ones(len(fk), dtype=bool)], m0, s0)
    step = profile_pieces(like, A, grid, sig, step_masks, m0, s0)
    quarts = profile_pieces(like, A, grid, sig, masks, m0, s0)
    slope = profile_slope(like, A, grid, sig, beta, df, m0, s0, const)
    any_sig_top = any(
        abs(model["sig"] - sig[-1]) < 1e-12 for model in (const, step, quarts, slope)
    )
    return {
        "const": const,
        "step": step,
        "quartiles": quarts,
        "slope": slope,
        "any_sig_top": any_sig_top,
        "sig_grid": sig,
        "grid": grid,
        "beta": beta,
        "df": df,
        "f_pivot": f_pivot,
        "like": like,
        "masks": masks,
        "step_masks": step_masks,
    }


def profile_pieces(like, A, grid, sig, masks, m, s):
    idx = None
    isig = 0
    for i in range(3):
        C = contract(A, like, m, s)
        scores = assign_scores(C, masks)
        lnL, isig, idx = joint_from_scores(scores)
        if i < 2:
            lna = np.empty(C.shape[-1])
            for k, mask in enumerate(masks):
                lna[mask] = grid[idx[k]]
            Av = logA_vec(like, lna, sig)
            m, s, _ = like._fit_ms(Av[isig], m, s)
    C = contract(A, like, m, s)
    scores = assign_scores(C, masks)
    lnL, isig, idx = joint_from_scores(scores)
    lna = np.empty(C.shape[-1])
    for k, mask in enumerate(masks):
        lna[mask] = grid[idx[k]]
    # Profile each piece, then take the exact lnL at the quadratic hats.
    hats = []
    cis = []
    at_edge = False
    for k in range(len(masks)):
        summary = piece_summary(grid, scores, k)
        hats.append(summary)
        cis.append(summary["ci95"])
        at_edge = at_edge or summary["at_edge"]
    lna_hat = np.empty_like(lna)
    for k, mask in enumerate(masks):
        lna_hat[mask] = hats[k]["lna0_hat"]
    Ahat, Lsig = ln_of_vec(like, lna_hat, sig, m, s)
    ln_hat = float(Lsig.max())
    isig_hat = int(np.argmax(Lsig))
    use_hat = ln_hat >= lnL - 1e-6
    A_use = Ahat[isig_hat] if use_hat else gather_assign(A, idx, isig, masks)
    sig_use = float(sig[isig_hat if use_hat else isig])
    per = galaxy_ln(A_use, like, m, s)
    return {
        "lnL": ln_hat if use_hat else lnL,
        "lnL_grid": lnL,
        "m": m,
        "s": s,
        "sig": sig_use,
        "idx": idx,
        "lna": lna_hat if use_hat else lna,
        "hats": hats,
        "at_edge": at_edge or any(i in (0, len(grid) - 1) for i in idx),
        "per": per,
        "n": [int(mask.sum()) for mask in masks],
    }


def gather_assign(A, idx, isig, masks):
    n = A.shape[2]
    rows = np.empty((n, A.shape[-1]))
    gal = np.arange(n)
    placed = np.zeros(n, dtype=bool)
    for k, mask in enumerate(masks):
        rows[mask] = A[idx[k], isig, gal[mask], :]
        placed[mask] = True
    if not placed.all():
        raise RuntimeError("a galaxy was left out of the assignment")
    return rows


def piece_summary(grid, scores, k):
    n_piece, G, S = scores.shape
    other = np.zeros(S)
    for j in range(n_piece):
        if j == k:
            continue
        other = other + scores[j].max(axis=0)
    P = np.max(scores[k] + other[None, :], axis=1)
    return M.JointA0Likelihood.summarize(grid, P)


def profile_slope(like, A, grid, sig, beta, df, m, s, const):
    surface = None
    for i in range(3):
        C = contract(A, like, m, s)
        surface = slope_surface(C, grid, beta, df)
        best_val, best_p, outside = surface
        b, sidx = np.unravel_index(int(np.argmax(best_val)), best_val.shape)
        lna = grid[int(best_p[b, sidx])] + beta[b] * df
        if i < 2:
            Av = logA_vec(like, lna, sig)
            m, s, _ = like._fit_ms(Av[int(sidx)], m, s)
    C = contract(A, like, m, s)
    best_val, best_p, outside = slope_surface(C, grid, beta, df)
    b, sidx = np.unravel_index(int(np.argmax(best_val)), best_val.shape)
    b = int(b)
    sidx = int(sidx)
    p = int(best_p[b, sidx])
    # beta = 0, same (m, s), must reproduce one shared scale on this surface.
    flat = float(C.sum(axis=-1).max())
    z = int(np.argmin(np.abs(beta)))
    if abs(beta[z]) > 1e-12:
        raise RuntimeError("beta grid missed 0")
    zero = float(best_val[z].max())
    if abs(zero - flat) > 1e-3:
        raise RuntimeError(f"beta=0 profile {zero} != one-scale profile {flat}")
    # Exact polish on a small neighborhood, plus the one-scale peak (beta = 0).
    cands = [
        (grid[p] + float(beta[b]) * df, float(beta[b]), float(grid[p])),
        (np.full_like(df, float(const["lna"][0])), 0.0, float(const["lna"][0])),
    ]
    for db in (-0.05, 0.05, -0.1, 0.1):
        for dl in (-0.015, 0.015, -0.03, 0.03):
            cands.append(
                (
                    float(grid[p] + dl) + (float(beta[b]) + db) * df,
                    float(beta[b]) + db,
                    float(grid[p] + dl),
                )
            )
    best_L = -np.inf
    best_pack = None
    clipped = bool(outside[b, sidx])
    for lna, b_here, pivot_here in cands:
        below = bool(np.any(lna < grid[0] - 1e-8))
        above = bool(np.any(lna > grid[-1] + 1e-8))
        Av, Lsig = ln_of_vec(like, lna, sig, m, s)
        j = int(np.argmax(Lsig))
        val = float(Lsig[j])
        if val > best_L:
            best_L = val
            best_pack = (
                Av[j],
                val,
                float(sig[j]),
                lna,
                below or above,
                b_here,
                pivot_here,
            )
    A_use, lnL, sig_use, lna_use, off, beta_hat, ln_pivot = best_pack
    Pbeta = best_val.max(axis=1)
    blo, bhi, b_edge = walk_ci(beta, Pbeta, THR[1])
    per = galaxy_ln(A_use, like, m, s)
    return {
        "lnL": lnL,
        "lnL_grid": float(best_val[b, sidx]),
        "m": m,
        "s": s,
        "sig": sig_use,
        "beta": beta_hat,
        "beta_interp": float(beta[b]),
        "ln_pivot": ln_pivot,
        "beta_ci95": (blo, bhi),
        "beta_at_edge": b_edge or off or clipped,
        "at_edge": off or clipped or b_edge,
        "lna": lna_use,
        "per": per,
        "zero_lnL": zero,
    }


def separate_quartiles(g, share, keep, bin_id):
    kept_idx = np.where(keep)[0]
    for i in range(4):
        sel = np.zeros(len(g), dtype=bool)
        sel[kept_idx[bin_id == i]] = True
        out = R.fit(
            R.view(
                g[sel],
                (1.0 - share)[sel],
                np.maximum(R.F_FLOOR, np.abs(share[sel]) * R.LN10 * R.SIG_LOGR_SPS),
            )
        )
        lo, hi = [None if x is None else round(x / R.A0_REF, 3) for x in out["ci95"]]
        print(
            f"separate Q{i + 1}  n {int(sel.sum())}  a0/A0_REF {out['a0'] / R.A0_REF:.3f}"
            f"  ci95 {[lo, hi]}  at_edge {out['at_edge']}  sig {out['sig_best']}"
            f"  n_fit {out['n_fit']}",
            flush=True,
        )


def report(result) -> None:
    canon = result["canon"]
    const = result["const"]
    step = result["step"]
    quarts = result["quartiles"]
    slope = result["slope"]

    def line(name, model, extra):
        print(
            f"{name}: lnL {model['lnL']:.2f}  sig {model['sig']}  at_edge {model['at_edge']}  {extra}",
            flush=True,
        )

    def show_scale(tag, summary):
        a0 = math.exp(summary["lna0_hat"])
        print(
            f"  {tag}  a0/A0_REF {a0 / R.A0_REF:.3f}  a0/canon {a0 / canon:.3f}"
            f"  ci95_over_ref {fmt_ci(summary['ci95'], R.A0_REF)}"
            f"  at_edge {summary['at_edge']}",
            flush=True,
        )

    line(
        "constant",
        const,
        f"a0/A0_REF {math.exp(const['lna'][0]) / R.A0_REF:.3f}  a0/canon {math.exp(const['lna'][0]) / canon:.3f}",
    )
    show_scale("constant profile", const["hats"][0])
    line(
        "step",
        step,
        "low/high "
        + " ".join(f"{math.exp(h['lna0_hat']) / R.A0_REF:.3f}" for h in step["hats"]),
    )
    show_scale("step below the quartile", step["hats"][0])
    show_scale("step quartile", step["hats"][1])
    a_p = math.exp(slope["ln_pivot"])
    line(
        "slope",
        slope,
        f"beta {slope['beta']:.3f}  beta_interp {slope['beta_interp']:.3f}"
        f"  beta_ci95 {[None if x is None else round(x, 3) for x in slope['beta_ci95']]}"
        f"  a_pivot/A0_REF {a_p / R.A0_REF:.3f}  a_pivot/canon {a_p / canon:.3f}"
        f"  beta_at_edge {slope['beta_at_edge']}",
    )
    fk = result["fk"]
    for i, mask in enumerate(result["masks"]):
        f_med = float(np.median(fk[mask]))
        a0 = math.exp(slope["ln_pivot"] + slope["beta"] * (f_med - result["f_pivot"]))
        print(
            f"  slope at Q{i + 1} median f {f_med:.3f}  a0/A0_REF {a0 / R.A0_REF:.3f}  a0/canon {a0 / canon:.3f}",
            flush=True,
        )
    f_edge = float(result["edges"][3])
    a_edge = math.exp(slope["ln_pivot"] + slope["beta"] * (f_edge - result["f_pivot"]))
    print(
        f"  slope at quartile edge f {f_edge:.3f}  a0/A0_REF {a_edge / R.A0_REF:.3f}"
        f"  a0/canon {a_edge / canon:.3f}",
        flush=True,
    )
    line(
        "quartiles",
        quarts,
        "scales "
        + " ".join(f"{math.exp(h['lna0_hat']) / R.A0_REF:.3f}" for h in quarts["hats"]),
    )
    for i, summary in enumerate(quarts["hats"]):
        show_scale(f"Q{i + 1}", summary)

    pairs = (
        ("slope-constant", slope["lnL"] - const["lnL"], 1),
        ("step-constant", step["lnL"] - const["lnL"], 1),
        ("quartiles-constant", quarts["lnL"] - const["lnL"], 3),
        ("quartiles-step", quarts["lnL"] - step["lnL"], 2),
        ("slope-step", slope["lnL"] - step["lnL"], 0),
        ("quartiles-slope", quarts["lnL"] - slope["lnL"], 0),
    )
    for name, dln, dof in pairs:
        dchi = 2.0 * dln
        cut = "" if dof == 0 else f"  thr95 {THR[dof]}  exceeds {dchi > THR[dof]}"
        print(f"dchi2 {name} {dchi:.2f}  dlnL {dln:.2f}{cut}", flush=True)

    labels = ("constant", "step", "slope", "quartiles")
    models = (const, step, slope, quarts)
    for i in range(4):
        bits = [f"Q{i + 1}"]
        for name, model in zip(labels, models):
            bits.append(f"{name} {model['per'][result['bin_id'] == i].sum():.1f}")
        print("bin " + "  ".join(bits), flush=True)
    print(
        f"population const m {const['m']:.3f} s {const['s']:.3f}"
        f"  step m {step['m']:.3f} s {step['s']:.3f}"
        f"  slope m {slope['m']:.3f} s {slope['s']:.3f}"
        f"  quartiles m {quarts['m']:.3f} s {quarts['s']:.3f}",
        flush=True,
    )
    floor_note(result)


def floor_note(result) -> None:
    """The lightest quartile can sit on the low grid edge. Say if the likelihood is still rising."""
    hat = result["quartiles"]["hats"][0]
    if not hat["at_edge"]:
        print("Q1 floor not at edge", flush=True)
        return
    like = result["like"]
    mask = result["masks"][0]
    lna = np.asarray(result["quartiles"]["lna"], float)
    m, s = result["quartiles"]["m"], result["quartiles"]["s"]
    sig = np.array([result["quartiles"]["sig"]])
    _, base = ln_of_vec(like, lna, sig, m, s)
    base_ln = float(base.max())
    for factor in (0.5, 0.1):
        trial = lna.copy()
        trial[mask] = trial[mask] + math.log(factor)
        _, got = ln_of_vec(like, trial, sig, m, s)
        print(
            f"Q1 floor factor {factor:.1f}  dlnL {float(got.max()) - base_ln:+.2f}",
            flush=True,
        )


def check(result, registered) -> None:
    const = result["const"]
    a0 = math.exp(const["hats"][0]["lna0_hat"])
    if abs(a0 / registered["a0"] - 1.0) > 0.02:
        raise SystemExit(f"constant scale {a0} disagrees with R.fit {registered['a0']}")
    if result["slope"]["lnL"] + 1e-3 < const["lnL"]:
        raise SystemExit("slope fell below the constant model")
    if result["step"]["lnL"] + 0.5 < const["lnL"]:
        raise SystemExit("step fell below the constant model")
    if result["quartiles"]["lnL"] + 0.5 < result["step"]["lnL"]:
        raise SystemExit("quartiles fell below the step")
    if abs(sum(const["per"]) - const["lnL"]) > 1e-4:
        raise SystemExit("per-galaxy constant lnL does not add up")


def _search_selftest() -> None:
    G, S, n = 21, 2, 5
    grid = np.linspace(0.0, 2.0, G)
    C = np.full((G, S, n), -20.0)
    C[10] = 0.0
    beta = np.linspace(-1.0, 1.0, 21)
    df = np.zeros(n)
    best_val, best_p, outside = slope_surface(C, grid, beta, df)
    z = int(np.argmin(np.abs(beta)))
    if int(best_p[z, 0]) != 10 or abs(best_val[z, 0]) > 1e-6:
        raise SystemExit(f"selftest flat failed {best_p[z, 0]} {best_val[z, 0]}")
    if outside.any():
        raise SystemExit("selftest flat flagged an exterior point")
    # A pure slope: every galaxy's peak sits at index 10 + 4*df, df in {-1,0,1}.
    df = np.array([-1.0, -1.0, 0.0, 1.0, 1.0])
    C = np.full((G, S, n), -20.0)
    for i, d in enumerate(df):
        C[10 + int(4 * d), :, i] = 0.0
    # beta such that beta * df shifts the pivot onto those peaks.
    # grid step is 0.1, index shift 4 is Δln = 0.4, so beta = 0.4 per unit df.
    beta = np.array([0.0, 0.4, 1.0])
    best_val, best_p, outside = slope_surface(C, grid, beta, df)
    b, sidx = np.unravel_index(int(np.argmax(best_val)), best_val.shape)
    if abs(beta[int(b)] - 0.4) > 1e-12:
        raise SystemExit(f"selftest slope failed beta {beta[int(b)]}")
    if abs(best_val[int(b), int(sidx)] - 0.0) > 1e-6:
        raise SystemExit(f"selftest slope score {best_val[int(b), int(sidx)]}")


if __name__ == "__main__":
    main()
