#!/usr/bin/env Rscript
# Build tools/features.csv: the closed list of user-facing ferx features the
# book must cover, generated ONLY from the pinned sources:
#   * the installed ferx R package (must be the ferx_r_sha in _variables.yml)
#   * ferx-core at ferx_core_sha (read with `git show`, never the working tree)
#
# Run locally after every pin bump; commit the CSV. tools/audit.R (which also
# runs in CI) checks the book against it. Chapter assignments live separately
# in tools/homes.csv so regenerating this file never loses them.
#
# Usage: Rscript tools/inventory.R [path/to/ferx-core]

args <- commandArgs(trailingOnly = TRUE)
core_dir <- if (length(args) >= 1) args[1] else "../ferx-core"

pin <- yaml::read_yaml("_variables.yml")
suppressMessages(library(ferx))
source("tools/pin-core.R")

# Resolve the checkout before any work: a missing one used to surface as a
# `git show` failure per file, deep into the run.
core_dir <- require_ferx_core(core_dir, pin$ferx_core_sha)
git_show <- function(path) git_show_at(core_dir, pin$ferx_core_sha, path)

rows <- list()
add <- function(kind, name, parent = "", detail = "") {
  rows[[length(rows) + 1]] <<- data.frame(kind = kind, name = name, parent = parent,
                                          detail = detail, stringsAsFactors = FALSE)
}

# ---- exports and their arguments --------------------------------------------
exports <- sort(getNamespaceExports("ferx"))
exports <- exports[!startsWith(exports, ".")]
for (fn in exports) {
  add("export", fn)
  f <- get(fn, envir = asNamespace("ferx"))
  if (is.function(f)) {
    for (a in setdiff(names(formals(f)), "...")) add("argument", a, parent = fn)
  }
}

# ---- S3 methods ---------------------------------------------------------------
s3 <- getNamespaceInfo("ferx", "S3methods")
for (i in seq_len(nrow(s3))) {
  add("s3method", paste0(s3[i, 1], ".", s3[i, 2]), parent = s3[i, 1], detail = s3[i, 2])
}

# ---- bundled examples and search configs -----------------------------------------
for (ex in ferx_example()) add("example", ex)
search_dir <- system.file("examples", "search", package = "ferx")
for (f in sort(list.files(search_dir, pattern = "\\.ferxsearch$"))) {
  add("searchfile", sub("\\.ferxsearch$", "", f))
}

# ---- ferx_fit(settings = ) keys: ferx-core apply_fit_option() match arms ----------
parser <- git_show("src/parser/model_parser.rs")
start <- grep("^pub fn apply_fit_option", parser)[1]
end <- start + which(parser[(start + 1):length(parser)] == "}")[1]
body <- parser[start:end]
arms <- grep('^        "[a-z0-9_]+"(\\s*\\|\\s*"[a-z0-9_]+")*\\s*=>', body, value = TRUE)
# Keys with a dedicated ferx_fit() argument are rejected inside settings by the
# ferx-r glue (src/rust/src/lib.rs RESERVED); they are covered as arguments.
reserved <- c("method", "covariance", "verbose", "bloq_method", "bloq", "threads",
              "sir", "gradient", "gradient_method")
for (arm in arms) {
  lhs <- sub("=>.*$", "", arm)
  keys <- regmatches(lhs, gregexpr('"[a-z0-9_]+"', lhs))[[1]]
  keys <- gsub('"', "", keys)
  if (any(keys %in% reserved)) next
  add("setting", keys[1], parent = "ferx_fit",
      detail = if (length(keys) > 1) paste("aliases:", paste(keys[-1], collapse = " ")) else "")
}

# ---- DSL blocks: BLOCK_REGISTRY ----------------------------------------------------
reg_start <- grep("^const BLOCK_REGISTRY", parser)[1]
reg_end <- reg_start + which(parser[(reg_start + 1):length(parser)] == "];")[1]
for (line in parser[reg_start:reg_end]) {
  m <- regmatches(line, regexec('\\("([a-z_]+)", BlockForm::[A-Za-z]+, (None|Some\\("([a-z]+)"\\))\\)', line))[[1]]
  if (length(m)) add("dsl_block", m[2], detail = if (nzchar(m[4])) paste("feature:", m[4]) else "")
}

