# =============================================================================
# run.R
#
# Purpose : Generate the PK/PD and PD-only benchmark projects listed in
#           projects.md. The script reads the 100 `nlmx generate` commands
#           from projects.md and runs them one by one, in order, from the
#           simplest project to the most complex. Each project is written to
#           its own folder under projects/.
#
#           A project counts as COMPLETE when its folder holds
#           `checksums.sha256`, which nlmx writes at the very end of a run.
#           A complete project is skipped, so the script can be stopped and
#           started again. A folder without `checksums.sha256` is an
#           interrupted run: it is reported as INCOMPLETE and left alone (it
#           is never skipped as if it were finished). Delete it, or move it
#           away, and run the script again.
#
#           The console output of every command is kept in run_logs/ (the
#           logs/ folder holds the reference logs of the validation run and
#           is never touched), and a summary of the invocation is written to
#           run_summary_<date>_<time>.csv.
#
# Author  : Obinna Obianom
# Date    : 2026-11-22
#
# Requires: R (base R only, no packages) and the nlmx executable, either on
#           the PATH or given with the NLMX environment variable, e.g.
#             Windows : set NLMX=C:\path\to\nlmx.exe
#             macOS/Linux : export NLMX=/path/to/nlmx
#           The projects were made with the nlmx version in `expected_version`
#           below; another version gives a warning (or an error, see
#           `require_version`). nlmx stops working after the expiry date of
#           its build (exit code 13; see `nlmx --license`).
#
# Usage   : from the pkpd folder
#             Rscript run.R              # all 100 projects
#             Rscript run.R 1 5 12       # only projects 001, 005 and 012
#             Rscript run.R 90:100       # a range of projects
#           or open run.R in RStudio and click Source.
#           Project numbers are whole numbers or `first:last` ranges; nothing
#           else is accepted.
# =============================================================================


# ---- Settings ---------------------------------------------------------------

projects_file    <- "projects.md"   # where the commands are listed
skip_existing    <- TRUE            # skip a COMPLETE project (see above)
stop_on_error    <- FALSE           # TRUE: stop at the first command that fails
show_output      <- FALSE           # TRUE: also print nlmx's output (after each command)
log_dir          <- "run_logs"      # one log file per command that was run
expected_version <- "4.24.6"     # the nlmx version the reference run used
require_version  <- FALSE           # TRUE: stop when the version differs
completion_file  <- "checksums.sha256"


# ---- Work in the folder of this script --------------------------------------

script_dir <- function() {
  file_arg <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
  if (length(file_arg) == 1) {                       # Rscript run.R
    path <- gsub("~+~", " ", sub("^--file=", "", file_arg), fixed = TRUE)  # Rscript writes spaces as ~+~
    return(dirname(normalizePath(path)))
  }
  for (i in rev(seq_len(sys.nframe()))) {            # source("run.R")
    ofile <- sys.frame(i)$ofile
    if (!is.null(ofile)) return(dirname(normalizePath(ofile)))
  }
  getwd()                                            # pasted into the console
}
setwd(script_dir())
if (!file.exists(projects_file)) {
  stop("Cannot find ", projects_file, " in ", getwd(),
       ". Run this script from the pkpd folder.", call. = FALSE)
}


# ---- Find the nlmx executable and check its version -------------------------

find_nlmx <- function() {
  candidates <- c(Sys.getenv("NLMX", ""), Sys.which("nlmx"))
  for (path in candidates) {
    if (nzchar(path) && file.exists(path)) return(normalizePath(path))
  }
  stop("nlmx was not found. Put it on the PATH, or set the NLMX environment ",
       "variable to the full path of the executable (for a build from source, ",
       "<nlmx folder>/target/release/nlmx, with .exe on Windows).", call. = FALSE)
}
nlmx <- find_nlmx()

nlmx_version <- function(exe) {
  out <- tryCatch(suppressWarnings(system2(exe, "--version", stdout = TRUE, stderr = TRUE)),
                  error = function(e) character())
  hit <- grep("nlmx [0-9]+\\.[0-9]+\\.[0-9]+", out, value = TRUE)
  if (length(hit) == 0) return(NA_character_)
  sub("^.*nlmx ([0-9]+\\.[0-9]+\\.[0-9]+).*$", "\\1", hit[1])
}
version <- nlmx_version(nlmx)
if (is.na(version)) {
  stop("`", nlmx, " --version` did not report a version. The program may have ",
       "expired (exit code 13), or it is not nlmx.", call. = FALSE)
}
if (!identical(version, expected_version)) {
  msg <- paste0("nlmx ", version, " is not the version of the reference run (",
                expected_version, "); results can differ.")
  if (require_version) stop(msg, call. = FALSE)
  warning(msg, call. = FALSE, immediate. = TRUE)
}


# ---- Read the commands from projects.md -------------------------------------
# Each command is one line that starts with `nlmx generate ` and gives the
# output folder as `--output <folder>` (no spaces or quotes in the folder).

lines    <- readLines(projects_file, encoding = "UTF-8", warn = FALSE)
commands <- grep("^nlmx generate ", lines, value = TRUE)
outputs  <- sub("^.*--output (\\S+).*$", "\\1", commands)
projects <- basename(outputs)
numbers  <- as.integer(substr(projects, 1, 3))

if (length(commands) == 0) {
  stop("No `nlmx generate` command was found in ", projects_file, call. = FALSE)
}
if (anyDuplicated(outputs)) {
  stop("Two commands in ", projects_file, " share an output folder.", call. = FALSE)
}


# ---- Which projects to run --------------------------------------------------

