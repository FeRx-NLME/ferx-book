# Update plan: pin ferx-r `16614e2` → `1881dec` (ferx-core `a959f4b6` → `c92fa891`)

Revised 2026-11-30. The first draft compared against a stale local `main` (`df7ffa7`).
The book's `origin/main` is already pinned to ferx-r `16614e2` / ferx-core `a959f4b6`
(PRs #65 and #70), so this revision measures everything from there. Items that
`origin/main` already covers are left out: `fit$status`/STATUS line, `held_at_bound`,
Durbin-Watson by occasion, `RAYON_NUM_THREADS`, `gn_lambda`, mixture override rows,
`ferx_vpc_tte()`, the Docker section in ch01.

Sources: ferx-r `changelog.d/` fragments added between `16614e2` and `1881dec` (60
commits), `tools/inventory.R`/`assign-homes.R`/`settings-docs.R`/`smoke-examples.R`/
`make-reference.R` at `1881dec` (installed, RemoteSha recorded), `tools/audit.R --strict`,
and a render of every chapter from an empty cache on branch `chore/pin-1881dec`.
Anything marked "predicted" is not measured yet.

## 0. Measured state at `1881dec`

### Pin
- ferx-r `1881dec` (2026-11-30) is ferx-r `main`. It includes #810, which bundles six
  examples. It locks ferx-core/ferx-tools/ferx-search at `c92fa891` (ferx-core 0.5.0).
- ferx-core `main` is further ahead (`3e3c1be7` at writing, 2026-11-30). No ferx-r build uses that yet, so the
  book cannot.
- There is no new ferx-r release: `v0.4.0` is the latest, so `ferx_r_release` stays
  `0.4.0`, and every new row needs a "Needs ferx-r newer than 0.4.0" callout.

### Inventory: 82 rows added, 0 removed
- **Exports:** `ferx_vpc` (home 08); `ferx_vpc_cif`, `ferx_vpc_kmmc` (home 22).
- **S3 methods:** `print`/`plot` for `ferx_vpc_cif`, `_kmmc`, `_rtte` (22);
  `$<-`, `[<-`, `[[<-` for `ferx_fit` (13).
- **Examples:** `count_poisson`, `count_negbin`, `ctmm_2state`, `dtmm_2state` (21);
  `rtte_exponential`, `rtte_weibull_reset` (22).
- **DSL blocks:** `[count_model]` (21), `[eta_shape]` (25).
- **Settings:** `saem_ofv`, `saem_ofv_samples`, `saem_ofv_nodes`,
  `saem_ofv_pilot_samples`, `imp_adapt_samples`, `mstep_optimizer`, `inner_kick` (06);
  `ode_ofv_check` (14).
- **Fit slots:** `starts`, `saem_objective`, `mstep_optimizer_used` (06).
- **Arguments (51):**
  - `ferx_vpc()`: `fit`, `n_sim`, `seed`, `cmt`, `stratify`, `pred_corr`, `lloq`,
    `uloq`, `horizon` (08).
  - `ferx_vpc_cif()`/`ferx_vpc_kmmc()`, plus `max_order` and `selection` on
    `ferx_vpc_tte()` and `selection` on `ferx_predict_survival()` (22).
  - `ferx_simulate_adaptive()`: `uncertainty`, `n_reps`, `decompose`, `reference`,
    `arm_labels`, `summary_probs`, `summary_thresholds` (23).
  - `selection` on `ferx_simulate()`, `ferx_predict()` and
    `ferx_simulate_with_uncertainty()`; `horizon` on `ferx_simulate_with_uncertainty()`
    (11).
- Homes were set by hand on the branch. `audit.R --strict` passes every hard check. Its
  81 problems are the 82 new rows, which need coverage and version callouts.

### Bundled examples
76/76 run (smoke). Three OFVs moved compared with the smoke at the old pin:
`per_route_lag_absorption` −733.35 → −514.28 (warnings 1 → 2), and `warfarin_saem` and
`warfarin_iov_saem`. The SAEM moves come from SAEM now reporting its own objective
(SAEMOBJ, #757). The lag example's move is characterised, not explained (the engine change that moved the default fit's path is not identified): the model is multimodal on its own (mis-specified)
data, and from the model file's start the default fit now stops at another converged
optimum. `settings = list(n_starts = 8L)` at `1881dec` finds three converged optima,
−514.28 (starts 0 and 7), −733.34 (starts 1, 3–6) and −985.94 (start 2, `TVKA1` on its
lower bound 0.05). No chapter quotes this fit on its own data (ch15 fits the model to the
shared data), so nothing in the book changes; not filed upstream (a local optimum on a
mis-specified demo is not an isolated defect).

### Render from an empty cache: 20 of 27 files pass; 7 chapters fail
Rerun with errors allowed so every failing check is listed, not only the first:

| Chapter | Failing chunk | What changed upstream (cause to confirm) |
|---|---|---|
| 06 | `check-saem-mstep`: `all(abs(is_gaps) < 2 * mc)` | SAEM objective (#757) and the M-step that now solves to its tolerance (#758) moved the SAEM/IMP numbers |
| 06 | `check-init-not-representable`: `!fit_tiny$converged` | that fit now converges: a fit's own estimate on a log-packed bound is accepted as a start (#806 engine note), or the optimizer changes in #777 |
| 14 | `check-ode-rhs-route`: `W_ODE_RHS_INTERPRETED` no longer raised | `sqrt` in `[odes]` compiles to native code / derivative plan changes (#753, #777) |
| 15 | `per-route-lag-ss` (visible chunk): the fit no longer errors | SS dosing into a lagged route is supported; `E_ABSORPTION_SS_LAG` is retired (#757). The prose before it says "refused" |
| 16 | `check-fixed-row`: no `ETA_KA` row | `omega ~ 0 FIX` is removed from the model (#777, `W_ZERO_FIX_ETA_DROPPED`) |
| 20 | `check-pkpd-sim-fd`: `all(fd_gap > 1)` | gradient route changes in the engine (#757 "fits take half the instructions", #777) |
| 23 | `check-tdm-known` | decisions are records (#753), or `ID` is now text (#786) |
| 24 | `check-profile-covariance`, `check-covariance`: no "rank-deficient" warning | the singular-`S` message now names the cause (#777, core #1780) |
| 24 | `check-responder-profile`: profiled fit no longer slower | speed-ups (#753, #777) |

### Statements that pass the render but are now false (no check guards them)
- ch08:19: "ferx ... has no VPC plotting function". `ferx_vpc()` exists.
- ch18:284: steady state with a lag or `zero_order()` "rejected". Now supported.
- ch21:16: "count endpoints are planned, not available". `[count_model]` fits, and
  examples are bundled.
- ch21:247: `[markov_model]` "listed in the reference" only. It fits from R, and
  `ctmm_2state`/`dtmm_2state` are bundled.
- ch06:875: the ELBO "is not part of the R fit object at this build". `fit$vi` exists
  (#749).
- ch23: `PCT_TIME_IN_WINDOW` (7 uses) is deprecated. It still works "for this release
  only"; use `PCT_READINGS_IN_WINDOW`. Metrics are now scored on the latent value (#761).

### Other changelog items since `16614e2` to check while editing (predicted impact)
- Fits are read-only, and user fields are saved in `.fitrx` (#713): ch13.
- `ID` columns are character (#786). No join failed in the render. Re-read the output in
  ch07, 11, 14, 21, 22, 23 and 25 for ordering (`"10"` before `"2"`).
- `ferx_calc_npde()` on binary and TTE fits; `EPRED`/`PWRES`/`EWRES` (#708, #748, #754):
  ch07, ch21, ch22.
- `ferx_apply_selection(model = )` applies `[data_selection]` (#794): ch03.
- `[initial_values]` is now a warning (#753): ch04.
- Endpoint and missing-`DV` rows are PK records (#777): ch20, ch22 numbers.
- `[derived]` reads give `NaN` on closed-form transit/IG twins (#777): ch14, ch15.
- ODE OFV settlement check, `W_ODE_OFV_NOT_SETTLED` (#761): any ODE chapter's warnings.
- ch25:504 "at this build" (core #1561, closed 2026-10-30): re-test.

## 1. Licenses
Settled in PR #74 (open, CI green, awaiting review): text CC BY 4.0, code and brand files
MIT, no trademark grant.

For the chapters at the new pin: ferx-core 0.5.0 makes ferx-search
LGPL-3.0-or-later, and the package links NLopt (LGPL-2.1-or-later). The installed
package now ships `system.file("COPYRIGHTS", package = "ferx")`. Once #74 is merged, the
preface's "builds newer than the pinned build" sentence becomes "the pinned build", and
ch01 states the split. ch09 gets one sentence that the search tools are the LGPL part.

## 2. Steps

The strict audit cannot pass until the new rows are covered. So: an integration branch
`book/pin-1881dec`, one PR per step into it, and one merge into `main` when the render and
`audit.R --strict` are green. This is the pattern `book/v2-workflow` used; owner to
confirm.

1. **Pin PR** (#75, branch `chore/pin-1881dec`): `_variables.yml`,
   `FERX_R_SHA`, `vpc` in the CI install list, regenerated `features.csv`/`-pin.yml`,
   `homes.csv`, `settings-docs.csv`, `example-status.csv`, `26-reference.qmd`, and
   `block_pages` entries for `count_model`/`eta_shape` in `tools/make-reference.R`.
2. **Fix the 7 failing chapters** (done in PR into `book/pin-1881dec`, branch `fix/pin-1881dec-checks`; also fixed ch18:284 and the ch23 metric rename from step 3) (06, 14, 15, 16, 20, 23, 24): confirm each cause by a
   run, then rewrite the prose and the check for the behaviour as it is now. Add a
   "Changed after ferx-r 0.4.0" callout where a reader on 0.4.0 sees the old behaviour.
   Explain the `per_route_lag_absorption` OFV move before ch15 quotes it.
3. **Fix the false statements** (done with step 5 on branch `fix/pin-1881dec-statements`; open: VI `fit$vi$eta_means` differs from `fit$ebe_etas` by about 1% relative although `print()` says the EBEs are the posterior means — investigate before claiming either way): ch06:875, ch08:19, ch18:284, ch21:16/247, ch23
   `PCT_READINGS_IN_WINDOW`.
4. **ch06 new rows:** `saem_ofv*`, `imp_adapt_samples`, `mstep_optimizer` +
   `mstep_optimizer_used`, `saem_objective`, `inner_kick`, `fit$starts`.
5. **ch08:** `ferx_vpc()` leads (`pred_corr`, `stratify`, `cmt`, `lloq`/`uloq`,
   `horizon`); the hand-built VPC stays as a short section (owner decision).
6. **ch11:** `selection = "fit"`, `horizon` with uncertainty, row order and joining per
   `SIM` (#808).
7. **ch13:** read-only fits and saved user fields.
8. **ch14:** `ode_ofv_check`.
9. **ch21 → "Binary, count and Markov endpoints"** (owner decision): `count_poisson`,
   `count_negbin`, `[count_model]`, `ctmm_2state`, `dtmm_2state`; NPDE on binary fits.
10. **ch22:** `ferx_vpc_kmmc()`, `ferx_vpc_cif()` (on `tte_competing_risks`), the RTTE VPC
    on `rtte_exponential`/`rtte_weibull_reset` (`max_order`, `print`/`plot` of
    `ferx_vpc_rtte`), TTE NPDE, `selection`.
11. **ch23** (one chapter, owner decision): `uncertainty`, `n_reps`, `decompose`,
    `reference = "fixed"` + `arm_labels`, `summary_rows`/`summary_bands`/
    `prediction_intervals` + `summary_probs`/`summary_thresholds`/`MC_SE`, `LATENT`/
    `REP`/`ARM`, `round_to`, `dose_knowledge`, `decision_covariates`.
12. **ch25:** `[eta_shape]` (experimental; inline `boxcox()` on a temp copy of a bundled
    model); re-test the line 504 callout.
13. **ch01/ch09/index:** license facts at the new pin (done on branch `content/pin-1881dec-licenses`: ch01 `#sec-licenses` with `check-licenses` and a "Changed after" callout; one ch09 sentence; the preface switches on its own once #74 merges).
14. **Close:** version callouts for all 82 rows, `audit.R --strict` green, full render,
    PLAN.md pin-bump entry and Step 7 updates, merge the integration branch into `main`.

## 3. Owner decisions (2026-11-30)
1. Book license: text CC BY 4.0, code and brand files MIT (PR #74).
2. ch23 stays one chapter.
3. Count and Markov endpoints extend ch21.
4. ch08: `ferx_vpc()` leads.
5. Pin to ferx-r `1881dec` now (replaces "wait for the core bump"). If ferx-r moves
   before the pin PR merges, retarget it.
6. Open: integration branch `book/pin-1881dec` (Step 2 intro).
