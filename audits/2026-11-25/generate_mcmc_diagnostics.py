#!/usr/bin/env python3
"""Generate chain diagnostics and publication figures for the conditional toy MCMC.

This intentionally uses the declared compressed-summary model, not full LLR or
MICROSCOPE time-series data. Outputs are written beside this script.
"""
from __future__ import annotations
import json
from pathlib import Path
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

OUT = Path(__file__).parent
SEED = 20261207
NW, NSTEPS, BURN, THIN = 64, 30000, 5000, 10
Y_LLR, SIG_LLR = 0.0, 3.9e-14
Y_MIC, SIG_MIC = -1.5e-15, float(np.hypot(2.3e-15, 1.5e-15))
ETA_MIN, ETA_MAX = -0.1, 0.1
DXI_MIN, DXI_MAX = -0.1, 0.1


def logpost(x):
    eta, dxi = x
    if not (ETA_MIN <= eta <= ETA_MAX and DXI_MIN <= dxi <= DXI_MAX):
        return -np.inf
    return -0.5 * (((eta-Y_LLR)/SIG_LLR)**2 + ((dxi-Y_MIC)/SIG_MIC)**2)


def sample():
    rng = np.random.default_rng(SEED)
    x = np.column_stack([rng.normal(0, 8*SIG_LLR, NW), rng.normal(Y_MIC, 8*SIG_MIC, NW)])
    lp = np.array([logpost(v) for v in x])
    chain = np.empty((NSTEPS, NW, 2))
    accepted = 0
    step = np.array([2e-14, 1e-15])
    for t in range(NSTEPS):
        prop = x + rng.normal(size=x.shape)*step
        lp2 = np.array([logpost(v) for v in prop])
        take = np.log(rng.random(NW)) < (lp2-lp)
        x[take], lp[take] = prop[take], lp2[take]
        accepted += int(take.sum())
        chain[t] = x
    return chain, accepted/(NSTEPS*NW)


def split_rhat(x):
    # x: iterations x chains; split each chain in half.
    n, m = x.shape
    n2 = n//2
    z = np.concatenate([x[:n2], x[-n2:]], axis=1)
    n2, m2 = z.shape
    means = z.mean(axis=0)
    vars_ = z.var(axis=0, ddof=1)
    W = vars_.mean()
    B = n2 * means.var(ddof=1)
    var_hat = (n2-1)/n2*W + B/n2
    return float(np.sqrt(var_hat/W))