# ---- reserved data columns: DATA_BLOCK_ROLES -------------------------------------
roles_start <- grep("^const DATA_BLOCK_ROLES", parser)[1]
roles_txt <- paste(parser[roles_start:(roles_start + 4)], collapse = " ")
roles_txt <- sub("\\];.*$", "", roles_txt)
for (r in gsub('"', "", regmatches(roles_txt, gregexpr('"[a-z0-9_]+"', roles_txt))[[1]])) {
  add("data_column", toupper(r))
}

# ---- fit warning categories: WarningCode::as_str() tokens --------------------------
# The `category` column of ferx_get_warnings(fit, as_df = TRUE); a stable public
# token per ferx-core docs/warnings.qmd.
types_rs <- git_show("src/types.rs")
for (line in grep('^\\s+WarningCode::[A-Za-z]+ => "[a-z_]+",', types_rs, value = TRUE)) {
  add("warning_code", sub('^.*=> "([a-z_]+)".*$', "\\1", line))
}

# ---- fit object slots: names() of real fits on the pinned build --------------------
# A slot that is NULL on a fit drops out of names(), so one fit misses slots that
# only some fits fill. The union adds a VI fit (`vi`) of a model whose data
# carries numeric covariates (`eta_cov`), and a SIR run (below). VI is set in a
# copy's [fit_options]
# rather than with `method = "vi"`, which ferx-r 0.4.0 rejects, so the same code
# also builds tools/features-release.csv at the release.
ex <- ferx_example("warfarin")
fit <- suppressMessages(ferx_fit(ex$model, ex$data, verbose = FALSE))
base <- ferx_example("two_cpt_oral_base")
vi_model <- file.path(tempfile("inventory-vi-"), "two_cpt_oral_base_vi.ferx")
dir.create(dirname(vi_model))
vi_lines <- sub("^  method     = focei", "  method     = vi", readLines(base$model))
stopifnot("two_cpt_oral_base [fit_options] no longer has `  method     = focei`" =
            sum(vi_lines != readLines(base$model)) == 1)
writeLines(vi_lines, vi_model)
fit_vi <- suppressWarnings(suppressMessages(ferx_fit(vi_model, base$data, verbose = FALSE)))
stopifnot("the [fit_options] copy did not run a VI fit" = identical(fit_vi$method, "VI"))
# SIR slots (`sir_ess`, `sir_ci_*`, and the kept resamples) exist only after SIR;
# `sir_ci_kappa` only on a model with kappas, hence warfarin_iov.
iov <- ferx_example("warfarin_iov")
fit_iov <- suppressWarnings(suppressMessages(
  ferx_fit(iov$model, iov$data, covariance = TRUE, verbose = FALSE)))
fit_sir <- suppressWarnings(suppressMessages(
  ferx_sir(fit_iov, sir_samples = 300, sir_resamples = 100, sir_keep_samples = TRUE)))
stopifnot("ferx_sir() returned no sir_ess" = !is.null(fit_sir$sir_ess),
          "ferx_sir() kept no resamples" = length(fit_sir$sir_resamples) > 0)
for (s in Reduce(union, list(names(fit), names(fit_vi), names(fit_sir)))) {
  add("fit_slot", s, parent = "ferx_fit")
}

features <- do.call(rbind, rows)
features <- features[!duplicated(features[c("kind", "name", "parent")]), ]
write_csv_atomic(features, "tools/features.csv")
# The pin this inventory was taken at; tools/audit.R refuses to grade the book
# against a features.csv generated at a different one.
write_pin_stamp(pin)

counts <- table(features$kind)
message("ferx ", as.character(packageVersion("ferx")), " / ferx-core ", pin$ferx_core_sha_short)
print(counts)
