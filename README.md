# PK/PD and PD Open Benchmarks & Models Repository

Welcome to the **PK/PD and PD Models & Benchmarks** repository. This repository is a collection of fully specified, end-to-end pharmacokinetic/pharmacodynamic (PK/PD) and pharmacodynamic-only (PD) modelling projects, the companion of the population PK collection in `poppk/`.

Each directory is an independent, self-contained modelling project with a simulated dataset (concentrations and responses, or responses only), control streams in NONMEM format (written and fitted by `nlmx`; no NONMEM run is part of this collection), fitted results and diagnostics, and `nlmx` project configurations. All code, datasets and configurations in this repository are open and free to use for benchmarking, education and research.

## What is here

| file | what it is |
|---|---|
| [`projects.md`](projects.md) | the problem statement and the 100 `nlmx generate` commands, from the simplest project to the most complex |
| [`run.R`](run.R) | runs the 100 commands of `projects.md` one by one from R (`Rscript run.R`), with a log per project in `run_logs/` and a `run_summary_<date>_<time>.csv` |
| `run_all.ps1`, `run_all.sh` | the same 100 commands as one script (PowerShell, bash), with the same completion check and logs |
| [`logs/`](logs/) | the console output of the 100 commands of the reference run, as they were run (never overwritten by the runners) |
| [`reference_run_summary.csv`](reference_run_summary.csv) | per project of the reference run: exit code, elapsed time, convergence of each primary fit, `run201` OFV, covariance files, SHA-256 of `data/analysis.csv` |
| [`reference_artifacts.zip`](reference_artifacts.zip) | the reference projects of the Linux run: datasets, `truth.ctl`, fitted control streams and tables, settings files and checksums (not the plots) |
| [`PROVENANCE.md`](PROVENANCE.md) | the nlmx build, the machine and the settings of the reference run, and what is and is not expected to reproduce |
| [`LICENSE`](LICENSE) | the MIT License of the benchmark files |
| [`FINDINGS.md`](FINDINGS.md), [`FINDINGS_RESPONSE.md`](FINDINGS_RESPONSE.md) | the QC review of the first version and what was done about each finding |
| `projects/` | the generated projects, one folder each (made by the commands; not stored until you run them) |

## The collection

| set | projects | what it covers |
|---|---|---|
| A | 001–014 | Direct-effect PK/PD: linear, Emax and sigmoid Emax responses of a one-compartment PK model; oral, IV bolus and infusion; error models, IIV and sparse responses |
| B | 015–022 | Effect-compartment (biophase) PK/PD: slow and fast equilibration, IV bolus, infusion, two compartments, IIV on KE0 |
| C | 023–038 | The four indirect response models (idr1 to idr4), four projects each: repeated dosing, slow and fast turnover, strong and weak drugs |
| D | 039–048 | Other PK structures under a PK/PD model: 2 and 3 compartments, lag, `$DES`, PK covariates, BID steady state, BLQ |
| E | 049–056 | Estimation choices: PK fixed or simultaneous, FO, FOCE, Laplace, SAEM |
| F | 057–064 | Several responses (DVID 2, 3, ...) in one project |
| G | 065–070 | Realistic PK/PD study archetypes |
| H | 071–082 | PD-only, driven by a PK model: direct-effect and effect-compartment responses |
| I | 083–090 | PD-only, driven by a PK model: indirect response models |
| J | 091–096 | PD-only dose-response designs (`--pd-input dose`) |
| K | 097–100 | PD-only with several responses and complex designs |

70 projects are PK/PD (001–070) and 30 are PD-only (071–100) (70 PK/PD, 22 PK-driven PD-only and 8 dose-input projects). Every project has 2 to 6 treatment groups, goodness-of-fit plots of every endpoint, its own seed and its own author. The true parameter values are known (`truth.ctl`), and the `README.md` of each project lists the structural PD estimates next to their true values. The other parameters (PK, residual error, variability, covariate effects) are in `models/run201.ctl` and `truth.ctl`, where they can be compared by hand.

## Generating the projects

With `nlmx` on your `PATH`, from this folder:

```
Rscript run.R                                            # any system with R
powershell -ExecutionPolicy Bypass -File run_all.ps1     # Windows
bash run_all.sh                                          # Linux / macOS
```

