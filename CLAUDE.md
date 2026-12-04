# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with this repository.

## What this is

ferx-book is the Quarto book for the ferx R package: a fully runnable tutorial on using ferx-r in an R modeling analysis, organised as a workflow (data → model → estimate → evaluate → simulate → report), followed by scenario chapters and a generated reference index. Technical detail (DSL grammar, estimator math, every option) lives in the [ferx-core docs](https://ferx-nlme.org/ferx-core/) and is linked, not copied.

`PLAN.md` records the design, ground rules, decisions and upstream findings of the v2 rebuild. Read it before larger changes.

## Ground rules

1. **One pinned ferx-r build.** Every chunk runs against the ferx-r commit in `_variables.yml` (`ferx_r_sha`), which CI installs (`FERX_R_SHA` in `.github/workflows/render.yml`) and chapter 01 tells readers to install. `tools/audit.R` checks the two match.
2. **Every ferx call is real.** Only exports, arguments, settings keys and `ferx_example()` names present in the pinned build. Variants are built by code from bundled models and data (copies in a temp dir) and actually run.
3. **Every chunk runs.** `eval: false` needs `#| eval-reason:` and is allowed only for `ferx_xpose()` and the interactive-only job handles of `ferx_fit_async()`.
4. **No hand-written output.** Never write `#>` lines or invent numbers. Numbers in prose are inline R. Output tables of options come from generated files (`book_settings_table()`, in an `echo: false` chunk), not typed defaults. A claim the prose makes about output (a direction, a ranking, "converges", "recovers") is backed by a `stopifnot()` in a following `#| include: false` chunk labelled `check-<label>`, so the render stops when a new pin makes it false. Checks a reader would also write, such as that an edit to a model copy landed, stay in the visible chunk.
5. **Report behaviour as it is.** Non-convergence, collapsed variances, warnings and bugs at the pinned build are shown, not tuned away. A bug gets an "at this build" callout and an entry in `PLAN.md` Step 7.
6. **Analogies, not claims.** Another NLME engine may be named in an analogy that shows a reader what a ferx example or feature corresponds to (for example, what a block is the equivalent of). Never name one in a comparison that says ferx is better, faster or improved. The audit flags such a name only when its line also uses comparative wording; whether a sentence is an analogy or a claim is for review to judge.
7. **Self-contained chapters.** No object from another chapter. Link, don't copy: end each chapter with a Reference callout (`?fn` + ferx-core page).
8. **Reader code runs as shown.** A reader copying the visible chunks into a fresh R session gets the same output. Each chapter loads ferx, dplyr and ggplot2 in a visible `packages` chunk under "The data"; `_common.R` attaches no package, so a chunk that needs one the chapter never loads fails the render. Files a chapter writes go to a directory under `tempdir()` created in visible code. Book helpers (`book_*()`) appear only in hidden chunks, and `_common.R` sets no option that changes printed output.

## Repository layout

```
chapters/            # 01–26, one .qmd per chapter; _common.R is sourced by every chapter
index.qmd            # preface
_quarto.yml          # book structure (parts and chapters)
_variables.yml       # pinned ferx-r / ferx-core commits
tools/
  inventory.R        # builds features.csv from the installed package + ferx-core at the pin
  features.csv       # every export, argument, S3 method, setting, DSL block, data column,
                     # example, search file, warning category and fit slot
  homes.csv          # the chapter that must cover each features.csv row
  assign-homes.R     # rule-based homes for new rows (keeps existing homes)
  audit.R            # hard checks + coverage of features.csv in the home chapters
  settings-docs.R    # builds settings-docs.csv (values/defaults/descriptions of settings)
  make-reference.R   # generates chapters/26-reference.qmd (do not edit that file by hand)
  smoke-examples.R   # runs every bundled example (example-status.csv)
PLAN.md              # design, decisions, progress, upstream findings
```

## Chapters

| Part | Chapter | Covers |
|---|---|---|
| Getting started | 01 installation, 02 complete analysis | pinned install; warfarin tour |
| Analysis workflow | 03 data | `ferx_get_columns()`, `ferx_apply_selection()`, `[data]`, `[data_selection]` |
| | 04 model files | `ferx_model*()` helpers, templates, validation |
| | 05 first fit | `ferx_inits_from_nca()`, `ferx_check_init()`, fit accessors, warnings |
| | 06 estimation methods | all methods incl. VI via `[fit_options]`, settings, traces, run logs, async |
| | 07 diagnostics, 08 VPC | GOF, eta diagnostics, NPDE; `ferx_simulate()` VPC |
| | 09 model selection | LRT/BIC, covsearch, modelsearch, ruvsearch, iivsearch, iovsearch, `ferx_globalsearch()`, `ferx_amd()`/`ferx_amd_plan()`, search configs |
| | 10 uncertainty | covariance, SIR, bootstrap, Bayes |
| | 11 simulation, 12 tables/figures, 13 reproducibility | designs, `[derived]`/`[output]`, `.fitrx` |
| Scenarios | 14 structural models | analytical vs ODE, `[scaling]`, `[derived]` states |
| | 15 absorption, 16 variability | absorption kernels, bioavailability; omega/sigma/IOV, error models |
| | 17 covariates | screens, allometry, `[covariate_model]`, FREM |
| | 18 dosing, 19 censoring | ADDL/SS/infusions, exposure metrics; M3 BLOQ |
| | 20 PK/PD, 21 binary, 22 TTE | multi-endpoint, compartment-free; `[binary_model]`; `[event_model]` |
| | 23 adaptive dosing | `ferx_simulate_adaptive()` |
| | 24 MBMA | `ferx_mbma_data()`, `weight =` on the error model and on a kappa, theta level blocks, `fit$theta_levels`, `ferx_contrast_vpc()` |
| | 25 experimental | SDE, `[covariate_nn]`, parameter priors (inline `prior()`, `[priors]`) |
| Reference | 26 index | generated by `tools/make-reference.R` |

Which chapter covers which feature row is in `tools/homes.csv`.

## Checks

```sh
Rscript tools/audit.R --strict                 # hard checks + full coverage (CI runs this)
Rscript tools/audit.R --chapter=15-absorption  # uncovered rows of one chapter
```

Hard checks: pin match, `ferx_*` calls exist, `ferx_example()` names exist, `eval: false` has a reason, no `#>` lines in sources, no retired site links, no other NLME engine named next to comparative wording, reader code self-sufficient (rule 8: a visible `packages` chunk in every chapter from 02 except the reference, no `book_*()` helper or render-check comment in a visible chunk, no package attached by `_common.R`), version callouts for rows newer than the release ("Versions"). Coverage rules: exports `name(`, arguments `` `arg` `` or `arg =` with the function named, settings `` `key` ``/`key =`/`"key"`, DSL blocks `[block]`, warning categories `` `category` ``, examples `ferx_example("name")`. HTML comments never count. Statement modifiers (`weight =`, `iiv_on_ruv`, `contrast =`, `FIX`, the `(sd)` tag, `prior()`) have no rows: ferx-core keeps no registry of them, so the inventory cannot read them from the pin and their coverage is not enforced (PLAN.md §6). Cover a new one by hand.

## Rendering

- Render a chapter from an **empty cache**: `rm -rf chapters/<ch>_cache chapters/<ch>_files && quarto render chapters/<ch>.qmd`. Knitr does not replay side effects, so a partially cached chapter can fail (e.g. a temp dir created in a cached chunk).
- Local renders need a UTF-8 locale (`_environment.local` sets `LANG`); `_common.R` also forces one.
- `cache.extra` is the pinned SHA, so a pin bump invalidates all caches. CI renders without a cache.
- Never call `ferx_model_set_section()` or any file-writing helper on a `ferx_example()` path: that edits the installed package. Copy it to the chapter's directory under `tempdir()` first. For the same reason, give `ferx_model_to_frem()` an `output_dir` under `tempdir()`.
- A single-chapter render warns about cross-references to other chapters; a full `quarto render` resolves them.
- **Never run two renders in the same working tree at once.** A full `quarto render` moves each rendered page into `_book/` at the end; a concurrent single-chapter render replaces that page first, and the full render dies with `NotFound: ... rename '.../chapters/<ch>.html' -> '_book/chapters/<ch>.html'` after executing every chunk. Wait for one to finish, or render in a second worktree.

## Versions

Readers may have the last ferx-r release rather than the pin. `_variables.yml` names it (`ferx_r_release`), and `tools/features-release.csv` is the inventory `tools/inventory.R` wrote at that release's commit (stamped in `tools/features-release-pin.yml`; the audit checks the tag `v<release>` resolves to it).

- A feature row missing from the release inventory is newer than the release. Its home chapter names it in a callout titled `## Needs ferx-r newer than {{< var ferx_r_release >}}` (`callout-important`). So does every other chapter whose visible code calls a newer export (ch02 and ch19 run `ferx_vpc()`, whose home is ch08). The audit enforces both, and fails a chapter that keeps such a callout with nothing newer in it. The reference lists the rows under "Newer than ferx-r ..." (`#sec-reference-newer`).
- Behaviour that changed after the release without a new name (a default, a result, a warning) gets a `## Changed after ferx-r {{< var ferx_r_release >}}` callout (`callout-note`) where the book relies on it. These are not machine-checked: write them from ferx-r NEWS and a run of both builds, never from memory.
- Chapter 01 (`#sec-versions`) lists the chapters with each kind of callout, read from the sources at render time.
- **When the pin becomes a release:** set `ferx_r_tag` and `ferx_r_release` to it, copy `tools/features.csv` and `tools/features-pin.yml` to `tools/features-release.csv` and `tools/features-release-pin.yml` (add `release:`), then remove every version callout; the audit lists the stale ones.

## Bumping the pin

1. Install the new ferx-r commit (`git archive origin/main` of `../ferx-r`, then `R CMD INSTALL`), and update `_variables.yml` and `FERX_R_SHA` in the workflow. Set `ferx_r_tag` to the release tag if the pin is one, or delete it and its sentence in chapter 01 if not; the audit checks that the tag resolves to `ferx_r_sha`. Append `RemoteSha: <sha>` to the archived `DESCRIPTION` before installing, so the audit can check the installed build. See "Versions" for what a pin past the release needs.
2. `Rscript tools/inventory.R`, `Rscript tools/assign-homes.R`, `Rscript tools/settings-docs.R`, `Rscript tools/smoke-examples.R`. Run them under `LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8`, like `make-reference.R`: in the C locale the CSVs sort `_` differently and every example row moves, burying real changes in a reordering diff. `inventory.R` also writes `tools/features-pin.yml`, the pin `features.csv` was generated at; commit it with the CSV, or the audit refuses to run.
3. `LANG=en_US.UTF-8 Rscript tools/make-reference.R`.
4. `Rscript tools/audit.R --strict`; give new rows a home and cover them, and name rows newer than the release in a version callout ("Versions").
5. Render every chapter from an empty cache and re-read prose that quotes results. Remove "at this build" callouts whose issue is fixed (see `PLAN.md` Step 7).

## Sibling repositories

- `../ferx-r`: the R package (API, bundled examples in `inst/examples/`, roxygen). The local checkout may be on a feature branch; install the pin from `origin/main`, never from the working tree.
- **The tools resolve `../ferx-core` relative to the working directory**, so from a git worktree that is `<book>/.claude/worktrees/ferx-core`, which does not exist. Link it once, from the book root: `ln -s ../../../ferx-core .claude/worktrees/ferx-core` (or pass the path: `Rscript tools/inventory.R /path/to/ferx-core`). Reads are `git show <ferx_core_sha>:<path>`, so the link's branch and working tree never affect the result.
- Without it, `inventory.R`, `settings-docs.R` and `make-reference.R` now **stop** with that recipe rather than producing partial output, and `audit.R` fails on a missing or stale `tools/features-pin.yml` rather than grading the book against an old `features.csv`. Both used to be silent: a worktree run once rewrote `tools/settings-docs.csv` with all 95 ferx-core descriptions blank, and the audit then printed `AUDIT OK`.
- `../ferx-core`: the Rust engine and its docs. Read docs at the pinned commit with `git show <ferx_core_sha>:docs/...`; the published docs may be ahead of the pin.

## Pull requests

Read `.github/PULL_REQUEST_TEMPLATE.md` and fill every section before `gh pr create`. The repository owner merges PRs.
