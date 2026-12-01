#!/usr/bin/env Rscript
# Build tools/settings-docs.csv: allowed values, default and a short description
# for every `settings` key in tools/features.csv. Sources, pinned:
#   1. ferx-core docs/model-file/fit-options.qmd at ferx_core_sha (the tables
#      `| key | values | default | description |`), read with `git show`;
#   2. for keys that page does not tabulate, the `settings` item of the
#      installed ferx_fit() Rd (description only).
# Chapters render options tables from this file with book_settings_table(), so
# no default or description is typed by hand. Sentences naming other NLME
# software are dropped (ferx-only rule).
#
# Usage: Rscript tools/settings-docs.R [path/to/ferx-core]

args <- commandArgs(trailingOnly = TRUE)
core_dir <- if (length(args) >= 1) args[1] else "../ferx-core"
pin <- yaml::read_yaml("_variables.yml")
suppressMessages(library(ferx))
source("tools/pin-core.R")

# Fatal, not a warning: reading no fit-options page used to leave every
# ferx-core-sourced description blank in a file this script then overwrote.
core_dir <- require_ferx_core(core_dir, pin$ferx_core_sha)
doc <- git_show_at(core_dir, pin$ferx_core_sha, "docs/model-file/fit-options.qmd")

# Split a markdown table row on `|`, ignoring pipes inside backticks.
split_row <- function(line) {
  chars <- strsplit(line, "")[[1]]
  cells <- character(); cur <- ""; in_code <- FALSE
  for (ch in chars) {
    if (ch == "`") in_code <- !in_code
    if (ch == "|" && !in_code) { cells <- c(cells, cur); cur <- "" } else cur <- paste0(cur, ch)
  }
  cells <- c(cells, cur)
  trimws(cells[-c(1, length(cells))])
}

banned <- "\\b(NONMEM|Monolix|nlmixr2?|PsN|Pumas|Pharmpy|pyDarwin|Phoenix)\\b"
clean_desc <- function(x) {
  # A parenthetical that is only a link, "([details](...))" or "(see [The reported OFV](...))",
  # points into the ferx-core page and would read as dangling text once the link is dropped (#84).
  # A link-only parenthetical whose text is a code span names something (a warning code), so it stays.
  x <- gsub("\\s*\\((see )?\\[[^]`]+\\]\\([^)]*\\)\\)", "", x)
  # The same pointers in other shapes (#84, review of #86): a sentence "See [x](y).", a clause
  # "— see [x](y)", and a "[details](y)" / "[why](y)" link beside other text in a parenthetical.
  x <- gsub("(^|(?<=[.!?]))\\s*See \\[[^]]+\\]\\([^)]*\\)\\.?", "", x, perl = TRUE)
  x <- gsub("\\s*[—-]+\\s*see \\[[^]]+\\]\\([^)]*\\)", "", x)
  x <- gsub("\\[(details|why|here)\\]\\([^)]*\\),?\\s*", "", x)
  x <- gsub("\\[([^]]+)\\]\\([^)]*\\)", "\\1", x)          # markdown links -> text
  x <- gsub("\\s*\\(#[0-9]+\\)", "", x)                    # issue refs
  x <- gsub("\\s+\\(\\s*\\)", "", x)                          # a parenthetical emptied above (not a call's "()")
  x <- gsub("<br\\s*/?>", " ", x)
  x <- gsub("[;,]\\s*see (below|above)(?=[).])", "", x, perl = TRUE)  # points into the ferx-core page
  x <- gsub("\\s*\\(see (below|above)\\)", "", x)
  x <- gsub("\\s+", " ", x)
  # Remove parentheticals that name other software before splitting.
  x <- gsub("\\s*\\([^()]*\\b(NONMEM|Monolix|nlmixr2?|PsN|Pumas|Pharmpy|pyDarwin|Phoenix)\\b[^()]*\\)", "", x, ignore.case = TRUE)
  # Sentence split that does not break on "e.g." / "i.e." / "vs.".
  protected <- gsub("\\b(e\\.g|i\\.e|vs|approx|cf)\\.", "\\1<DOT>", x)
  sentences <- gsub("<DOT>", ".", unlist(strsplit(protected, "(?<=[.!?])\\s+(?=[A-Z`(*])", perl = TRUE)))
  ok <- !grepl(banned, sentences, ignore.case = TRUE)
  if (!length(sentences) || !ok[1]) return("")
  out <- sentences[1]
  # Add the original second sentence only when the first is very short and the
  # second survives the filter (never splice non-adjacent sentences).
  if (nchar(out) < 60 && length(sentences) > 1 && ok[2]) out <- paste(out, sentences[2])
  out
}

# Allowed values of a three-column row (key | default | description), which has no values cell
# (#84): a leading list "`a`, `b` or `c`: ...", else the sentences that open with "`a`: ..."
# when there are at least two of them.
extract_values <- function(desc) {
  lead <- regmatches(desc, regexpr("^(`[a-z0-9_]+`(, | or ))+`[a-z0-9_]+`:", desc))
  vals <- if (length(lead)) regmatches(lead, gregexpr("`[a-z0-9_]+`", lead))[[1]] else {
    m <- regmatches(desc, gregexpr("(^|[.;] )`[a-z0-9_]+`:", desc))[[1]]
    if (length(m) >= 2) sub("^[.;]? ?", "", sub(":$", "", m)) else character()
  }
  paste(unique(vals), collapse = ", ")
}