or run any single command from [`projects.md`](projects.md). The runners need `nlmx` on the `PATH` or its full path in the `NLMX` environment variable (for a build from source, `<nlmx folder>/target/release/nlmx`), and they report a version other than 4.24.6. An nlmx build stops working after its expiry date (this one runs through 25 October 2027; exit code 13 afterwards). All 100 commands were run with nlmx 4.24.6 (Linux build) and took about 37 minutes on two CPU cores, one project at a time.

## What the collection supports

The projects cover the generator's designs and give illustrative modelling exercises with known true values. Read the results with these qualifications:

* **Convergence.** Generation status, convergence of the primary fits and warnings are separate things; the overview in `projects.md` marks every primary fit that ended at the iteration limit.
* **Parameter recovery.** Each project is one simulated dataset and one fit. In the 90 PK-driven designs with default covariate effects the fitted `run201` leaves the PK covariate effects out (see *PK covariates* in `projects.md`), so recovery there is recovery under PK covariate misspecification; use `--no-covariate-effects` for a correctly specified test. Precision or design performance needs the covariance matrix or replicated simulations.
* **Estimator and strategy comparisons.** Only 049 to 056 (one dataset, fixed and simultaneous fits and four estimation methods) and the pairs 050/015, 051/023 and 052/003 use matched data; the objective functions of the methods are approximated differently, so these are coverage of the methods, not an accuracy ranking.
* **NONMEM.** The control streams are in NONMEM format, but all fitting and diagnostics were done by `nlmx`; no NONMEM execution is part of this collection.

## What each project folder holds

```
projects/NNN_description/
├── data/analysis.csv        the simulated dataset (NONMEM format; DVID 0 dose, 1 concentration, 2+ response)
├── groups.csv               the treatment groups: names, doses, sizes
├── truth.ctl                the true PK/PD (or PD) model the data were simulated from
├── models/run101.*          the PK model, fitted to the concentrations (PK/PD projects only)
├── models/run102.*          the true PK covariate model, fitted (with --covariate-model)
├── models/run201.*          the PK/PD or PD model, fitted (.ctl .ext .phi; .cov .cor .coi when the covariance step gave a matrix)
├── gof/                     goodness-of-fit plots, one set per run and endpoint (run101_base, run201_conc, run201_response / _response2 ... / _pd / _pd2 ..., run102_truth; gof/svg/ with --plot-format both)
├── nlmx.covar, nlmx.vpc     settings for covariate analysis and predictive checks of the PK model (PK/PD projects)
├── nlmx.forest              forest-plot settings (with --covariate-model)
├── nlmx.gen                 the settings that make the project again (without --plot-format: add it to a replay)
├── checksums.sha256         SHA-256 of the files nlmx generated, written at the very end of a run (not of itself or of the log_*.txt transcript); its presence marks a finished project
├── log_<number>.txt         the timed transcript of the run
└── README.md                the design, the true values, the structural estimates and the next commands
```

A PD-only project has no concentrations, so it has no `run101` and none of the PK settings files.

## Reproducibility

A project is defined by its command. `nlmx.gen` in each folder records the resolved design, seed, estimator and fit settings, and `nlmx generate -c nlmx.gen --output <folder>` makes the project again; it does not record `--plot-format both` (projects 070 and 100), so add that option to a replay if you want the SVG plots.

What to expect from a second run with the same nlmx version and the same command: the simulated dataset (`data/analysis.csv`) and the true model follow from the design and the seed, and the fitted numbers should agree at the printed precision, but a run is not byte-for-byte identical. nlmx writes the local date into control-stream headers and into the course figures, and each run writes a transcript with a generated file name (`log_<number>.txt`), so those files and the checksum list differ from run to run. The reference run's dataset hashes are in `reference_run_summary.csv`, and a fit started on another operating system or with another number of threads can differ in the last printed digits. The reference datasets, control streams and fitted tables are archived in `reference_artifacts.zip` (everything in the project folders except the goodness-of-fit plots, 0.7 GB in all, and the `log_*.txt` transcripts); cross-platform equality has not been established.

## License

The projects are synthetic: no patient data are involved. The benchmark files in this folder (the scripts, the documentation, the datasets, control streams and configurations that the commands generate, and the reference artifacts) are released under the **MIT License**; see [`LICENSE`](LICENSE). `nlmx` itself, the program that generates them, is a separate work under its own license (CC BY-ND 4.0; `nlmx --license`), which this license does not change.
