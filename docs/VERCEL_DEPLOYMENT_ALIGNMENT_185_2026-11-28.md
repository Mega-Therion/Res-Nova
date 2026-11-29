# Vercel Deployment Recovery and Production Alignment (Issue #185)

**Date:** 2026-11-28
**Author:** R.W. Yett
**Issue:** `#185` (`Recover Vercel checks after build-rate-limit and align production deployments`)
**Automated Verifier:** [`../scripts/verify_ops_deployments_185.py`](../scripts/verify_ops_deployments_185.py) (`--self-test` offline CI mode and `--live` HTTP smoke-check mode)

## 1. Incident Summary (`2026-10-23` `build-rate-limit` Blocker)

On `2026-10-23`, `main` commit `86d27614ce4d8b6d44477279f7c00a733d273fe0` recorded failed GitHub commit statuses across three separate Vercel integrations (`Vercel – res-nova-atlas`, `Vercel – res-nova-observatory`, and `Vercel Deployments – Chyren`), all pointing to account-side Vercel `build-rate-limit` pages:

- Every push to `main` — including Lean 4 proof builds, Python verification scripts, and manuscript/ledger updates that touched no web files — triggered redundant parallel Vercel builds across multiple projects until the account build rate limit tripped.
- Because `res-nova-atlas` (`research-hub/`) and `res-nova-observatory` (`visualizer/`) were deployed as two separate Vercel projects, partial cancellations left split production SHAs (`57eea6f08281e927e9dd73d2b08b55d54236a3f3` READY on `res-nova-atlas` vs `9c61d42b5c40d0dd604215ddcd083076b91a143d` READY on `res-nova-observatory` after `57eea6f0...` was canceled).
- Dependabot PR `#182` (`eaf747202fbe55296b3847beb65339c2c4c718cc`) carried preview-only checks and was **not** promoted as a substitute for `main`.

## 2. Structural Resolution & Architectural Alignment

Rather than manually retrying rate-limited builds across two independent Vercel projects, three repository-level engineering changes resolved both the rate-limit exhaustion and the split-SHA drift permanently:

1. **Single-project consolidation of `res-nova-atlas` and `res-nova-observatory` (commit `8a11eee3`, 2026-10-30):**
   - [`../research-hub/scripts/mount-observatory.mjs`](../research-hub/scripts/mount-observatory.mjs) copies the four static observatory artifacts (`index.html`, `claims.json`, `lean_modules.json`, `evidence-atlas-lifecycle.svg`) from [`../visualizer/`](../visualizer/) into `research-hub/client/public/observatory/` immediately prior to `pnpm exec vite build`.
   - [`../research-hub/vercel.json`](../research-hub/vercel.json) runs `"buildCommand": "node scripts/mount-observatory.mjs && pnpm exec vite build"`, redirects `/observatory` to `/observatory/`, and scopes the SPA fallback rewrite `/((?!assets/|observatory(?:/|$)).*)` so `/observatory/` and its JSON/SVG assets are served directly without SPA interception.
   - As documented in [`../research-hub/README.md`](../research-hub/README.md), `chyrho/res-nova-atlas` (`https://res-nova-atlas.vercel.app`) is now the **sole** Res-Nova Vercel project (`vercel ls res-nova-observatory` confirms the retired standalone project no longer exists). Both `/` (Research Atlas) and `/observatory/` (Static Observatory) build atomically from the exact same `main` commit, making split-SHA drift between the two surfaces impossible.
2. **Path-scoped `ignoreCommand` to prevent non-web quota burn (commit `e5062ad8`, 2026-11-19):**
   - `research-hub/vercel.json` restricts Vercel builds to commits modifying `research-hub/` (`.`) or `../visualizer`. Pure physics, Lean 4, and documentation pushes exit `0` in `ignoreCommand` (`Canceled by Ignored Build Step`, reported to GitHub as `state: "success"`), preserving Vercel build quota.
3. **Shallow-clone commit-existence guard in `ignoreCommand` (commit `093349db`, 2026-11-28):**
   - On shallow Vercel clones where `VERCEL_GIT_PREVIOUS_SHA` pointed to an unfetched ancestor commit, bare `git diff --quiet "${VERCEL_GIT_PREVIOUS_SHA:-HEAD^}" HEAD` exited `128`, causing 3–4 second `Error` deployments.
   - Commit `093349dbe4832f9126a8074d350670498cd634d3` updated [`../research-hub/vercel.json`](../research-hub/vercel.json) to:
     ```json
     "ignoreCommand": "git cat-file -e \"${VERCEL_GIT_PREVIOUS_SHA:-HEAD^}^{commit}\" 2>/dev/null && git diff --quiet \"${VERCEL_GIT_PREVIOUS_SHA:-HEAD^}\" HEAD -- . ../visualizer || exit 1"
     ```
   - When `VERCEL_GIT_PREVIOUS_SHA` is absent from the shallow clone, `git cat-file -e` fails cleanly and `|| exit 1` instructs Vercel to run a full production build; when present and unchanged across `. ../visualizer`, `git diff --quiet` exits `0` to skip unnecessary builds cleanly.

## 3. Recorded Production Deployment & Source SHA State (`2026-11-28`)