# Optional arguments: project numbers or ranges, e.g. `1 5 12` or `90:100`.
parse_selector <- function(a) {
  if (grepl("^[0-9]+$", a)) return(as.integer(a))
  if (grepl("^[0-9]+:[0-9]+$", a)) {
    b <- as.integer(strsplit(a, ":", fixed = TRUE)[[1]])
    if (b[1] > b[2]) stop("The range '", a, "' runs backwards.", call. = FALSE)
    return(seq.int(b[1], b[2]))
  }
  stop("Cannot read the project selector '", a, "'. Use whole numbers such as ",
       "5, or ranges such as 90:100.", call. = FALSE)
}
args <- commandArgs(trailingOnly = TRUE)
if (length(args) > 0) {
  wanted <- unique(unlist(lapply(args, parse_selector)))
  unknown <- setdiff(wanted, numbers)
  if (length(unknown) > 0) {
    stop("No project with number ", paste(unknown, collapse = ", "),
         " in ", projects_file, call. = FALSE)
  }
  selected <- which(numbers %in% wanted)
} else {
  selected <- seq_along(commands)
}


# ---- Run the commands one by one --------------------------------------------

dir.create("projects", showWarnings = FALSE)
dir.create(log_dir, showWarnings = FALSE)
stamp        <- format(Sys.time(), "%Y%m%d_%H%M%S")
summary_file <- sprintf("run_summary_%s.csv", stamp)

cat("nlmx      :", nlmx, "\n")
cat("version   :", version, "\n")
cat("projects  :", length(selected), "of", length(commands), "in", projects_file, "\n")
cat("started   :", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "\n\n")

results <- data.frame(project = projects[selected], status = "not run",
                      exit_code = NA_integer_, seconds = NA_real_,
                      log = NA_character_, nlmx_version = version,
                      nlmx_path = nlmx, stringsAsFactors = FALSE)
started_all <- Sys.time()

is_complete <- function(folder) file.exists(file.path(folder, completion_file))

for (k in seq_along(selected)) {
  i        <- selected[k]
  label    <- sprintf("[%3d/%d] %s", k, length(selected), projects[i])

  if (dir.exists(outputs[i])) {
    if (is_complete(outputs[i])) {
      if (skip_existing) {
        cat(label, "... skipped (complete)\n")
        results$status[k] <- "skipped"
        next
      }
    } else {
      cat(label, "... INCOMPLETE (the folder exists without ", completion_file,
          ": delete or move it, then run again)\n", sep = "")
      results$status[k] <- "INCOMPLETE"
      if (stop_on_error) break
      next
    }
  }

  # a log of an earlier run is never overwritten
  log_file <- file.path(log_dir, paste0(projects[i], ".log"))
  if (file.exists(log_file)) {
    log_file <- file.path(log_dir, paste0(projects[i], "_", stamp, ".log"))
  }

  cat(label, "... ")
  flush.console()
  arguments <- sub("^nlmx ", "", commands[i])     # everything after `nlmx`
  started   <- Sys.time()
  output    <- suppressWarnings(system2(nlmx, args = arguments, stdout = TRUE, stderr = TRUE))
  exit_code <- attr(output, "status")
  if (is.null(exit_code)) exit_code <- 0L
  writeLines(output, log_file)
  if (show_output) cat("\n", paste(output, collapse = "\n"), "\n", sep = "")
  seconds <- round(as.numeric(difftime(Sys.time(), started, units = "secs")), 1)

  ok <- identical(as.integer(exit_code), 0L)
  results$exit_code[k] <- as.integer(exit_code)
  results$seconds[k]   <- seconds
  results$log[k]       <- log_file
  if (ok && is_complete(outputs[i])) {
    results$status[k] <- "ok"
    cat("ok", sprintf("in %.1f s\n", seconds))
  } else if (ok) {
    results$status[k] <- "INCOMPLETE"
    cat(sprintf("INCOMPLETE (exit code 0 but no %s) in %.1f s\n", completion_file, seconds))
  } else {
    results$status[k] <- "FAILED"
    cat(sprintf("FAILED (exit code %d) in %.1f s\n", as.integer(exit_code), seconds))
  }

  if (!ok && stop_on_error) {
    cat("\nStopped at the first failure. The command was:\n", commands[i], "\n")
    break
  }
}


# ---- Summary ----------------------------------------------------------------

write.csv(results, summary_file, row.names = FALSE)
minutes <- as.numeric(difftime(Sys.time(), started_all, units = "mins"))
levels_ <- c("ok", "skipped", "INCOMPLETE", "FAILED", "not run")
counts  <- table(factor(results$status, levels = levels_))

cat("\nfinished  :", format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
    sprintf("(%.1f min)\n", minutes))
cat("generated :", counts[["ok"]], "  skipped (complete):", counts[["skipped"]],
    "  incomplete:", counts[["INCOMPLETE"]], "  failed:", counts[["FAILED"]],
    "  not run:", counts[["not run"]], "\n")
cat("summary   :", file.path(getwd(), summary_file), "\n")

bad <- results[results$status %in% c("FAILED", "INCOMPLETE"), , drop = FALSE]
if (nrow(bad) > 0) {
  cat("\nProjects that need attention (logs in ", log_dir, "/; delete an incomplete or failed folder before running again):\n",
      paste0("  ", bad$project, "  ", bad$status, collapse = "\n"), "\n", sep = "")
}
if (counts[["ok"]] + counts[["skipped"]] == length(selected)) {
  cat("\nAll", length(selected), "selected project(s) are complete.\n")
} else if (!interactive()) {
  quit(status = 1)
}
