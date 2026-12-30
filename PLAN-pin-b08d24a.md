# Update plan: pin ferx-r `1881dec` → `b08d24a` (ferx-core `c92fa891` → `805fae4b`)

Written 2026-12-04, from measurement only. Branch `chore/pin-b08d24a` (worktree
`.claude/worktrees/pin-b08d24a`), off `origin/main` `157a855`.

Sources:
- ferx-r `b08d24a` installed (`RemoteSha` recorded, version 0.4.0.9000); its
  `Cargo.lock` locks ferx-core/ferx-tools/ferx-search at `805fae4b`.
- ferx-r `changelog.d/` fragments `1881dec..b08d24a` (11 commits) and the 72 ferx-core
  fragments added in `c92fa891..805fae4b` (331 commits).
- `inventory.R`, `assign-homes.R`, `settings-docs.R`, `smoke-examples.R` and
  `make-reference.R` under `en_US.UTF-8`, then `audit.R --strict`.
- Every chapter rendered from an empty cache with `-M error:true` and a local-only
  knitr hook that forces `include: true` on every chunk, so a failing hidden
  `check-*` chunk is listed rather than stopping the render at the first one. The hook
  is reverted and not part of the diff.
- A clean render of `origin/main` at `1881dec` (installed into a separate library) on the
  same machine, and a word-level diff of the rendered text of every chapter against the
  new pin. This separates pin changes from Linux/macOS noise. Cross-reference text,
  temp paths and timings are normalised away.

There is no new ferx-r release: `v0.4.0` is still the latest, so `ferx_r_release` stays
`0.4.0`.

## 0. Measured state at `b08d24a`

### Inventory: 6 rows added, 0 removed

| Row | Home | Note |
|---|---|---|
| argument `idv` of `ferx_vpc()` | 08 (set by hand) | #828 |
| argument `match` of `ferx_calc_npde()` | 07 | #822 |
| setting `npde_match` | 07 | core #3388 |
| warning category `lower_optimum_probe` | 06 (set by hand) | core #3366 |
| fit slots `theta_lower`, `sigma_log_scale` | 26 | core #3236; reference only |

`settings-docs.csv`: the `maxiter` description now reads "Outer budget: objective
evaluations on the NLopt optimizers, iterations on `trust_region` / `gn`" (core #1430);
it no longer says that `maxiter = 0` is evaluation only. ch07 shows that with code, so
nothing is lost.

`audit.R --strict`: every hard check passes. 4 problems: the 4 uncovered rows (`idv`,
`match`, `npde_match`, `lower_optimum_probe`) and 3 missing version callouts (06, 07 ×2).