rows <- list()
for (line in grep("^\\| `[a-z][a-z0-9_]*` \\|", doc, value = TRUE)) {
  cells <- split_row(line)
  key <- gsub("`", "", cells[1])
  if (length(cells) >= 4) {
    rows[[key]] <- data.frame(key = key, values = cells[2], default = cells[3],
                              description = clean_desc(paste(cells[4:length(cells)], collapse = " ")),
                              source = "ferx-core fit-options", stringsAsFactors = FALSE)
  } else if (length(cells) == 3) {
    vals <- extract_values(cells[3])
    # First row wins, unless a later row of the same key supplies the values the first lacks.
    if (is.null(rows[[key]])) {
      rows[[key]] <- data.frame(key = key, values = vals, default = cells[2],
                                description = clean_desc(cells[3]),
                                source = "ferx-core fit-options", stringsAsFactors = FALSE)
    } else if (!nzchar(rows[[key]]$values) && nzchar(vals)) {
      rows[[key]]$values <- vals
    }
  }
}

# Fallback: ferx_fit() Rd settings items.
rd <- tools::Rd_db("ferx")[["ferx_fit.Rd"]]
rd_text <- function(x) paste(unlist(lapply(x, function(e) if (is.list(e)) rd_text(e) else as.character(e))), collapse = "")
rd_items <- list()
walk <- function(x) {
  if (!is.list(x)) return(invisible())
  if (identical(attr(x, "Rd_tag"), "\\item") && length(x) == 2) {
    head <- rd_text(x[[1]])
    for (k in regmatches(head, gregexpr("[a-z][a-z0-9_]+", head))[[1]]) {
      rd_items[[k]] <<- gsub("\\s+", " ", rd_text(x[[2]]))
    }
  }
  for (e in x) walk(e)
}
walk(rd)

features <- read.csv("tools/features.csv", stringsAsFactors = FALSE)
keys <- features$name[features$kind == "setting"]
# Values a row's table does not list, from the pinned parser's own refusal message
# ("unknown value `x` — expected rw/imh"): the authoritative list, read only where the docs give none.
parser_src <- git_show_at(core_dir, pin$ferx_core_sha, "src/parser/model_parser.rs")
arm_start <- grep('^\\s{8}"[a-z0-9_]+"( \\| "[a-z0-9_]+")* => \\{', parser_src)
parser_values <- list()
for (j in seq_along(arm_start)) {
  i <- arm_start[j]
  end <- if (j < length(arm_start)) arm_start[j + 1] - 1 else min(length(parser_src), i + 60)
  m <- regmatches(paste(parser_src[i:end], collapse = "\n"),
                  regexpr("expected [a-z0-9_]+(/[a-z0-9_]+)+", paste(parser_src[i:end], collapse = "\n")))
  if (!length(m)) next
  vals <- paste0("`", strsplit(sub("^expected ", "", m), "/")[[1]], "`", collapse = ", ")
  for (k in gsub('"', "", regmatches(parser_src[i], gregexpr('"[a-z0-9_]+"', parser_src[i]))[[1]])) parser_values[[k]] <- vals
}
for (k in names(rows)) {
  if (!nzchar(rows[[k]]$values) && !is.null(parser_values[[k]])) rows[[k]]$values <- parser_values[[k]]
}

out <- do.call(rbind, lapply(keys, function(k) {
  if (!is.null(rows[[k]]) && nzchar(rows[[k]]$description)) return(rows[[k]])
  if (!is.null(rows[[k]]) && !is.null(rd_items[[k]])) {
    r <- rows[[k]]; r$description <- clean_desc(rd_items[[k]]); r$source <- "ferx-core fit-options + ?ferx_fit"
    return(r)
  }
  if (!is.null(rows[[k]])) return(rows[[k]])
  if (!is.null(rd_items[[k]])) {
    return(data.frame(key = k, values = "", default = "", description = clean_desc(rd_items[[k]]),
                      source = "?ferx_fit", stringsAsFactors = FALSE))
  }
  data.frame(key = k, values = "", default = "", description = "", source = "undocumented",
             stringsAsFactors = FALSE)
}))
# The fit-options page is the source of most descriptions. None of them means
# the page was read but not parsed - a silent way to blank the whole file.
from_core <- sum(startsWith(out$source, "ferx-core"))
if (from_core == 0L) {
  stop("no setting description came from ferx-core's fit-options page at ",
       pin$ferx_core_sha_short, "; refusing to overwrite tools/settings-docs.csv",
       call. = FALSE)
}
write_csv_atomic(out, "tools/settings-docs.csv")
print(table(out$source))
if (any(out$source == "undocumented")) message("undocumented: ", paste(out$key[out$source == "undocumented"], collapse = ", "))