| Surface / Property | Recorded Value | Verification Source |
| :--- | :--- | :--- |
| **Active Vercel Project** | `chyrho/res-nova-atlas` (serves both `/` and `/observatory/`) | `vercel project ls`, [`../research-hub/README.md`](../research-hub/README.md) |
| **Retired Vercel Project** | `res-nova-observatory` (consolidated into `res-nova-atlas` at `/observatory/` in `8a11eee3`) | `vercel ls res-nova-observatory` (`not a valid project name`) |
| **Production Deployment ID** | `dpl_8kDSwVn9aK9etJVfZNVrzU2Cbe52` | `vercel inspect dpl_8kDSwVn9aK9etJVfZNVrzU2Cbe52` |
| **Deployment URL & Aliases** | `https://res-nova-atlas-6b43hdx8q-chyrho.vercel.app` → `https://res-nova-atlas.vercel.app`, `https://res-nova-atlas-chyrho.vercel.app`, `https://res-nova-atlas-git-main-chyrho.vercel.app` | `vercel inspect` |
| **Deployment Status & Duration** | `READY` (`target: production`, `28s` build, Node `24.x`) | `vercel ls res-nova-atlas` / `vercel inspect` |
| **Web Build Source SHA** | `093349dbe4832f9126a8074d350670498cd634d3` (`main`, latest commit touching `research-hub/` or `visualizer/`) | `gh api repos/Mega-Therion/Res-Nova/commits/093349dbe4832f9126a8074d350670498cd634d3/status` (`state: "success"`, `Deployment has completed`) |
| **Current `main` HEAD SHA** | `7b65744b4e3b3a29761eccc302f60a1ece045296` (no diff in `research-hub/` or `visualizer/` since `093349db`) | `gh api repos/Mega-Therion/Res-Nova/commits/7b65744b/status` (`state: "success"`, `Vercel`: `Canceled by Ignored Build Step`, `EnTgZQ5NiS2N1721EBr8G3qPCYTY`) |
| **Preview Promotion Guard** | Dependabot PR `#182` preview `eaf747202fbe55296b3847beb65339c2c4c718cc` **not** promoted | Production built strictly from `main` |

## 4. Live HTTP Smoke Checks & GitHub CI Status Evidence

Operational HTTP reachability confirms only web asset delivery and routing; scientific claim validity and formal proof soundness are governed independently by [`../scripts/local_gate.sh`](../scripts/local_gate.sh), [`../.github/workflows/verify.yml`](../.github/workflows/verify.yml), and [`../CURRENT_STATE_READ_THIS_FIRST.md`](../CURRENT_STATE_READ_THIS_FIRST.md).

### 4.1 Public Route HTTP Smoke Checks (`2026-11-28T12:25:53Z`)

| Route | HTTP Status | `Content-Type` | Payload Size | Notes |
| :--- | :--- | :--- | :--- | :--- |
| `https://res-nova-atlas.vercel.app/` | `HTTP/2 200` | `text/html; charset=utf-8` | `368,743` bytes | Research Atlas SPA entry (`etag: "ab89a0bf53f6231de8a8bc6894dc04de"`) |
| `https://res-nova-atlas.vercel.app/observatory/` | `HTTP/2 200` | `text/html; charset=utf-8` | `83,964` bytes | Exact byte match to [`../visualizer/index.html`](../visualizer/index.html) (`83,964` bytes; `etag: "a820c82892bfbc1baebdfc2a18eb0de4"`) |
| `https://res-nova-atlas.vercel.app/observatory/claims.json` | `HTTP/2 200` | `application/json` | `45,546` bytes | Exact byte match to [`../visualizer/claims.json`](../visualizer/claims.json) (`45,546` bytes) |

### 4.2 GitHub Combined Status & Workflow Check Runs on `main` (`7b65744b`)

| Check / Workflow | Workflow File | Run / Status ID | Conclusion |
| :--- | :--- | :--- | :--- |
| **GitHub Combined Commit Status (`Vercel`)** | [`../research-hub/vercel.json`](../research-hub/vercel.json) | `60104200742` (`EnTgZQ5NiS2N1721EBr8G3qPCYTY`) | `success` (`Canceled by Ignored Build Step`) |
| **`verify` (`claim-hygiene` + `lean-gate`)** | [`../.github/workflows/verify.yml`](../.github/workflows/verify.yml) | Actions run `46141651088` | `success` |
| **`Deploy static content to Pages` (`build` → `deploy`)** | [`../.github/workflows/static.yml`](../.github/workflows/static.yml) | Actions run `46141651093` (two-job artifact race fix `d2f0c304` / `#274`) | `success` |
| **`Sync to Hugging Face Hub` (`sync`)** | [`../.github/workflows/sync-huggingface.yml`](../.github/workflows/sync-huggingface.yml) | Actions run `46141651065` | `success` |
| **CodeQL (`python`, `javascript-typescript`, `actions`)** | GitHub Code Scanning | Check runs on `7b65744b` | `success` |

## 5. Verification Commands

```bash
# Fast offline check (CI-safe: validates vercel.json, mount-observatory.mjs, visualizer/, workflows, and git ignoreCommand states)
python3 scripts/verify_ops_deployments_185.py --self-test

# Full live HTTP 200 smoke check against production Vercel endpoints
python3 scripts/verify_ops_deployments_185.py --live
```