### Bundled examples
76/76 run (smoke). OFVs unchanged to 4 decimals. `dtmm_2state` drops from 2 warnings to 1
(`W_DEGENERATE_CL_V` gone, core #3342).

### Render from an empty cache: 25 of 27 files pass, 2 checks fail

| Chapter | Failing chunk | Measured cause |
|---|---|---|
| 15 | `check-absorption-comparison`: `max(rse_pct) > 1000` on `biphasic_igd_absorption` | **Not a pin change.** That render ran while a Rust build loaded the machine, and the fit ended unregularised (condition number about 4 × 10^5). 25 reruns, the clean render and the final full render all give the regularised fit (4.2 × 10^10, RSEs up to 40 000 %), as at `1881dec`. ch15 is unchanged. |
| 21 | `check-markov-at-this-build`: no `W_DEGENERATE_CL_V` | fixed by core #3342 (PK-free models no longer read as `CL = V = 0`). Simulation and `sdtab` rows are still missing: the rest of the check passes. |

### Passes the render but is now false or stale (no check guards it)

- **ch08:86** "`ferx_vpc()` blanks each `CENS = 1` observation". At the pin it codes it as
  a value past the limit (#825); with vpc 1.2.4 (the CRAN version, which CI installs)
  vpc then blanks it itself, so `vpcdb$obs$dv` is still `NA` and `check-vpc-bloq`
  passes on the wrong reason. **ch08:109** "a pcVPC with a limit is refused, since vpc
  1.2.4 fails on it" is still true at vpc 1.2.4, but the rule is now "vpc older than
  1.2.9" (#825); the prose should say so.
- **ch14:143, 214** Form B `obs_scale` is "evaluated once per subject, so `TIME` there is
  rejected". Core #3248 evaluates it per observation; `TIME` is still rejected, but the
  message now says why differently ("an `obs_scale` expression has no `TIME` of its own
  ... put the time dependence in an individual parameter the scale reads").
- **ch16:690–704** `omega_structure` example: a log-normal × additive `block_omega` no
  longer warns (core #3256/#809 reports it with a formula). The chunk prints
  `<0 rows>`. A new trigger is needed (a pair with a `logit`/`custom` type, per #3256).
- **ch17:285** "The `omega_structure` warnings concern the reported parameter
  correlations": the FREM SAEM fit no longer carries any.
- **ch21:415** pitfall "`print()` on a binary fit summarises the model with labels meant
  for concentration models": fixed by #817 (ferx-r #790). Measured: binary, count and
  CTMM fits print `Structural: none (binary_model)` etc., no Residual/SIGMA section, `Obs`
  counts scored records.
- **ch21:371–375** at-this-build callout: drop the `W_DEGENERATE_CL_V` sentence and its
  part of the chunk/check. Keep the rest: `E_CTMM_UNSUPPORTED` and empty `sdtab` still
  hold; core #820, #3230 (part 2) and #3319 are open.

### Output that moved but whose prose still holds (inline R or checked)

- ch09: strictness gate excludes more candidates (core #1557, new `max_rse_pct`
  `[strictness]` key, default 1000 %): covsearch 1 → 3 excluded, modelsearch 2 → 3; GA and
  `ferx_globalsearch()` OFVs about 12 units lower (−799.5 → −811.5) and the top-5 order
  changed. Prose is inline R; all checks pass.
- ch10: SIR intervals moved slightly (type-7 percentiles, core #1864/ferx-r #790-2).
- ch13: `fit.json` and `covtab.csv` larger (covtab `USED` column, core #3369; `.fitrx`
  `format_version` "3").
- ch25: the unscaled/scaled network fits moved (OFV gap 485 → 614, AIC −1366 → −1496);
  inline R and checks hold.
- Error messages from a model file now start with "error parsing the model file
  <path>:" (core #1807), so chunks in 04, 14, 15, 16 and 24 print a temp path. No prose
  quotes the old start.
- ch03: `W_FILTER_COLUMN_ABSENT` wording (core #1492); no prose quotes it.

### At-this-build callouts re-checked

| Callout | Status at pin |
|---|---|
| ch21 Markov (core #820, #3230, #3319) | partly fixed: `W_DEGENERATE_CL_V` gone; simulation, prediction and `sdtab` rows still missing; all three issues open. Trim the callout, keep it. |
| ch06 `imp_seed` "ignored" warning | still raised, and the readout still uses the seed (`check-saem-imp-seed` passes). Keep. |
| ch25:553 DCM may be far from optimum (core #1561, closed) | not asked for; the check around it passes. Re-test is out of scope here. |

### Changes since 1881dec checked and with no book impact
#812 (loaded fit warnings), #813 (SIGMA rows from core formatter: no printed SIGMA row in
the book changed), #815 (sdtab order), #811/#816 (docs). #814 `OFV (Laplace)` label: no
chapter prints an estimating IMP/IMPMAP fit.

## 1. Edits (one PR, `chore/pin-b08d24a`): done 2026-12-04

All steps below are done except step 2 (no change, see the ch15 row above) and the review rounds. ch19 does not close #72: ch02's hand-built VPC and ch21 `vpc_cat()` remain.

The diff is small, so one PR rather than an integration branch.

1. **Pin files** (done, uncommitted): `_variables.yml`, `FERX_R_SHA`, regenerated
   `features.csv`/`-pin.yml`, `homes.csv` (`idv` → 08, `lower_optimum_probe` → 06),
   `settings-docs.csv`, `example-status.csv`, `26-reference.qmd`.
2. **ch15:** rewrite the biphasic sentence for what the fit reports now (confirm the
   cause by a run first); update `check-absorption-comparison`.
3. **ch21:** trim the at-this-build callout and its check; replace the `print()`
   pitfall with what `print()` shows now (check on the printed `Structural:` line). A
   "Changed after ferx-r 0.4.0" callout, since 0.4.0 prints `1-cpt IV`.
4. **ch08:** censored VPC prose: coded past the limit, not blanked; pcVPC refusal tied to
   vpc < 1.2.9; check rewritten on ferx's own coding. New `idv =` section (a TAD VPC on a
   multiple-dose example, with the `ferx_vpc_idv_dropped` warning if one fires); add
   `idv` to the existing "Needs ferx-r newer than" callout and the argument table. A
   "Changed after" callout for the censoring code (0.4.0 has no `ferx_vpc()`, so possibly
   not needed: decide when writing).
5. **ch07:** `ferx_calc_npde(match = )` and `npde_match`: what they do, a run, and the
   version callout. Its use case is adaptively dosed data, which ch07 has none of; show
   the argument on the chapter's fit and link ch23, without claiming an effect there
   unless measured.
6. **ch06:** `lower_optimum_probe`: find a fit that converges with an Ω correlation at
   |ρ| ≥ 0.99 (a `block_omega` on a bundled model) and show `W_LOWER_OPTIMUM_FOUND` or
   `_NOT_FOUND`; version callout. Optional: one sentence and check that an estimating
   `imp` fit's `ofv` is its final Laplace pass, as `print()` now says (#814), with a
   "Changed after" callout.
7. **ch14:** Form B `obs_scale` is per observation (core #3248); table row and line 214;
   "Changed after" callout, since 0.4.0 evaluated it once per subject.
8. **ch16/ch17:** new `omega_structure` trigger in ch16; ch17 sentence follows the
   FREM fit's actual warnings.
9. **ch13:** "Changed after 0.4.0" callout: bundles from earlier builds are refused
   (`format_version` 3), and covtab gains `USED`.
10. **ch19 (issue #72):** a censored VPC with `ferx_vpc(lloq = )` on the chapter's M3
    fit, with a check that the observed percentiles count the censored rows.
11. **Close:** `audit.R --strict` green; render every chapter from an empty cache; PLAN.md
    pin-bump entry and Step 7 update (ferx-r #790 fixed; ch21 `W_DEGENERATE_CL_V` fixed by
    core #3342); one full review round and one verify-only round with independent agents.
