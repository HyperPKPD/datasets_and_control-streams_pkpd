# Provenance of the reference run

What produced the logs in `logs/`, the figures in `reference_run_summary.csv` and the files in `reference_artifacts.zip`. It is a record, not a promise that another machine gives the same bytes (see *Reproducibility* in the README).

| item | value |
|---|---|
| program | nlmx 4.24.6 (`nlmx --version` reports `nlmx 4.24.6`, released 2026-11-21) |
| executable SHA-256 | `518a71a196b2afdd63a62f05c4045db5d07ed2445ad94894b228906830393b0c` |
| built with | `cargo build --release --no-default-features` (the embedded language model of `nlmx ask` is left out; it plays no part in `generate`), rustc 1.97.0 (2d8144b78 2026-07-07) |
| source | the `nlmx` source folder of version 4.24.6, copied without its `.git` folder, so no commit identifier is available here. Digest of `src/`, `tests/`, `config/`, `assets/`, `Cargo.toml` and `Cargo.lock` (SHA-256 over each relative path and file hash, in sorted order): `ef7c559daab94db24d165f3390f3a9966140473eecc9d61de0191f425aa46091` |
| expiry | `src/expiry.toml`: this build stops after 2027-10-25 (exit code 13) |
| operating system | Linux 6.18.44-fc-v726 (container), x86-64 |
| CPU cores | 2 |
| threads | not set: the commands have no `--threads` option and nlmx used its default |
| how the commands were run | one at a time, in order, from the `pkpd` folder, each as `timeout 1500 nlmx <arguments of the command in projects.md>` with its console output redirected to `logs/<project>.log` (the same commands as in `projects.md`, with the exit code and wall time of each recorded by the launching script). The 11 projects changed after the QC review (026, 047, 049-052, 054-056, 063, 087) were run again with the same executable; the other 89 projects had been run with it before |
| exit codes | 100 of 100 projects finished with exit code 0 |
| elapsed time | 37.1 min in all (2226 s), median 9.1 s, by the `total elapsed` line of each log |
| primary fits | 172 of 172 reported convergence; 0 ended at the iteration limit |
| checksums | each project folder has `checksums.sha256` (nlmx's own list of the files it generated); `reference_artifacts.zip` keeps the files except the goodness-of-fit plots and the `log_*.txt` transcripts |
| dataset hashes | `data_sha256` in `reference_run_summary.csv` |

## How to record a new reference run

Keep the source commit or archive, the nlmx version, the SHA-256 of the executable, the operating system and core count, the thread setting, the exact commands, the exit code and time of each project, the `checksums.sha256` of each project and the date. `run.R` writes a `run_summary_<date>_<time>.csv` with the exit code, time, nlmx path and version of each command.

## Notes on the content of the summary

* `run201_status` is the optimizer's own verdict on the primary fit; `converged` does not tell whether a covariance matrix was written (`run201_cov_files`) or whether the estimates are close to the truth.
* `pk_covariates_in_truth` and `pk_covariates_in_run201` show which projects simulate PK covariate effects and whether the fitted `run201` includes them (it does not, in any project: see *PK covariates* in `projects.md`).
* Project 056 reports two objective values for `run201`: the SAEM fit's importance-sampling OFV (the value in `run201_ofv`) and the OFV of the diagnostic evaluation at the rounded saved estimates with the project seed, printed later in the same log.