def acf_fft(y, max_lag=None):
    y = np.asarray(y, float)
    y = y - y.mean()
    n = len(y)
    if max_lag is None: max_lag = min(n//2, 5000)
    f = np.fft.rfft(np.concatenate([y, np.zeros_like(y)]))
    ac = np.fft.irfft(f*np.conjugate(f))[:n]
    ac /= np.arange(n, 0, -1)
    ac /= ac[0]
    return ac[:max_lag+1]


def ess_and_tau(x):
    # Mean autocorrelation across walkers; initial positive sequence truncation.
    acfs = np.array([acf_fft(x[:, j]) for j in range(x.shape[1])])
    mean_ac = acfs.mean(axis=0)
    tau = 1.0
    for k in range(1, len(mean_ac)):
        if mean_ac[k] <= 0: break
        tau += 2*mean_ac[k]
    return float(max(tau, 1.0)), float(x.size/tau)


def quantiles(samples):
    q = np.quantile(samples, [0.025, .16, .5, .84, .975], axis=0)
    labels = ['2.5%', '16%', '50%', '84%', '97.5%']
    return {name: {k: float(v) for k,v in zip(labels, q[:,i])}
            for i,name in enumerate(['eta_active','xi_Ti_minus_xi_Pt'])}


def make_plots(post, chain_post):
    names = [r'$\eta_{\rm active}$', r'$\xi_{\rm Ti}-\xi_{\rm Pt}$']
    scales = [1e14, 1e15]
    labels = [r'$10^{14}\eta_{\rm active}$', r'$10^{15}(\xi_{\rm Ti}-\xi_{\rm Pt})$']
    zpost = post*np.array(scales)
    fig, ax = plt.subplots(2,2, figsize=(8.2,7.4), constrained_layout=True)
    bins = 55
    for i in range(2):
        ax[i,i].hist(zpost[:,i], bins=bins, density=True, color='#35608d', alpha=.84, edgecolor='white', linewidth=.25)
        ax[i,i].axvline(np.median(zpost[:,i]), color='#c33b32', lw=1.5)
        ax[i,i].set_xlabel(labels[i]); ax[i,i].set_ylabel('Posterior density')
    ax[0,1].axis('off')
    # 2D density via histogram, with credible contour levels estimated from density ranks.
    H, xe, ye = np.histogram2d(zpost[:,0], zpost[:,1], bins=65, density=True)
    flat = np.sort(H.ravel())[::-1]; cdf = np.cumsum(flat)/flat.sum()
    levels = [flat[np.searchsorted(cdf, p)] for p in [.68,.95]]
    X, Y = np.meshgrid((xe[:-1]+xe[1:])/2, (ye[:-1]+ye[1:])/2, indexing='ij')
    ax[1,0].contourf(X, Y, H, levels=[levels[1], H.max()], colors=['#b9d4e9'], alpha=.9)
    ax[1,0].contourf(X, Y, H, levels=[levels[0], H.max()], colors=['#5c93bf'], alpha=.9)
    ax[1,0].axvline(np.median(zpost[:,0]), color='0.25', ls='--', lw=.8)
    ax[1,0].axhline(np.median(zpost[:,1]), color='0.25', ls='--', lw=.8)
    ax[1,0].set_xlabel(labels[0]); ax[1,0].set_ylabel(labels[1])
    ax[1,0].text(.04,.94,'68% / 95%', transform=ax[1,0].transAxes, va='top', fontsize=9)
    fig.suptitle('Conditional LLR–MICROSCOPE posterior', fontsize=14)
    fig.savefig(OUT/'mcmc_corner.png', dpi=300, bbox_inches='tight')
    fig.savefig(OUT/'mcmc_corner.pdf', bbox_inches='tight')
    plt.close(fig)

    # Traces use scaled coordinates and a subset of walkers for legibility.
    fig, axes = plt.subplots(2,1, figsize=(9,5.4), sharex=True, constrained_layout=True)
    t = np.arange(chain_post.shape[0]) + BURN
    for i in range(2):
        axes[i].plot(t, chain_post[:, :12, i]*scales[i], alpha=.28, lw=.35)
        axes[i].set_ylabel(labels[i]); axes[i].grid(alpha=.2)
    axes[-1].set_xlabel('MCMC step')
    fig.suptitle('Conditional MCMC traces (12 of 64 walkers)', fontsize=14)
    fig.savefig(OUT/'mcmc_traces.png', dpi=300, bbox_inches='tight')
    fig.savefig(OUT/'mcmc_traces.pdf', bbox_inches='tight')
    plt.close(fig)


def main():
    chain, acc = sample()
    post_chain = chain[BURN:]
    post = post_chain[::THIN].reshape(-1,2)
    diagnostics = {}
    for i,name in enumerate(['eta_active','xi_Ti_minus_xi_Pt']):
        tau, ess = ess_and_tau(post_chain[:,:,i])
        diagnostics[name] = {
            'split_rhat': split_rhat(post_chain[:,:,i]),
            'integrated_autocorrelation_time_approx': tau,
            'bulk_ess_approx': ess,
            'posterior_mean': float(post[:,i].mean()),
            'posterior_sd': float(post[:,i].std(ddof=1)),
            'mcse_mean_approx': float(post[:,i].std(ddof=1)/np.sqrt(ess)),
        }
    np.savez_compressed(OUT/'joint_toy_mcmc_chain.npz', chain=chain, posterior=post)
    make_plots(post, post_chain)
    out = {
        'status': 'conditional summary-statistic MCMC; not a full ephemeris/time-series fit',
        'seed': SEED, 'n_walkers': NW, 'n_steps': NSTEPS, 'burn_in': BURN, 'thin': THIN,
        'acceptance_fraction': acc, 'sigma_llr': SIG_LLR, 'sigma_mic': SIG_MIC,
        'model': 'eta_LLR=eta_active; eta_MIC=xi_Ti_minus_xi_Pt with F=1',
        'quantiles': quantiles(post), 'diagnostics': diagnostics,
        'files': ['joint_toy_mcmc_chain.npz','mcmc_corner.png','mcmc_corner.pdf','mcmc_traces.png','mcmc_traces.pdf'],
    }
    (OUT/'mcmc_diagnostics.json').write_text(json.dumps(out, indent=2)+'\n')
    print(json.dumps(out, indent=2))

if __name__ == '__main__':
    main()
