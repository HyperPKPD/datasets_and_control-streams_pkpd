# The 100 PK/PD and PD benchmark projects

Every project in this collection is made by one `nlmx generate` command. This page lists the 100 commands, from the simplest design to the most complex, with what each one mirrors. Run them from this folder (`pkpd/`); each writes its own folder under `projects/`.

## Problem statement

PK/PD methods and software are hard to compare and hard to teach because realistic test projects are scarce. Real clinical datasets cannot be shared. Published examples are few, they come in different formats, and the true parameter values behind them are unknown, so an estimate cannot be judged right or wrong. Most of them also cover only the easy case: a concentration with an Emax response measured at a handful of times.

An analyst who wants to know whether a PK/PD model recovers its truth, whether a sequential fit of the PD parameters (PK fixed) agrees with a simultaneous one, whether an indirect response model can be told from an effect-compartment one, or what a response alone, with no concentration, can tell about the PK needs many projects that:

* span the response models met in practice: linear, Emax and sigmoid Emax; an effect compartment (biophase); the four indirect response models (inhibition or stimulation of production or of loss); one or several responses (DVID 2, 3, ...) in the same subjects;
* span the PK models that drive them: one, two and three compartments; oral (with and without a lag), IV bolus and infusion; analytic ADVANs and `$DES`;
* span the designs: 2 to 6 treatment groups, 8 to 100 subjects per arm (balanced and unbalanced), single and repeated dosing (QD, BID, q3w), rich and sparse sampling of the responses and of the concentrations, concentrations below an LLOQ (flagged and left out of the fit);
* span the variability and error structures: additive, proportional and combined response error; low and high IIV on the PD parameters; falling and rising responses;
* include **PD-only** projects, where the dataset holds doses and responses but no concentration, driven either by a PK model (`--pd-input pk`) or by the dose itself (`--pd-input dose`, a dose-response design);
* carry **known true values** for every PK and PD parameter (and for the PK covariate effects of weight, age, sex and eGFR where they are asked for), so an estimate can be checked against the truth;
* are fitted with the PK parameters fixed or estimated together with the PD parameters, and with each estimation method (FO, FOCE, FOCE-I, Laplace, SAEM);
* are complete and repeatable: dataset, true model, fitted control streams (NONMEM format, written and fitted by `nlmx`; no NONMEM run is part of this collection) with their `.ext` and `.phi` files and, when the covariance step succeeds, `.cov`, `.cor` and `.coi`, goodness-of-fit plots for every endpoint, and ready settings for the next analysis steps, all made again from one command and a seed.

These 100 commands provide that: 70 PK/PD projects (001–070) and 30 PD-only projects (071–100). Each project has a fixed seed and a named author. With the same nlmx version the simulated dataset follows from the design and the seed; the README says what else to expect from a second run.

## How the commands are built

* **Output.** `--output projects/NNN_description`: the number orders the projects from simplest to most complex within each part (PK/PD, then PD-only), and the description names the structure, the number of groups and the response model.
* **Response model.** `--pd-model` names the response: `linear`, `emax`, `sigmoid-emax`, `biophase`, or `idr1` to `idr4`. A comma list (`--pd-model "emax,idr1"`) gives several responses, DVID 2, 3, ... The response models and their default true values are in the table below.
* **PD-only.** `--pd-only` leaves the concentrations out of the dataset. With the default `--pd-input pk` the response is driven by the PK model of the design, whose population parameters are fixed at the true values in the PD fit; with `--pd-input dose` the response is a model of the dose (a dose-response design, with ED50 in mg in place of EC50).
* **Fit.** `--pd-fit fixed` (the default) fits one joint likelihood of the concentrations and the responses of `run201`, with the population PK parameters fixed at their PK-fit values (`run101`, which uses the concentrations only) and the PD parameters estimated; the individual PK random effects are still integrated, so the concentrations and the responses both enter the fit. `--pd-fit simultaneous` also estimates the population PK parameters. PD-only projects have no concentrations: with `--pd-input pk` the population PK values are fixed at the true values in a fixed fit.
* **PK covariates.** Unless `--no-covariate-effects` is given, the simulation includes PK covariate effects (default exponents `CL~WT=0.75`, `CL~EGFR=0.6`, `V~WT=1`; `--effects` sets others), and `truth.ctl` contains them. `run201` is fitted without them, so in these projects it is a fit under PK covariate misspecification, and the estimates are not a clean test of structural recovery. Projects with `--covariate-model` (046, 070) also fit the covariate model as `run102`, and `--no-covariate-effects` gives a design in which the fitted PK model is correctly specified. Dose-input projects (`--pd-input dose`) have no PK model.
* **Concentrations below the LLOQ.** `--lloq` flags concentrations below the limit (`BLQ = 1`) and writes them as `MDV = 1`, `DV = 0`: they are omitted from the fit (the M1 method), not treated as censored. A subject whose concentrations are all below the limit has no observation in the PK-only fit of `run101`, which is where nlmx's warning about a dropped subject comes from; the responses of that subject stay in the PK/PD fit.
* **Dose-input projects.** With `--pd-input dose` there are no dosing records: the assigned dose is in the `DOSE` column of the response records, and the `Doses/subject` column of the overview does not apply to them.
* **Sampling in repeated-dose designs.** With `--n-doses` above 1, the response times of the first interval are kept only if they are before the dosing interval, and those of the last interval only if they are after the last dose (positive offsets). A time equal to the dosing interval, or to the last-dose time, is therefore not sampled; project 047, for example, has response times of 0, 1, 2, 4, 8, 157, 158, 160, 164 and 168 h.
* **Groups.** Every project has 2 to 6 treatment groups (`--groups`, `--doses`, and sometimes `--group-names` and `--subjects-per-group`).
* **Goodness-of-fit plots.** Every command has `--gof-plots`. The plots are drawn once per run and endpoint (concentrations and responses are never pooled): `run101_base` (PK model), `run201_conc` and `run201_response` (PK/PD), `run201_pd` (PD-only). With several responses the endpoints are `run201_response2`, `run201_response3`, ... (PK/PD) or `run201_pd2`, `run201_pd3`, ... (PD-only), and projects with `--covariate-model` (046, 070) also have `run102_truth`. With `--plot-format both` they are also written as SVG in `gof/svg/`.
* **Author.** Every project has its own randomly generated author (`--author`), named in the header of each control stream.
* **Seed.** `--seed 20262001` to `--seed 20262100`, so the data of the projects differ, with seven deliberate exceptions: projects 049, 054, 055 and 056 use the seed of 053 (the same simulated data, and the same design, fitted by simultaneous estimation, FOCE, Laplace and SAEM), and 050, 051 and 052 use the seeds of 015, 023 and 003 (the same data as the fixed-fit project with that design). `data/analysis.csv` is identical within each of these sets; the fits differ only in the estimation settings.
* **Quoting.** Every list is in double quotes (`--doses "50,100"`), so each command works unchanged in Windows `cmd`, PowerShell and bash (PowerShell reads an unquoted `50,100` as a list, not as one value).
* **Units.** Doses are amounts (mg), times are hours and concentrations are mg/L, so clearances are in L/h and volumes in L. Responses are in arbitrary units. An infusion gives the dose over a fixed duration, so its rate is the dose divided by the duration (project 067: 100 to 400 mg over 2 h, 50 to 200 mg/h). When `--typical` is not given, the true PK values are CL 3.2, V 42, Q 5, VP 80, Q2 1.5, VP2 120, KA 1.1 and ALAG 0.5; the default IIV is 30 % on CL and 25 % on V.

| `--pd-model` | response | parameters | default true values |
|---|---|---|---|
| `linear` | E = E0 + SLOPE·C | E0, SLOPE | 10, 4 |
| `emax` | E = E0 + EMAX·C/(EC50 + C) | E0, EMAX, EC50 | 10, 20, 1 |
| `sigmoid-emax` | E = E0 + EMAX·C^HILL/(EC50^HILL + C^HILL) | E0, EMAX, EC50, HILL | 10, 20, 1, 2 |
| `biophase` | dCe/dt = KE0·(C − Ce); E = E0 + EMAX·Ce/(EC50 + Ce) | E0, EMAX, EC50, KE0 | 10, 20, 1, 0.3 |
| `idr1` | inhibition of production: dR/dt = KIN·(1 − IMAX·C/(IC50 + C)) − KOUT·R | BASE, KOUT, IMAX, IC50 | 100, 0.15, 0.8, 1 |
| `idr2` | inhibition of loss: dR/dt = KIN − KOUT·(1 − IMAX·C/(IC50 + C))·R | BASE, KOUT, IMAX, IC50 | 100, 0.15, 0.8, 1 |
| `idr3` | stimulation of production: dR/dt = KIN·(1 + EMAX·C/(EC50 + C)) − KOUT·R | BASE, KOUT, EMAX, EC50 | 100, 0.15, 2, 1 |
| `idr4` | stimulation of loss: dR/dt = KIN − KOUT·(1 + EMAX·C/(EC50 + C))·R | BASE, KOUT, EMAX, EC50 | 100, 0.15, 2, 1 |

In the indirect response models KIN = BASE·KOUT and the response starts at its baseline. `--pd-typical`, `--pd-iiv`, `--pd-error`, `--pd-prop-error`, `--pd-add-error` and `--pd-sample-times` change the true values, the between-subject variability, the residual error and the response sampling; the defaults are 20 % IIV on E0 or BASE, 30 % on EC50, IC50 or ED50, an additive error of SD 1 (proportional, 10 %, for idr1 to idr4) and a baseline plus the concentration sampling times.

## Before you run them

* `nlmx` must be on your `PATH`, or its full path must be in the `NLMX` environment variable (the runners read it; for a build from source it is `<nlmx folder>/target/release/nlmx`, with `.exe` on Windows). To run a single command by hand, replace `nlmx` with that path.
* The projects were made with nlmx 4.24.6; the runners warn about another version. Every nlmx build stops working after its expiry date (exit code 13, see `nlmx --license`); the build used here runs through 25 October 2027.
* Run the commands from the `pkpd/` folder.
* `generate` refuses to write into a project folder that already holds `nlmx.gen` or `nlmx.covar` (exit code 3) unless `--overwrite` is given; a non-empty folder without those files is written into. `--overwrite` replaces the generated files but keeps other files in the folder, and they then appear in the new checksum list. To make a project again, use a new empty folder or delete the old one.
* All 100 commands were run with nlmx 4.24.6 (Linux build, two CPU cores, one project at a time) before this page was written. Each one finished with exit code 0, fitted its models and wrote its goodness-of-fit plots. Generation status, convergence of the primary fits and warnings are three separate things: **172 of the 172 primary fits (`run101`, `run102`, `run201`) ended with the optimizer reporting convergence**, and none ended at the iteration limit. nlmx prints `iteration limit` whenever its optimizer returns without convergence; the `fit complete ... (converged)` lines that follow in a log are evaluations at the saved estimates, not new fits. Together the commands took about 37 minutes by the elapsed time that nlmx prints at the end of each log (`total elapsed`). Most projects take a few seconds; the slowest are 062 (202 s), 070 (166 s), 063 (149 s), 100 (134 s), 061 (105 s). The run times in the overview are approximate, in seconds, from that clock. A per-project record (exit code, time, convergence, OFV, data hash) is in [`reference_run_summary.csv`](reference_run_summary.csv) and the build is described in [`PROVENANCE.md`](PROVENANCE.md).
* nlmx printed warnings, none of them fatal, in 10 projects: the conditional mode search of one or two subjects did not fully converge (029, 036, 037, 070, 087, 100); a subject whose concentrations are all below the LLOQ was dropped from the PK fit (048); the PK parameters are estimated from the responses alone, which nlmx says are weakly informed (082); the individual estimates of ETA(1) and ETA(2) are strongly correlated (a dose-response model with two random effects) (091, 098). Two single fits end far from the truth: 090 (EC50 1.41 against 1, four response times) and 095 (ED50 152 mg against 40 mg, one response per subject); one realisation cannot separate the design from chance, so a statement about precision needs the covariance matrix or replicated simulations. The covariance step did not write the `run201` covariance files (`.cov`, `.cor`, `.coi`) in 5 projects (029, 030, 067, 082, 095); check the files, not the convergence flag, before using standard errors.
* `run.R` reads this page and runs the 100 commands one by one (`Rscript run.R`, or `Rscript run.R 1 5 12` or `Rscript run.R 90:100` for some of them). A project counts as complete when its folder holds `checksums.sha256`, which nlmx writes at the end of a run; complete projects are skipped, and a folder without that file is reported as incomplete (delete or move it, then run again). The output of each command is kept in `run_logs/` (`logs/` holds the reference logs and is never touched), and each invocation writes `run_summary_<date>_<time>.csv`. `run_all.ps1` (PowerShell) and `run_all.sh` (bash) apply the same completion check and write the same logs, without the summary file.

## Overview

| # | Project | Structure | Response | Groups | Subjects | Doses/subject | PK in the PD fit | Method | Primary fits | Run time (approx.) |
|---|---|---|---|---|---|---|---|---|---|---|
| 001 | [`001_1cmt_oral_2grp_emax_minimal`](#001_1cmt_oral_2grp_emax_minimal) | 1cmt-oral | emax | 2 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 5 s |
| 002 | [`002_1cmt_oral_3grp_linear`](#002_1cmt_oral_3grp_linear) | 1cmt-oral | linear | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 3 s |
| 003 | [`003_1cmt_oral_3grp_sigmoid_emax`](#003_1cmt_oral_3grp_sigmoid_emax) | 1cmt-oral | sigmoid-emax | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 7 s |
| 004 | [`004_1cmt_iv_bolus_2grp_emax`](#004_1cmt_iv_bolus_2grp_emax) | 1cmt-iv | emax | 2 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 5 s |
| 005 | [`005_1cmt_infusion_3grp_emax`](#005_1cmt_infusion_3grp_emax) | 1cmt-infusion | emax | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 5 s |
| 006 | [`006_1cmt_oral_3grp_emax_large_n`](#006_1cmt_oral_3grp_emax_large_n) | 1cmt-oral | emax | 3 | 240 | 1 | fixed at the PK fit | foce-i | converged | ≈ 11 s |
| 007 | [`007_1cmt_oral_4grp_emax_unbalanced`](#007_1cmt_oral_4grp_emax_unbalanced) | 1cmt-oral | emax | 4 | 84 | 1 | fixed at the PK fit | foce-i | converged | ≈ 4 s |
| 008 | [`008_1cmt_oral_3grp_linear_falling`](#008_1cmt_oral_3grp_linear_falling) | 1cmt-oral | linear | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 3 s |
| 009 | [`009_1cmt_oral_2grp_emax_inhibition`](#009_1cmt_oral_2grp_emax_inhibition) | 1cmt-oral | emax | 2 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 6 s |
| 010 | [`010_1cmt_oral_3grp_emax_proportional_error`](#010_1cmt_oral_3grp_emax_proportional_error) | 1cmt-oral | emax | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 5 s |
| 011 | [`011_1cmt_oral_3grp_emax_combined_error`](#011_1cmt_oral_3grp_emax_combined_error) | 1cmt-oral | emax | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 8 s |
| 012 | [`012_1cmt_oral_3grp_sigmoid_steep`](#012_1cmt_oral_3grp_sigmoid_steep) | 1cmt-oral | sigmoid-emax | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 11 s |
| 013 | [`013_1cmt_oral_3grp_emax_high_pd_iiv`](#013_1cmt_oral_3grp_emax_high_pd_iiv) | 1cmt-oral | emax | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 4 s |
| 014 | [`014_1cmt_oral_3grp_emax_sparse_response`](#014_1cmt_oral_3grp_emax_sparse_response) | 1cmt-oral | emax | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 4 s |
| 015 | [`015_1cmt_oral_3grp_biophase`](#015_1cmt_oral_3grp_biophase) | 1cmt-oral | biophase | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 10 s |
| 016 | [`016_1cmt_oral_3grp_biophase_slow_ke0`](#016_1cmt_oral_3grp_biophase_slow_ke0) | 1cmt-oral | biophase | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 9 s |
| 017 | [`017_1cmt_oral_3grp_biophase_fast_ke0`](#017_1cmt_oral_3grp_biophase_fast_ke0) | 1cmt-oral | biophase | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 9 s |
| 018 | [`018_1cmt_iv_bolus_3grp_biophase`](#018_1cmt_iv_bolus_3grp_biophase) | 1cmt-iv | biophase | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 7 s |
| 019 | [`019_1cmt_infusion_3grp_biophase`](#019_1cmt_infusion_3grp_biophase) | 1cmt-infusion | biophase | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 8 s |
| 020 | [`020_2cmt_iv_bolus_3grp_biophase`](#020_2cmt_iv_bolus_3grp_biophase) | 2cmt-iv | biophase | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 10 s |
| 021 | [`021_1cmt_oral_3grp_biophase_ke0_iiv`](#021_1cmt_oral_3grp_biophase_ke0_iiv) | 1cmt-oral | biophase | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 12 s |
| 022 | [`022_1cmt_oral_4grp_biophase_inhibition`](#022_1cmt_oral_4grp_biophase_inhibition) | 1cmt-oral | biophase | 4 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 10 s |
| 023 | [`023_1cmt_oral_3grp_idr1`](#023_1cmt_oral_3grp_idr1) | 1cmt-oral | idr1 | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 15 s |
| 024 | [`024_1cmt_oral_4grp_idr1_qd_7days`](#024_1cmt_oral_4grp_idr1_qd_7days) | 1cmt-oral | idr1 | 4 | 100 | 7 | fixed at the PK fit | foce-i | converged | ≈ 67 s |
| 025 | [`025_1cmt_infusion_3grp_idr1_slow_turnover`](#025_1cmt_infusion_3grp_idr1_slow_turnover) | 1cmt-infusion | idr1 | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 18 s |
| 026 | [`026_2cmt_oral_3grp_idr1_potent`](#026_2cmt_oral_3grp_idr1_potent) | 2cmt-oral | idr1 | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 26 s |
| 027 | [`027_1cmt_oral_3grp_idr2`](#027_1cmt_oral_3grp_idr2) | 1cmt-oral | idr2 | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 16 s |
| 028 | [`028_1cmt_oral_4grp_idr2_qd_7days`](#028_1cmt_oral_4grp_idr2_qd_7days) | 1cmt-oral | idr2 | 4 | 100 | 7 | fixed at the PK fit | foce-i | converged | ≈ 67 s |
| 029 | [`029_1cmt_infusion_3grp_idr2_fast_turnover`](#029_1cmt_infusion_3grp_idr2_fast_turnover) | 1cmt-infusion | idr2 | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 18 s |
| 030 | [`030_2cmt_iv_bolus_3grp_idr2`](#030_2cmt_iv_bolus_3grp_idr2) | 2cmt-iv | idr2 | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 54 s |
| 031 | [`031_1cmt_oral_3grp_idr3`](#031_1cmt_oral_3grp_idr3) | 1cmt-oral | idr3 | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 16 s |
| 032 | [`032_1cmt_oral_4grp_idr3_qd_7days`](#032_1cmt_oral_4grp_idr3_qd_7days) | 1cmt-oral | idr3 | 4 | 100 | 7 | fixed at the PK fit | foce-i | converged | ≈ 69 s |
| 033 | [`033_1cmt_oral_3grp_idr3_high_emax`](#033_1cmt_oral_3grp_idr3_high_emax) | 1cmt-oral | idr3 | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 16 s |
| 034 | [`034_2cmt_oral_3grp_idr3`](#034_2cmt_oral_3grp_idr3) | 2cmt-oral | idr3 | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 27 s |
| 035 | [`035_1cmt_oral_3grp_idr4`](#035_1cmt_oral_3grp_idr4) | 1cmt-oral | idr4 | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 16 s |
| 036 | [`036_1cmt_oral_4grp_idr4_qd_7days`](#036_1cmt_oral_4grp_idr4_qd_7days) | 1cmt-oral | idr4 | 4 | 100 | 7 | fixed at the PK fit | foce-i | converged | ≈ 63 s |
| 037 | [`037_1cmt_infusion_3grp_idr4`](#037_1cmt_infusion_3grp_idr4) | 1cmt-infusion | idr4 | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 13 s |
| 038 | [`038_1cmt_oral_3grp_idr4_sparse_response`](#038_1cmt_oral_3grp_idr4_sparse_response) | 1cmt-oral | idr4 | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 15 s |
| 039 | [`039_2cmt_oral_3grp_emax`](#039_2cmt_oral_3grp_emax) | 2cmt-oral | emax | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 6 s |
| 040 | [`040_2cmt_iv_bolus_3grp_sigmoid_emax`](#040_2cmt_iv_bolus_3grp_sigmoid_emax) | 2cmt-iv | sigmoid-emax | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 7 s |
| 041 | [`041_2cmt_infusion_3grp_emax`](#041_2cmt_infusion_3grp_emax) | 2cmt-infusion | emax | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 5 s |
| 042 | [`042_3cmt_iv_bolus_3grp_emax`](#042_3cmt_iv_bolus_3grp_emax) | 3cmt-iv | emax | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 9 s |
| 043 | [`043_3cmt_oral_3grp_linear`](#043_3cmt_oral_3grp_linear) | 3cmt-oral | linear | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 8 s |
| 044 | [`044_1cmt_oral_lag_3grp_emax`](#044_1cmt_oral_lag_3grp_emax) | 1cmt-oral-lag | emax | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 7 s |
| 045 | [`045_2cmt_oral_lag_ode_3grp_emax`](#045_2cmt_oral_lag_ode_3grp_emax) | 2cmt-oral-lag ($DES) | emax | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 13 s |
| 046 | [`046_1cmt_oral_4grp_emax_covariates`](#046_1cmt_oral_4grp_emax_covariates) | 1cmt-oral | emax | 4 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 7 s |
| 047 | [`047_2cmt_oral_3grp_emax_bid_14doses`](#047_2cmt_oral_3grp_emax_bid_14doses) | 2cmt-oral | emax | 3 | 100 | 14 | fixed at the PK fit | foce-i | converged | ≈ 10 s |
| 048 | [`048_1cmt_oral_4grp_emax_blq`](#048_1cmt_oral_4grp_emax_blq) | 1cmt-oral | emax | 4 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 4 s |
| 049 | [`049_1cmt_oral_3grp_emax_simultaneous`](#049_1cmt_oral_3grp_emax_simultaneous) | 1cmt-oral | emax | 3 | 100 | 1 | estimated | foce-i | converged | ≈ 7 s |
| 050 | [`050_1cmt_oral_3grp_biophase_simultaneous`](#050_1cmt_oral_3grp_biophase_simultaneous) | 1cmt-oral | biophase | 3 | 100 | 1 | estimated | foce-i | converged | ≈ 15 s |
| 051 | [`051_1cmt_oral_3grp_idr1_simultaneous`](#051_1cmt_oral_3grp_idr1_simultaneous) | 1cmt-oral | idr1 | 3 | 100 | 1 | estimated | foce-i | converged | ≈ 25 s |
| 052 | [`052_1cmt_oral_3grp_sigmoid_simultaneous`](#052_1cmt_oral_3grp_sigmoid_simultaneous) | 1cmt-oral | sigmoid-emax | 3 | 100 | 1 | estimated | foce-i | converged | ≈ 10 s |
| 053 | [`053_1cmt_oral_3grp_emax_fo`](#053_1cmt_oral_3grp_emax_fo) | 1cmt-oral | emax | 3 | 100 | 1 | fixed at the PK fit | fo | converged | ≈ 1 s |
| 054 | [`054_1cmt_oral_3grp_emax_foce`](#054_1cmt_oral_3grp_emax_foce) | 1cmt-oral | emax | 3 | 100 | 1 | fixed at the PK fit | foce | converged | ≈ 5 s |
| 055 | [`055_1cmt_oral_3grp_emax_laplace`](#055_1cmt_oral_3grp_emax_laplace) | 1cmt-oral | emax | 3 | 100 | 1 | fixed at the PK fit | laplace | converged | ≈ 7 s |
| 056 | [`056_1cmt_oral_3grp_emax_saem`](#056_1cmt_oral_3grp_emax_saem) | 1cmt-oral | emax | 3 | 100 | 1 | fixed at the PK fit | saem | converged | ≈ 43 s |
| 057 | [`057_1cmt_oral_3grp_emax_idr1`](#057_1cmt_oral_3grp_emax_idr1) | 1cmt-oral | emax, idr1 | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 49 s |
| 058 | [`058_1cmt_oral_3grp_linear_idr3`](#058_1cmt_oral_3grp_linear_idr3) | 1cmt-oral | linear, idr3 | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 37 s |
| 059 | [`059_1cmt_oral_3grp_emax_biophase`](#059_1cmt_oral_3grp_emax_biophase) | 1cmt-oral | emax, biophase | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 25 s |
| 060 | [`060_1cmt_oral_3grp_sigmoid_idr2`](#060_1cmt_oral_3grp_sigmoid_idr2) | 1cmt-oral | sigmoid-emax, idr2 | 3 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 63 s |
| 061 | [`061_1cmt_oral_3grp_emax_idr1_idr3`](#061_1cmt_oral_3grp_emax_idr1_idr3) | 1cmt-oral | emax, idr1, idr3 | 3 | 90 | 1 | fixed at the PK fit | foce-i | converged | ≈ 105 s |
| 062 | [`062_1cmt_oral_3grp_four_turnover_models`](#062_1cmt_oral_3grp_four_turnover_models) | 1cmt-oral | idr1, idr2, idr3, idr4 | 3 | 60 | 1 | fixed at the PK fit | foce-i | converged | ≈ 202 s |
| 063 | [`063_2cmt_infusion_3grp_emax_biophase_idr4`](#063_2cmt_infusion_3grp_emax_biophase_idr4) | 2cmt-infusion | emax, biophase, idr4 | 3 | 90 | 1 | fixed at the PK fit | foce-i | converged | ≈ 149 s |
| 064 | [`064_1cmt_oral_3grp_emax_idr1_simultaneous`](#064_1cmt_oral_3grp_emax_idr1_simultaneous) | 1cmt-oral | emax, idr1 | 3 | 100 | 1 | estimated | foce-i | converged | ≈ 73 s |
| 065 | [`065_phase1_sad_2cmt_oral_6grp_biophase`](#065_phase1_sad_2cmt_oral_6grp_biophase) | 2cmt-oral | biophase | 6 | 48 | 1 | fixed at the PK fit | foce-i | converged | ≈ 5 s |
| 066 | [`066_phase1_mad_1cmt_oral_5grp_idr1`](#066_phase1_mad_1cmt_oral_5grp_idr1) | 1cmt-oral | idr1 | 5 | 50 | 7 | fixed at the PK fit | foce-i | converged | ≈ 38 s |
| 067 | [`067_icu_sedation_1cmt_infusion_4grp_biophase`](#067_icu_sedation_1cmt_infusion_4grp_biophase) | 1cmt-infusion | biophase | 4 | 100 | 1 | fixed at the PK fit | foce-i | converged | ≈ 11 s |
| 068 | [`068_hypertension_1cmt_oral_4grp_emax_bp`](#068_hypertension_1cmt_oral_4grp_emax_bp) | 1cmt-oral | emax | 4 | 100 | 14 | fixed at the PK fit | foce-i | converged | ≈ 6 s |
| 069 | [`069_mab_q3w_2cmt_infusion_3grp_idr1`](#069_mab_q3w_2cmt_infusion_3grp_idr1) | 2cmt-infusion | idr1 | 3 | 100 | 4 | fixed at the PK fit | foce-i | converged | ≈ 48 s |
| 070 | [`070_pkpd_2cmt_oral_6grp_everything`](#070_pkpd_2cmt_oral_6grp_everything) | 2cmt-oral | idr3 | 6 | 120 | 3 | fixed at the PK fit | foce-i | converged | ≈ 166 s |
| 071 | [`071_pd_only_1cmt_oral_2grp_emax`](#071_pd_only_1cmt_oral_2grp_emax) | 1cmt-oral | emax (PD-only) | 2 | 100 | 1 | fixed at the truth | foce-i | converged | ≈ 1 s |
| 072 | [`072_pd_only_1cmt_oral_3grp_linear`](#072_pd_only_1cmt_oral_3grp_linear) | 1cmt-oral | linear (PD-only) | 3 | 100 | 1 | fixed at the truth | foce-i | converged | ≈ 1 s |
| 073 | [`073_pd_only_1cmt_oral_3grp_sigmoid_emax`](#073_pd_only_1cmt_oral_3grp_sigmoid_emax) | 1cmt-oral | sigmoid-emax (PD-only) | 3 | 100 | 1 | fixed at the truth | foce-i | converged | ≈ 2 s |
| 074 | [`074_pd_only_1cmt_iv_bolus_3grp_emax`](#074_pd_only_1cmt_iv_bolus_3grp_emax) | 1cmt-iv | emax (PD-only) | 3 | 100 | 1 | fixed at the truth | foce-i | converged | ≈ 1 s |
| 075 | [`075_pd_only_1cmt_infusion_3grp_emax`](#075_pd_only_1cmt_infusion_3grp_emax) | 1cmt-infusion | emax (PD-only) | 3 | 100 | 1 | fixed at the truth | foce-i | converged | ≈ 1 s |
| 076 | [`076_pd_only_2cmt_oral_3grp_emax`](#076_pd_only_2cmt_oral_3grp_emax) | 2cmt-oral | emax (PD-only) | 3 | 100 | 1 | fixed at the truth | foce-i | converged | ≈ 2 s |
| 077 | [`077_pd_only_1cmt_oral_3grp_biophase`](#077_pd_only_1cmt_oral_3grp_biophase) | 1cmt-oral | biophase (PD-only) | 3 | 100 | 1 | fixed at the truth | foce-i | converged | ≈ 4 s |
| 078 | [`078_pd_only_1cmt_iv_bolus_3grp_biophase_slow`](#078_pd_only_1cmt_iv_bolus_3grp_biophase_slow) | 1cmt-iv | biophase (PD-only) | 3 | 100 | 1 | fixed at the truth | foce-i | converged | ≈ 3 s |
| 079 | [`079_pd_only_2cmt_infusion_3grp_biophase`](#079_pd_only_2cmt_infusion_3grp_biophase) | 2cmt-infusion | biophase (PD-only) | 3 | 100 | 1 | fixed at the truth | foce-i | converged | ≈ 6 s |
| 080 | [`080_pd_only_1cmt_oral_4grp_emax_proportional`](#080_pd_only_1cmt_oral_4grp_emax_proportional) | 1cmt-oral | emax (PD-only) | 4 | 100 | 1 | fixed at the truth | foce-i | converged | ≈ 2 s |
| 081 | [`081_pd_only_1cmt_oral_3grp_emax_qd_7days`](#081_pd_only_1cmt_oral_3grp_emax_qd_7days) | 1cmt-oral | emax (PD-only) | 3 | 100 | 7 | fixed at the truth | foce-i | converged | ≈ 2 s |
| 082 | [`082_pd_only_1cmt_oral_3grp_emax_simultaneous`](#082_pd_only_1cmt_oral_3grp_emax_simultaneous) | 1cmt-oral | emax (PD-only) | 3 | 100 | 1 | estimated from the responses | foce-i | converged | ≈ 3 s |
| 083 | [`083_pd_only_1cmt_oral_3grp_idr1`](#083_pd_only_1cmt_oral_3grp_idr1) | 1cmt-oral | idr1 (PD-only) | 3 | 100 | 1 | fixed at the truth | foce-i | converged | ≈ 12 s |
| 084 | [`084_pd_only_1cmt_oral_3grp_idr2`](#084_pd_only_1cmt_oral_3grp_idr2) | 1cmt-oral | idr2 (PD-only) | 3 | 100 | 1 | fixed at the truth | foce-i | converged | ≈ 13 s |
| 085 | [`085_pd_only_1cmt_oral_3grp_idr3`](#085_pd_only_1cmt_oral_3grp_idr3) | 1cmt-oral | idr3 (PD-only) | 3 | 100 | 1 | fixed at the truth | foce-i | converged | ≈ 12 s |
| 086 | [`086_pd_only_1cmt_oral_3grp_idr4`](#086_pd_only_1cmt_oral_3grp_idr4) | 1cmt-oral | idr4 (PD-only) | 3 | 100 | 1 | fixed at the truth | foce-i | converged | ≈ 11 s |
| 087 | [`087_pd_only_2cmt_infusion_3grp_idr1`](#087_pd_only_2cmt_infusion_3grp_idr1) | 2cmt-infusion | idr1 (PD-only) | 3 | 100 | 1 | fixed at the truth | foce-i | converged | ≈ 32 s |
| 088 | [`088_pd_only_1cmt_oral_4grp_idr3_qd_7days`](#088_pd_only_1cmt_oral_4grp_idr3_qd_7days) | 1cmt-oral | idr3 (PD-only) | 4 | 100 | 7 | fixed at the truth | foce-i | converged | ≈ 72 s |
| 089 | [`089_pd_only_1cmt_infusion_3grp_idr2`](#089_pd_only_1cmt_infusion_3grp_idr2) | 1cmt-infusion | idr2 (PD-only) | 3 | 100 | 1 | fixed at the truth | foce-i | converged | ≈ 8 s |
| 090 | [`090_pd_only_1cmt_oral_3grp_idr4_sparse`](#090_pd_only_1cmt_oral_3grp_idr4_sparse) | 1cmt-oral | idr4 (PD-only) | 3 | 100 | 1 | fixed at the truth | foce-i | converged | ≈ 11 s |
| 091 | [`091_dose_response_emax_4grp`](#091_dose_response_emax_4grp) | none (dose) | emax (PD-only, dose) | 4 | 80 | – (DOSE column) | none (dose model) | foce-i | converged | ≈ 1 s |
| 092 | [`092_dose_response_linear_4grp`](#092_dose_response_linear_4grp) | none (dose) | linear (PD-only, dose) | 4 | 80 | – (DOSE column) | none (dose model) | foce-i | converged | ≈ 1 s |
| 093 | [`093_dose_response_sigmoid_emax_4grp`](#093_dose_response_sigmoid_emax_4grp) | none (dose) | sigmoid-emax (PD-only, dose) | 4 | 80 | – (DOSE column) | none (dose model) | foce-i | converged | ≈ 2 s |
| 094 | [`094_dose_response_emax_6grp`](#094_dose_response_emax_6grp) | none (dose) | emax (PD-only, dose) | 6 | 90 | – (DOSE column) | none (dose model) | foce-i | converged | ≈ 1 s |
| 095 | [`095_dose_response_emax_falling`](#095_dose_response_emax_falling) | none (dose) | emax (PD-only, dose) | 4 | 80 | – (DOSE column) | none (dose model) | foce-i | converged | ≈ 1 s |
| 096 | [`096_dose_response_sigmoid_large_n`](#096_dose_response_sigmoid_large_n) | none (dose) | sigmoid-emax (PD-only, dose) | 6 | 300 | – (DOSE column) | none (dose model) | foce-i | converged | ≈ 1 s |
| 097 | [`097_pd_only_1cmt_oral_3grp_emax_idr1`](#097_pd_only_1cmt_oral_3grp_emax_idr1) | 1cmt-oral | emax, idr1 (PD-only) | 3 | 100 | 1 | fixed at the truth | foce-i | converged | ≈ 37 s |
| 098 | [`098_dose_response_emax_linear_two_endpoints`](#098_dose_response_emax_linear_two_endpoints) | none (dose) | emax, linear (PD-only, dose) | 4 | 80 | – (DOSE column) | none (dose model) | foce-i | converged | ≈ 5 s |
| 099 | [`099_phase2_dose_ranging_6grp_sigmoid`](#099_phase2_dose_ranging_6grp_sigmoid) | none (dose) | sigmoid-emax (PD-only, dose) | 6 | 240 | – (DOSE column) | none (dose model) | foce-i | converged | ≈ 1 s |
| 100 | [`100_pd_only_2cmt_oral_lag_ode_6grp_everything`](#100_pd_only_2cmt_oral_lag_ode_6grp_everything) | 2cmt-oral-lag ($DES) | idr4 (PD-only) | 6 | 120 | 3 | fixed at the truth | foce-i | converged | ≈ 134 s |

## A. Direct-effect PK/PD: the response follows the concentration (linear, Emax, sigmoid Emax) (001–014)

### 001_1cmt_oral_2grp_emax_minimal

**The smallest PK/PD design.** Two dose groups, a one-compartment oral PK model and an Emax response (E0 10, EMAX 20, EC50 1), defaults everywhere else. The reference point of the whole collection. Author: Giulia Gunnarsson.

```
nlmx generate --output projects/001_1cmt_oral_2grp_emax_minimal --structure 1cmt-oral --groups 2 --doses "50,100" --pd-model emax --gof-plots --author "Giulia Gunnarsson" --seed 20262001
```

### 002_1cmt_oral_3grp_linear

**Linear response.** A response that rises in proportion to the concentration (E = E0 + SLOPE x C, the defaults E0 10 and SLOPE 4), three dose groups. Author: Oskar Quintero.

```
nlmx generate --output projects/002_1cmt_oral_3grp_linear --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model linear --gof-plots --author "Oskar Quintero" --seed 20262002
```

### 003_1cmt_oral_3grp_sigmoid_emax

**Sigmoid Emax response.** The Emax response with a Hill coefficient of 2 (the default), three dose groups: the steeper concentration-response curve of the sigmoid model. Author: Selma Xu.

```
nlmx generate --output projects/003_1cmt_oral_3grp_sigmoid_emax --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model sigmoid-emax --gof-plots --author "Selma Xu" --seed 20262003
```

### 004_1cmt_iv_bolus_2grp_emax

**Emax response after an IV bolus.** The concentration is highest at time zero and falls at once, so the response follows it immediately. Two dose groups. Author: Willem Eriksen.

```
nlmx generate --output projects/004_1cmt_iv_bolus_2grp_emax --structure 1cmt-iv --groups 2 --doses "50,100" --pd-model emax --gof-plots --author "Willem Eriksen" --seed 20262004
```

### 005_1cmt_infusion_3grp_emax

**Emax response during a 2-hour infusion.** Three dose groups given as 2-hour infusions; the response rises while the drug runs in and falls after the end of the infusion. Author: Farid Sorensen.

```
nlmx generate --output projects/005_1cmt_infusion_3grp_emax --structure 1cmt-infusion --groups 3 --doses "50,100,200" --infusion-duration 2 --pd-model emax --gof-plots --author "Farid Sorensen" --seed 20262005
```

### 006_1cmt_oral_3grp_emax_large_n

**Large PK/PD study.** Three arms of 60, 80 and 100 subjects (240 in all): the Emax parameters are estimated with a precision that a small project cannot give. Author: Thandi Almeida.

```
nlmx generate --output projects/006_1cmt_oral_3grp_emax_large_n --structure 1cmt-oral --groups 3 --group-names "Low,Mid,High" --doses "25,50,100" --subjects-per-group "60,80,100" --pd-model emax --gof-plots --author "Thandi Almeida" --seed 20262006
```

### 007_1cmt_oral_4grp_emax_unbalanced

**Unbalanced arms over a wide dose range.** Four dose groups from 10 to 300 mg with 12, 12, 24 and 36 subjects, so the arms sample the Emax curve at very different concentrations and the largest arm is the one at the highest dose. Author: Quentin Ibrahim.

```
nlmx generate --output projects/007_1cmt_oral_4grp_emax_unbalanced --structure 1cmt-oral --groups 4 --doses "10,30,100,300" --subjects-per-group "12,12,24,36" --pd-model emax --gof-plots --author "Quentin Ibrahim" --seed 20262007
```

### 008_1cmt_oral_3grp_linear_falling

**A falling linear response.** A response that starts at 100 and falls with the concentration (SLOPE -8), such as a blood-pressure-like marker; the additive error is 3 units. Author: Farid Eriksen.

```
nlmx generate --output projects/008_1cmt_oral_3grp_linear_falling --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model linear --pd-typical "E0=100,SLOPE=-8" --pd-add-error 3 --gof-plots --author "Farid Eriksen" --seed 20262008
```

### 009_1cmt_oral_2grp_emax_inhibition

**Emax inhibition.** A negative EMAX (-40 from a baseline of 80, EC50 0.8): the drug lowers the response, as for a biomarker that the drug suppresses. Author: Joaquin Takahashi.

```
nlmx generate --output projects/009_1cmt_oral_2grp_emax_inhibition --structure 1cmt-oral --groups 2 --doses "50,100" --pd-model emax --pd-typical "E0=80,EMAX=-40,EC50=0.8" --pd-add-error 2 --gof-plots --author "Joaquin Takahashi" --seed 20262009
```

### 010_1cmt_oral_3grp_emax_proportional_error

**Proportional response error.** The response error is proportional (12 % CV) instead of additive. Author: Yusuf Xu.

```
nlmx generate --output projects/010_1cmt_oral_3grp_emax_proportional_error --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model emax --pd-error proportional --pd-prop-error 12 --gof-plots --author "Yusuf Xu" --seed 20262010
```

### 011_1cmt_oral_3grp_emax_combined_error

**Combined response error.** The response error has a proportional part (8 % CV) and an additive part (SD 1), and the concentrations a larger proportional error (20 %). Author: Joaquin Papadakis.

```
nlmx generate --output projects/011_1cmt_oral_3grp_emax_combined_error --structure 1cmt-oral --groups 3 --doses "25,50,100" --prop-error 20 --pd-model emax --pd-error combined --pd-prop-error 8 --pd-add-error 1 --gof-plots --author "Joaquin Papadakis" --seed 20262011
```

### 012_1cmt_oral_3grp_sigmoid_steep

**A steep concentration-response curve.** A Hill coefficient of 4 and an EC50 of 1.5: the response switches from low to high over a narrow concentration range, and the doses are chosen to straddle it. Author: Lotte Nakagawa.

```
nlmx generate --output projects/012_1cmt_oral_3grp_sigmoid_steep --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model sigmoid-emax --pd-typical "EC50=1.5,HILL=4" --gof-plots --author "Lotte Nakagawa" --seed 20262012
```

### 013_1cmt_oral_3grp_emax_high_pd_iiv

**High between-subject variability in the response.** 35 % IIV on the baseline E0 and 60 % on EC50 (the defaults are 20 % and 30 %): individual curves that differ a lot in baseline and potency. Author: Jamal Fontana.

```
nlmx generate --output projects/013_1cmt_oral_3grp_emax_high_pd_iiv --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model emax --pd-iiv "E0=35,EC50=60" --gof-plots --author "Jamal Fontana" --seed 20262013
```

### 014_1cmt_oral_3grp_emax_sparse_response

**Rich concentrations, sparse responses.** The responses are measured at a baseline and three later times only (0, 2, 6 and 24 h) while the concentrations keep the full sampling. Author: Giulia Dubois.

```
nlmx generate --output projects/014_1cmt_oral_3grp_emax_sparse_response --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model emax --pd-sample-times "0,2,6,24" --gof-plots --author "Giulia Dubois" --seed 20262014
```

## B. Effect-compartment (biophase) PK/PD: the response lags behind the concentration (015–022)

### 015_1cmt_oral_3grp_biophase

**Effect compartment, default equilibration.** The response is driven by an effect-site concentration that follows the plasma concentration with KE0 0.3 /h (E0 10, EMAX 20, EC50 1): the response peaks after the concentration (hysteresis). Written as $DES. Author: Noemi Dubois.

```
nlmx generate --output projects/015_1cmt_oral_3grp_biophase --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model biophase --gof-plots --author "Noemi Dubois" --seed 20262015
```

### 016_1cmt_oral_3grp_biophase_slow_ke0

**Slow equilibration with the effect site.** KE0 0.05 /h (an equilibration half-life of almost 14 h): the response peaks long after the concentration, so both are sampled to 72 h. Author: Eleni Lopez.

```
nlmx generate --output projects/016_1cmt_oral_3grp_biophase_slow_ke0 --structure 1cmt-oral --groups 3 --doses "50,100,200" --sample-times "1,2,4,8,12,24,48,72" --pd-model biophase --pd-typical "KE0=0.05" --pd-sample-times "0,2,4,8,12,24,36,48,72" --gof-plots --author "Eleni Lopez" --seed 20262016
```

### 017_1cmt_oral_3grp_biophase_fast_ke0

**Fast equilibration with the effect site.** KE0 3 /h: the effect site follows the plasma almost at once, so the effect-compartment model is close to a direct-effect one: the limiting case of the biophase model. Author: Leandro Dubois.

```
nlmx generate --output projects/017_1cmt_oral_3grp_biophase_fast_ke0 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model biophase --pd-typical "KE0=3" --gof-plots --author "Leandro Dubois" --seed 20262017
```

### 018_1cmt_iv_bolus_3grp_biophase

**Effect compartment after an IV bolus.** The concentration is highest just after the bolus while the effect site starts empty; the response record at time 0 is the predose baseline. Three dose groups. Author: Katarina Salazar.

```
nlmx generate --output projects/018_1cmt_iv_bolus_3grp_biophase --structure 1cmt-iv --groups 3 --doses "50,100,200" --pd-model biophase --sample-times "0.25,0.5,1,2,4,6,8,12,24" --pd-sample-times "0,0.25,0.5,1,2,4,6,8,12,24" --gof-plots --author "Katarina Salazar" --seed 20262018
```

### 019_1cmt_infusion_3grp_biophase

**Effect compartment during and after an infusion.** Three dose groups given as 3-hour infusions; the effect lags behind the end of the infusion. Author: Magnus Nakagawa.

```
nlmx generate --output projects/019_1cmt_infusion_3grp_biophase --structure 1cmt-infusion --groups 3 --doses "100,200,400" --infusion-duration 3 --pd-model biophase --gof-plots --author "Magnus Nakagawa" --seed 20262019
```

### 020_2cmt_iv_bolus_3grp_biophase

**Effect compartment with a two-compartment PK model.** An IV bolus into a two-compartment model: the fast distribution phase and the effect-site equilibration act on the same time scale. Author: Malika Sorensen.

```
nlmx generate --output projects/020_2cmt_iv_bolus_3grp_biophase --structure 2cmt-iv --groups 3 --doses "50,100,200" --pd-model biophase --pd-typical "KE0=0.5" --gof-plots --author "Malika Sorensen" --seed 20262020
```

### 021_1cmt_oral_3grp_biophase_ke0_iiv

**Between-subject variability in KE0.** 50 % IIV on KE0 besides 30 % on EC50 and 20 % on E0: individuals differ in how fast the response follows the concentration. Author: Kiran Jovanovic.

```
nlmx generate --output projects/021_1cmt_oral_3grp_biophase_ke0_iiv --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model biophase --pd-iiv "KE0=50,EC50=30,E0=20" --gof-plots --author "Kiran Jovanovic" --seed 20262021
```

### 022_1cmt_oral_4grp_biophase_inhibition

**Effect compartment, falling response.** A drug that lowers a response from 100 to 40 (EMAX -60, EC50 1.2) through an effect site, with a proportional response error of 8 %. Author: Teodor Torres.

```
nlmx generate --output projects/022_1cmt_oral_4grp_biophase_inhibition --structure 1cmt-oral --groups 4 --doses "25,50,100,200" --pd-model biophase --pd-typical "E0=100,EMAX=-60,EC50=1.2,KE0=0.25" --pd-error proportional --pd-prop-error 8 --gof-plots --author "Teodor Torres" --seed 20262022
```

## C. Indirect response PK/PD: turnover models idr1 to idr4 (023–038)

### 023_1cmt_oral_3grp_idr1

**Inhibition of production (idr1).** The drug inhibits the production of the response (BASE 100, KOUT 0.15 /h, IMAX 0.8, IC50 1): the response falls, reaches a trough after the peak concentration and returns to baseline. Written as $DES. Author: Yusuf Oyelaran.

```
nlmx generate --output projects/023_1cmt_oral_3grp_idr1 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr1 --gof-plots --author "Yusuf Oyelaran" --seed 20262023
```

### 024_1cmt_oral_4grp_idr1_qd_7days

**Inhibition of production, once-daily for a week.** Seven daily doses in four groups; the responses are sampled after the first and after the last dose, so the response of the first dose can be compared with that after repeated dosing. Author: Noemi Weiss.

```
nlmx generate --output projects/024_1cmt_oral_4grp_idr1_qd_7days --structure 1cmt-oral --groups 4 --doses "25,50,100,200" --n-doses 7 --dose-interval 24 --pd-model idr1 --pd-sample-times "0,2,4,8,12,24" --gof-plots --author "Noemi Weiss" --seed 20262024
```

### 025_1cmt_infusion_3grp_idr1_slow_turnover

**Inhibition of production with a slow turnover.** KOUT 0.05 /h (a turnover half-life of 14 h): the response takes days to return to baseline, so it is sampled for 96 h. Author: Rhea Banerjee.

```
nlmx generate --output projects/025_1cmt_infusion_3grp_idr1_slow_turnover --structure 1cmt-infusion --groups 3 --doses "100,200,400" --infusion-duration 2 --sample-times "1,2,4,8,12,24,48,72" --pd-model idr1 --pd-typical "KOUT=0.05" --pd-sample-times "0,4,8,12,24,48,72,96" --gof-plots --author "Rhea Banerjee" --seed 20262025
```

### 026_2cmt_oral_3grp_idr1_potent

**A potent inhibitor of production.** A two-compartment oral model, an IC50 of 0.3 mg/L and an IMAX of 0.95: under a sustained saturating concentration production would fall to 5 % of its rate; the depth and the duration of the dip depend on the turnover and on how long the concentration stays high. Author: Jasmin Lindqvist.

```
nlmx generate --output projects/026_2cmt_oral_3grp_idr1_potent --structure 2cmt-oral --groups 3 --doses "25,50,100" --pd-model idr1 --pd-typical "IC50=0.3,IMAX=0.95" --gof-plots --author "Jasmin Lindqvist" --seed 20262026
```

### 027_1cmt_oral_3grp_idr2

**Inhibition of loss (idr2).** The drug inhibits the removal of the response (BASE 100, KOUT 0.15 /h, IMAX 0.8, IC50 1): the response rises above its baseline and returns slowly. Author: Gideon Lopez.

```
nlmx generate --output projects/027_1cmt_oral_3grp_idr2 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr2 --gof-plots --author "Gideon Lopez" --seed 20262027
```

### 028_1cmt_oral_4grp_idr2_qd_7days

**Inhibition of loss, once-daily for a week.** Seven daily doses in four groups; the responses are sampled after the first and after the last dose. Author: Dominik Nakagawa.

```
nlmx generate --output projects/028_1cmt_oral_4grp_idr2_qd_7days --structure 1cmt-oral --groups 4 --doses "25,50,100,200" --n-doses 7 --dose-interval 24 --pd-model idr2 --pd-sample-times "0,2,4,8,12,24" --gof-plots --author "Dominik Nakagawa" --seed 20262028
```

### 029_1cmt_infusion_3grp_idr2_fast_turnover

**Inhibition of loss with a fast turnover.** KOUT 0.5 /h (a turnover half-life of 1.4 h): the response follows the concentration closely and returns to baseline within a few hours. Author: Aiko Weiss.

```
nlmx generate --output projects/029_1cmt_infusion_3grp_idr2_fast_turnover --structure 1cmt-infusion --groups 3 --doses "100,200,400" --infusion-duration 1 --sample-times "0.5,1,1.5,2,3,4,6,8,12" --pd-model idr2 --pd-typical "KOUT=0.5" --pd-sample-times "0,0.5,1,1.5,2,3,4,6,8,12" --gof-plots --author "Aiko Weiss" --seed 20262029
```

### 030_2cmt_iv_bolus_3grp_idr2

**Inhibition of loss with a two-compartment PK model.** An IV bolus into a two-compartment model drives an inhibition-of-loss response. Author: Beatriz Gomez.

```
nlmx generate --output projects/030_2cmt_iv_bolus_3grp_idr2 --structure 2cmt-iv --groups 3 --doses "50,100,200" --pd-model idr2 --gof-plots --author "Beatriz Gomez" --seed 20262030
```

### 031_1cmt_oral_3grp_idr3

**Stimulation of production (idr3).** The drug stimulates the production of the response (BASE 100, KOUT 0.15 /h, EMAX 2, EC50 1): the response rises to as much as three times baseline. Author: Aiko Quintero.

```
nlmx generate --output projects/031_1cmt_oral_3grp_idr3 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr3 --gof-plots --author "Aiko Quintero" --seed 20262031
```

### 032_1cmt_oral_4grp_idr3_qd_7days

**Stimulation of production, once-daily for a week.** Seven daily doses in four groups, with the responses sampled after the first and the last dose. Author: Malika Teixeira.

```
nlmx generate --output projects/032_1cmt_oral_4grp_idr3_qd_7days --structure 1cmt-oral --groups 4 --doses "25,50,100,200" --n-doses 7 --dose-interval 24 --pd-model idr3 --pd-sample-times "0,2,4,8,12,24" --gof-plots --author "Malika Teixeira" --seed 20262032
```

### 033_1cmt_oral_3grp_idr3_high_emax

**A strong stimulator of production.** EMAX 5 and EC50 0.6: under a sustained saturating concentration the response settles at six times its baseline (after a single dose it is lower and transient), a large dynamic range, with the default proportional error of 10 %. Author: Teodor Kimura.

```
nlmx generate --output projects/033_1cmt_oral_3grp_idr3_high_emax --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model idr3 --pd-typical "EMAX=5,EC50=0.6" --gof-plots --author "Teodor Kimura" --seed 20262033
```

### 034_2cmt_oral_3grp_idr3

**Stimulation of production with a two-compartment oral PK model.** A two-compartment oral model drives a stimulation-of-production response. Author: Freya Sorensen.

```
nlmx generate --output projects/034_2cmt_oral_3grp_idr3 --structure 2cmt-oral --groups 3 --doses "50,100,200" --pd-model idr3 --gof-plots --author "Freya Sorensen" --seed 20262034
```

### 035_1cmt_oral_3grp_idr4

**Stimulation of loss (idr4).** The drug stimulates the removal of the response (BASE 100, KOUT 0.15 /h, EMAX 2, EC50 1): the response falls below its baseline. Author: Ulrich Maldonado.

```
nlmx generate --output projects/035_1cmt_oral_3grp_idr4 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr4 --gof-plots --author "Ulrich Maldonado" --seed 20262035
```

### 036_1cmt_oral_4grp_idr4_qd_7days

**Stimulation of loss, once-daily for a week.** Seven daily doses in four groups; the responses are sampled after the first and after the last dose. Author: Jasmin Rasmussen.

```
nlmx generate --output projects/036_1cmt_oral_4grp_idr4_qd_7days --structure 1cmt-oral --groups 4 --doses "25,50,100,200" --n-doses 7 --dose-interval 24 --pd-model idr4 --pd-sample-times "0,2,4,8,12,24" --gof-plots --author "Jasmin Rasmussen" --seed 20262036
```

### 037_1cmt_infusion_3grp_idr4

**Stimulation of loss during an infusion.** Three dose groups given as 2-hour infusions. Author: Renata Chaudhry.

```
nlmx generate --output projects/037_1cmt_infusion_3grp_idr4 --structure 1cmt-infusion --groups 3 --doses "100,200,400" --infusion-duration 2 --pd-model idr4 --gof-plots --author "Renata Chaudhry" --seed 20262037
```

### 038_1cmt_oral_3grp_idr4_sparse_response

**Stimulation of loss, sparse responses.** The responses are measured at 0, 4, 12 and 24 h only, while the concentrations keep the full sampling. Author: Odalys Dubois.

```
nlmx generate --output projects/038_1cmt_oral_3grp_idr4_sparse_response --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr4 --pd-sample-times "0,4,12,24" --gof-plots --author "Odalys Dubois" --seed 20262038
```

## D. Other PK structures, regimens and covariates under a PK/PD model (039–048)

### 039_2cmt_oral_3grp_emax

**Two-compartment oral PK with an Emax response.** The concentration comes from ADVAN4 (CL, V2, Q, V3, KA); the response is a direct Emax of the central concentration. Author: Freya Papadakis.

```
nlmx generate --output projects/039_2cmt_oral_3grp_emax --structure 2cmt-oral --groups 3 --doses "50,100,200" --pd-model emax --gof-plots --author "Freya Papadakis" --seed 20262039
```

### 040_2cmt_iv_bolus_3grp_sigmoid_emax

**Two-compartment IV bolus with a sigmoid Emax response.** A fast distribution phase and a steep concentration-response curve. Author: Sanjay Salazar.

```
nlmx generate --output projects/040_2cmt_iv_bolus_3grp_sigmoid_emax --structure 2cmt-iv --groups 3 --doses "25,50,100" --pd-model sigmoid-emax --gof-plots --author "Sanjay Salazar" --seed 20262040
```

### 041_2cmt_infusion_3grp_emax

**Two-compartment infusion with an Emax response.** Three dose groups given as 1-hour infusions. Author: Farid Kimura.

```
nlmx generate --output projects/041_2cmt_infusion_3grp_emax --structure 2cmt-infusion --groups 3 --doses "50,100,200" --pd-model emax --gof-plots --author "Farid Kimura" --seed 20262041
```

### 042_3cmt_iv_bolus_3grp_emax

**Three-compartment IV bolus with an Emax response.** ADVAN11 for the concentrations and an Emax response of the central compartment. Author: Beatriz Yamamoto.

```
nlmx generate --output projects/042_3cmt_iv_bolus_3grp_emax --structure 3cmt-iv --groups 3 --doses "50,100,200" --pd-model emax --gof-plots --author "Beatriz Yamamoto" --seed 20262042
```

### 043_3cmt_oral_3grp_linear

**Three-compartment oral PK with a linear response.** ADVAN12 for the concentrations and a linear response. Author: Willem Valdez.

```
nlmx generate --output projects/043_3cmt_oral_3grp_linear --structure 3cmt-oral --groups 3 --doses "50,100,200" --pd-model linear --gof-plots --author "Willem Valdez" --seed 20262043
```

### 044_1cmt_oral_lag_3grp_emax

**Oral absorption with a lag time and an Emax response.** An absorption lag of 0.75 h delays the rise of the concentration and of the response. Author: Malika Ivanova.

```
nlmx generate --output projects/044_1cmt_oral_lag_3grp_emax --structure 1cmt-oral-lag --groups 3 --doses "50,100,200" --typical "CL=3.5,V=40,KA=1.2,ALAG=0.75" --pd-model emax --gof-plots --author "Malika Ivanova" --seed 20262044
```

### 045_2cmt_oral_lag_ode_3grp_emax

**The PK model as differential equations, with an Emax response.** A two-compartment oral model with a lag, written as $DES (ADVAN13) instead of ADVAN4, and an Emax response. Author: Marek Silva.

```
nlmx generate --output projects/045_2cmt_oral_lag_ode_3grp_emax --structure 2cmt-oral-lag --ode --groups 3 --doses "50,100,200" --pd-model emax --gof-plots --author "Marek Silva" --seed 20262045
```

### 046_1cmt_oral_4grp_emax_covariates

**PK covariates under a PK/PD model.** True effects of weight, eGFR and sex on clearance and of weight on volume; the PK covariate model is fitted as run102 and a forest-plot configuration is written. The response has no covariate effect. Author: Jamal Zhou.

```
nlmx generate --output projects/046_1cmt_oral_4grp_emax_covariates --structure 1cmt-oral --groups 4 --doses "25,50,100,200" --pd-model emax --effects "CL~WT=0.75,V~WT=1,CL~EGFR=0.6,CL~SEX=0.8" --covariate-model --gof-plots --author "Jamal Zhou" --seed 20262046
```

### 047_2cmt_oral_3grp_emax_bid_14doses

**Twice-daily dosing for a week.** Fourteen doses 12 h apart, from time zero (no steady-state initialisation): concentrations and responses are sampled in the first dosing interval and in the last one, so the early and the late part of a repeated-dose course are seen. Author: Giulia Torres.

```
nlmx generate --output projects/047_2cmt_oral_3grp_emax_bid_14doses --structure 2cmt-oral --groups 3 --doses "50,100,200" --n-doses 14 --dose-interval 12 --sample-times "0.5,1,2,3,4,6,8,12" --pd-model emax --pd-sample-times "0,1,2,4,8,12" --gof-plots --author "Giulia Torres" --seed 20262047
```

### 048_1cmt_oral_4grp_emax_blq

**Concentrations below the limit of quantification.** An LLOQ of 0.1 mg/L: concentrations below it are flagged BLQ = 1 and left out of the fit (the M1 method: MDV = 1, DV = 0), not treated as censored; the responses are unaffected. Author: Olivia Abbasi.

```
nlmx generate --output projects/048_1cmt_oral_4grp_emax_blq --structure 1cmt-oral --groups 4 --doses "10,25,50,100" --lloq 0.1 --pd-model emax --gof-plots --author "Olivia Abbasi" --seed 20262048
```

## E. PK/PD estimation choices: fixed or simultaneous PK, FO, FOCE, Laplace, SAEM (049–056)

### 049_1cmt_oral_3grp_emax_simultaneous

**Simultaneous PK/PD fit of an Emax model.** The same simulated data as 053 to 056 (same design and seed). Every PK and PD parameter is estimated together (--pd-fit simultaneous); the default fixes the population PK parameters at their PK-fit values and estimates the PD parameters, with the individual PK random effects still integrated. Author: Amara Aguilar.

```
nlmx generate --output projects/049_1cmt_oral_3grp_emax_simultaneous --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model emax --pd-fit simultaneous --gof-plots --author "Amara Aguilar" --seed 20262053
```

### 050_1cmt_oral_3grp_biophase_simultaneous

**Simultaneous PK/PD fit of an effect-compartment model.** The same simulated data as project 015 (same design and seed), with the PK and PD parameters, including KE0, estimated together. Author: Gideon Lindqvist.

```
nlmx generate --output projects/050_1cmt_oral_3grp_biophase_simultaneous --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model biophase --pd-fit simultaneous --gof-plots --author "Gideon Lindqvist" --seed 20262015
```

### 051_1cmt_oral_3grp_idr1_simultaneous

**Simultaneous PK/PD fit of an indirect response model.** The same simulated data as project 023 (same design and seed), with the PK and turnover parameters estimated together. Author: Quentin Yamamoto.

```
nlmx generate --output projects/051_1cmt_oral_3grp_idr1_simultaneous --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr1 --pd-fit simultaneous --gof-plots --author "Quentin Yamamoto" --seed 20262023
```

### 052_1cmt_oral_3grp_sigmoid_simultaneous

**Simultaneous PK/PD fit of a sigmoid Emax model.** The same simulated data as project 003 (same design and seed), with the PK parameters, EC50 and the Hill coefficient estimated together. Author: Dalia Oyelaran.

```
nlmx generate --output projects/052_1cmt_oral_3grp_sigmoid_simultaneous --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model sigmoid-emax --pd-fit simultaneous --gof-plots --author "Dalia Oyelaran" --seed 20262003
```

### 053_1cmt_oral_3grp_emax_fo

**First-order estimation.** The Emax design of 049 and 054 to 056, one simulated dataset (same design and seed) fitted with FO (--approximation fo). This is coverage of the estimation methods on identical data, not a controlled accuracy comparison: the objective functions are approximated differently. Author: Delphine Maldonado.

```
nlmx generate --output projects/053_1cmt_oral_3grp_emax_fo --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model emax --approximation fo --gof-plots --author "Delphine Maldonado" --seed 20262053
```

### 054_1cmt_oral_3grp_emax_foce

**FOCE without interaction.** The same simulated data as 053, fitted with FOCE (--approximation foce). Author: Noemi Nakagawa.

```
nlmx generate --output projects/054_1cmt_oral_3grp_emax_foce --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model emax --approximation foce --gof-plots --author "Noemi Nakagawa" --seed 20262053
```

### 055_1cmt_oral_3grp_emax_laplace

**Laplacian estimation.** The same simulated data as 053, fitted with the Laplacian method with interaction (--approximation laplace). Author: Kiran Marino.

```
nlmx generate --output projects/055_1cmt_oral_3grp_emax_laplace --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model emax --approximation laplace --gof-plots --author "Kiran Marino" --seed 20262053
```

### 056_1cmt_oral_3grp_emax_saem

**SAEM estimation.** The same simulated data as 053, fitted with SAEM (--approximation saem). The primary fit reports an importance-sampling objective; the diagnostic evaluation that follows uses the rounded saved estimates and the project seed, so the log shows two slightly different OFVs. Author: Dominik Almeida.

```
nlmx generate --output projects/056_1cmt_oral_3grp_emax_saem --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model emax --approximation saem --gof-plots --author "Dominik Almeida" --seed 20262053
```

## F. Several responses (DVID 2, 3, ...) in one project (057–064)

### 057_1cmt_oral_3grp_emax_idr1

**Two responses: Emax and inhibition of production.** DVID 2 is a direct Emax response (EC50 2) and DVID 3 a turnover response that falls (BASE 50, IC50 0.5), both driven by the same concentration. Author: Dominik Chaudhry.

```
nlmx generate --output projects/057_1cmt_oral_3grp_emax_idr1 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model "emax,idr1" --pd-typical "EC50=2,BASE=50,IC50=0.5" --pd-error "additive,proportional" --gof-plots --author "Dominik Chaudhry" --seed 20262057
```

### 058_1cmt_oral_3grp_linear_idr3

**Two responses: linear and stimulation of production.** A linear marker (DVID 2) and a turnover marker that rises (DVID 3, BASE 80, EMAX 1.5). Author: Noemi Abbasi.

```
nlmx generate --output projects/058_1cmt_oral_3grp_linear_idr3 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model "linear,idr3" --pd-typical "BASE=80,EMAX=1.5" --pd-error "additive,proportional" --gof-plots --author "Noemi Abbasi" --seed 20262058
```

### 059_1cmt_oral_3grp_emax_biophase

**Two responses: direct Emax and effect compartment.** The same drug acts on a fast and a slow endpoint. The names E0, EMAX and EC50 are shared, so each carries its DVID (E0_2, EC50_3, ...). Author: Soren Almeida.

```
nlmx generate --output projects/059_1cmt_oral_3grp_emax_biophase --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model "emax,biophase" --pd-typical "E0_2=10,EMAX_2=20,EC50_2=1,E0_3=60,EMAX_3=-30,EC50_3=0.8,KE0=0.2" --pd-error "additive,additive" --gof-plots --author "Soren Almeida" --seed 20262059
```

### 060_1cmt_oral_3grp_sigmoid_idr2

**Two responses: sigmoid Emax and inhibition of loss.** A steep direct response (DVID 2) and a turnover response (DVID 3) from one concentration. Author: Quentin Pereira.

```
nlmx generate --output projects/060_1cmt_oral_3grp_sigmoid_idr2 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model "sigmoid-emax,idr2" --pd-error "additive,proportional" --gof-plots --author "Quentin Pereira" --seed 20262060
```

### 061_1cmt_oral_3grp_emax_idr1_idr3

**Three responses.** DVID 2 Emax, DVID 3 inhibition of production and DVID 4 stimulation of production; the names BASE, KOUT and the potency parameters of the two turnover models carry their DVID. Author: Odalys Xu.

```
nlmx generate --output projects/061_1cmt_oral_3grp_emax_idr1_idr3 --structure 1cmt-oral --groups 3 --doses "50,100,200" --subjects 90 --pd-model "emax,idr1,idr3" --pd-typical "BASE_3=50,KOUT_3=0.15,BASE_4=100,KOUT_4=0.2,EC50_2=2,EC50_4=1.5" --pd-error "additive,proportional,proportional" --gof-plots --author "Odalys Xu" --seed 20262061
```

### 062_1cmt_oral_3grp_four_turnover_models

**Four turnover responses.** The four indirect response models (idr1 to idr4) as DVID 2 to 5, measured in the same subjects: six dynamic compartments in $DES (the oral depot, the central compartment and four turnover states). Author: Yusuf Aguilar.

```
nlmx generate --output projects/062_1cmt_oral_3grp_four_turnover_models --structure 1cmt-oral --groups 3 --doses "50,100,200" --subjects 60 --pd-model "idr1,idr2,idr3,idr4" --pd-error proportional --gof-plots --author "Yusuf Aguilar" --seed 20262062
```

### 063_2cmt_infusion_3grp_emax_biophase_idr4

**Three responses after a two-compartment infusion.** A direct, an effect-compartment and a turnover response to one two-compartment PK model. Author: Odalys Castillo.

```
nlmx generate --output projects/063_2cmt_infusion_3grp_emax_biophase_idr4 --structure 2cmt-infusion --groups 3 --doses "50,100,200" --subjects 90 --pd-model "emax,biophase,idr4" --pd-typical "E0_2=10,EMAX_2=20,EC50_2=1,E0_3=60,EMAX_3=-30,EC50_3=0.8,KE0=0.3,EMAX_4=2,EC50_4=1.5" --pd-error "additive,additive,proportional" --gof-plots --author "Odalys Castillo" --seed 20262063
```

### 064_1cmt_oral_3grp_emax_idr1_simultaneous

**Two responses, simultaneous fit.** The Emax and the inhibition-of-production responses fitted together with the PK parameters. Author: Odalys Banerjee.

```
nlmx generate --output projects/064_1cmt_oral_3grp_emax_idr1_simultaneous --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model "emax,idr1" --pd-typical "EC50=2,BASE=50,IC50=0.5" --pd-error "additive,proportional" --pd-fit simultaneous --gof-plots --author "Odalys Banerjee" --seed 20262064
```

## G. Realistic PK/PD study archetypes (065–070)

### 065_phase1_sad_2cmt_oral_6grp_biophase

**Phase 1 single ascending dose with a PD biomarker.** Six dose levels from 10 to 400 mg, 8 subjects per level, a two-compartment oral PK model and an effect-compartment biomarker: a small first-in-human study. Author: Zainab Ibrahim.

```
nlmx generate --output projects/065_phase1_sad_2cmt_oral_6grp_biophase --structure 2cmt-oral --groups 6 --group-names "10mg,25mg,50mg,100mg,200mg,400mg" --doses "10,25,50,100,200,400" --subjects-per-group 8 --pd-model biophase --pd-typical "E0=10,EMAX=25,EC50=1.5,KE0=0.4" --gof-plots --author "Zainab Ibrahim" --seed 20262065
```

### 066_phase1_mad_1cmt_oral_5grp_idr1

**Phase 1 multiple ascending dose with a biomarker.** Five dose levels given once daily for 7 days, 10 subjects per level, and a biomarker whose production the drug inhibits. Author: Lotte Fontana.

```
nlmx generate --output projects/066_phase1_mad_1cmt_oral_5grp_idr1 --structure 1cmt-oral --groups 5 --doses "25,50,100,150,200" --subjects-per-group 10 --n-doses 7 --dose-interval 24 --pd-model idr1 --pd-sample-times "0,2,4,8,12,24" --gof-plots --author "Lotte Fontana" --seed 20262066
```

### 067_icu_sedation_1cmt_infusion_4grp_biophase

**Intensive-care sedation.** Four doses (100 to 400 mg) infused over 2 hours, that is rates of 50 to 200 mg/h, of a fast-clearing drug (CL 12 L/h, V 55 L) and a sedation score that follows the effect-site concentration (E0 5, EMAX 80, EC50 3, KE0 0.5). Author: Xavier Chaudhry.

```
nlmx generate --output projects/067_icu_sedation_1cmt_infusion_4grp_biophase --structure 1cmt-infusion --groups 4 --doses "100,200,300,400" --infusion-duration 2 --typical "CL=12,V=55" --sample-times "0.5,1,2,3,4,6,8,12" --pd-model biophase --pd-typical "E0=5,EMAX=80,EC50=3,KE0=0.5" --pd-add-error 4 --pd-sample-times "0,0.5,1,2,3,4,6,8,12" --gof-plots --author "Xavier Chaudhry" --seed 20262067
```

### 068_hypertension_1cmt_oral_4grp_emax_bp

**Antihypertensive: blood pressure after two weeks.** A low-dose oral drug given once daily for 14 days (CL 6 L/h, V 90 L); the blood pressure falls from 155 by up to 35 mmHg (EC50 0.15 mg/L, additive error 4 mmHg). Author: Katarina Varga.

```
nlmx generate --output projects/068_hypertension_1cmt_oral_4grp_emax_bp --structure 1cmt-oral --groups 4 --doses "5,10,20,40" --typical "CL=6,V=90,KA=1" --n-doses 14 --dose-interval 24 --sample-times "1,2,4,6,8,12,24" --prop-error 15 --add-error 0.005 --pd-model emax --pd-typical "E0=155,EMAX=-35,EC50=0.15" --pd-add-error 4 --pd-sample-times "0,2,4,8,24" --gof-plots --author "Katarina Varga" --seed 20262068
```

### 069_mab_q3w_2cmt_infusion_3grp_idr1

**Monoclonal antibody and a suppressed target biomarker.** Four 1-hour infusions three weeks apart of a two-compartment antibody (CL 0.02 L/h, V 3 L), and a biomarker whose production it inhibits (KOUT 0.02 /h, IC50 5 mg/L). Author: Rafael Andrade.

```
nlmx generate --output projects/069_mab_q3w_2cmt_infusion_3grp_idr1 --structure 2cmt-infusion --groups 3 --doses "100,200,400" --infusion-duration 1 --typical "CL=0.02,V=3,Q=0.03,VP=2.5" --n-doses 4 --dose-interval 504 --sample-times "1,24,72,168,336,504" --pd-model idr1 --pd-typical "BASE=100,KOUT=0.02,IMAX=0.9,IC50=5" --pd-sample-times "0,24,72,168,336,504" --gof-plots --author "Rafael Andrade" --seed 20262069
```

### 070_pkpd_2cmt_oral_6grp_everything

**Everything at once.** Six groups of unequal size, a two-compartment oral model, sparse PK samples, concentrations below the LLOQ (flagged BLQ and left out of the fit, as in 048), three doses, true covariate effects (fitted as run102) and a stimulation-of-production response. SVG plots as well as PNG. Author: Malika Fontana.

```
nlmx generate --output projects/070_pkpd_2cmt_oral_6grp_everything --structure 2cmt-oral --groups 6 --group-names "A,B,C,D,E,F" --doses "10,20,40,80,160,320" --subjects-per-group "15,15,20,20,25,25" --n-doses 3 --dose-interval 24 --sparse-samples 5 --lloq 0.05 --typical "CL=4,V=40,Q=4,VP=60,KA=1.3" --iiv "CL=35,V=25,KA=45,Q=25,VP=30" --prop-error 18 --add-error 0.01 --effects "CL~WT=0.75,V~WT=1,CL~EGFR=0.5,KA~AGE=-0.2" --covariate-model --pd-model idr3 --pd-typical "EMAX=3,EC50=1.2" --pd-sample-times "0,2,4,8,12,24" --plot-format both --gof-plots --author "Malika Fontana" --seed 20262070
```

## H. PD-only, PK-driven: direct-effect and effect-compartment responses (071–082)

### 071_pd_only_1cmt_oral_2grp_emax

**The smallest PD-only design.** Doses and responses only: there are no concentrations in the dataset. The response is driven by the one-compartment oral PK model, whose population parameters are fixed at the true values in the PD fit (run201). Author: Rafael Sandhu.

```
nlmx generate --output projects/071_pd_only_1cmt_oral_2grp_emax --structure 1cmt-oral --groups 2 --doses "50,100" --pd-model emax --pd-only --gof-plots --author "Rafael Sandhu" --seed 20262071
```

### 072_pd_only_1cmt_oral_3grp_linear

**PD-only, linear response.** Three dose groups and a linear response driven by the PK model. Author: Vera Oyelaran.

```
nlmx generate --output projects/072_pd_only_1cmt_oral_3grp_linear --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model linear --pd-only --gof-plots --author "Vera Oyelaran" --seed 20262072
```

### 073_pd_only_1cmt_oral_3grp_sigmoid_emax

**PD-only, sigmoid Emax response.** Three dose groups and a sigmoid Emax response driven by the PK model. Author: Ulrich Eriksen.

```
nlmx generate --output projects/073_pd_only_1cmt_oral_3grp_sigmoid_emax --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model sigmoid-emax --pd-only --gof-plots --author "Ulrich Eriksen" --seed 20262073
```

### 074_pd_only_1cmt_iv_bolus_3grp_emax

**PD-only after an IV bolus.** Responses after an IV bolus, driven by the one-compartment PK model. Author: Gideon Ueda.

```
nlmx generate --output projects/074_pd_only_1cmt_iv_bolus_3grp_emax --structure 1cmt-iv --groups 3 --doses "50,100,200" --pd-model emax --pd-only --gof-plots --author "Gideon Ueda" --seed 20262074
```

### 075_pd_only_1cmt_infusion_3grp_emax

**PD-only during an infusion.** Responses during and after 2-hour infusions. Author: Isidora Garner.

```
nlmx generate --output projects/075_pd_only_1cmt_infusion_3grp_emax --structure 1cmt-infusion --groups 3 --doses "50,100,200" --infusion-duration 2 --pd-model emax --pd-only --gof-plots --author "Isidora Garner" --seed 20262075
```

### 076_pd_only_2cmt_oral_3grp_emax

**PD-only with a two-compartment PK model.** The response is driven by a two-compartment oral PK model that is not observed. Author: Renata Dubois.

```
nlmx generate --output projects/076_pd_only_2cmt_oral_3grp_emax --structure 2cmt-oral --groups 3 --doses "50,100,200" --pd-model emax --pd-only --gof-plots --author "Renata Dubois" --seed 20262076
```

### 077_pd_only_1cmt_oral_3grp_biophase

**PD-only, effect compartment.** A delayed response without any concentration: the delay is the only trace of the PK in the data. Author: Jamal Pereira.

```
nlmx generate --output projects/077_pd_only_1cmt_oral_3grp_biophase --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model biophase --pd-only --gof-plots --author "Jamal Pereira" --seed 20262077
```

### 078_pd_only_1cmt_iv_bolus_3grp_biophase_slow

**PD-only, slow effect compartment.** KE0 0.1 /h after an IV bolus, responses to 48 h. Author: Lotte Dubois.

```
nlmx generate --output projects/078_pd_only_1cmt_iv_bolus_3grp_biophase_slow --structure 1cmt-iv --groups 3 --doses "50,100,200" --pd-model biophase --pd-typical "KE0=0.1" --pd-sample-times "0,1,2,4,8,12,24,36,48" --pd-only --gof-plots --author "Lotte Dubois" --seed 20262078
```

### 079_pd_only_2cmt_infusion_3grp_biophase

**PD-only, effect compartment after an infusion.** A two-compartment PK model with a 2-hour infusion drives an effect-compartment response. Author: Xavier Valdez.

```
nlmx generate --output projects/079_pd_only_2cmt_infusion_3grp_biophase --structure 2cmt-infusion --groups 3 --doses "100,200,400" --infusion-duration 2 --pd-model biophase --pd-only --gof-plots --author "Xavier Valdez" --seed 20262079
```

### 080_pd_only_1cmt_oral_4grp_emax_proportional

**PD-only with a proportional response error.** Four dose groups and a 12 % proportional response error. Author: Gideon Chaudhry.

```
nlmx generate --output projects/080_pd_only_1cmt_oral_4grp_emax_proportional --structure 1cmt-oral --groups 4 --doses "10,30,100,300" --pd-model emax --pd-error proportional --pd-prop-error 12 --pd-only --gof-plots --author "Gideon Chaudhry" --seed 20262080
```

### 081_pd_only_1cmt_oral_3grp_emax_qd_7days

**PD-only, once-daily for a week.** Seven daily doses; the responses are sampled after the first and the last dose. Author: Jamal Gunnarsson.

```
nlmx generate --output projects/081_pd_only_1cmt_oral_3grp_emax_qd_7days --structure 1cmt-oral --groups 3 --doses "25,50,100" --n-doses 7 --dose-interval 24 --pd-model emax --pd-sample-times "0,2,4,8,12,24" --pd-only --gof-plots --author "Jamal Gunnarsson" --seed 20262081
```

### 082_pd_only_1cmt_oral_3grp_emax_simultaneous

**PD-only, PK estimated from the responses.** With --pd-fit simultaneous the PK parameters are estimated from the responses alone. In this oral one-compartment Emax model, multiplying CL and V by a factor and dividing EC50 by the same factor leaves every response unchanged, so the concentration scale is not identifiable from the responses; nlmx warns that the PK is weakly informed. An identifiability example, not a recovery test. Author: Nikolai Ivanova.

```
nlmx generate --output projects/082_pd_only_1cmt_oral_3grp_emax_simultaneous --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model emax --pd-fit simultaneous --pd-only --gof-plots --author "Nikolai Ivanova" --seed 20262082
```

## I. PD-only, PK-driven: indirect response models (083–090)

### 083_pd_only_1cmt_oral_3grp_idr1

**PD-only, inhibition of production.** Turnover response driven by the PK model; no concentrations. Author: Mei Almeida.

```
nlmx generate --output projects/083_pd_only_1cmt_oral_3grp_idr1 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr1 --pd-only --gof-plots --author "Mei Almeida" --seed 20262083
```

### 084_pd_only_1cmt_oral_3grp_idr2

**PD-only, inhibition of loss.** Turnover response driven by the PK model; no concentrations. Author: Dalia Papadakis.

```
nlmx generate --output projects/084_pd_only_1cmt_oral_3grp_idr2 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr2 --pd-only --gof-plots --author "Dalia Papadakis" --seed 20262084
```

### 085_pd_only_1cmt_oral_3grp_idr3

**PD-only, stimulation of production.** Turnover response driven by the PK model; no concentrations. Author: Thandi Castillo.

```
nlmx generate --output projects/085_pd_only_1cmt_oral_3grp_idr3 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr3 --pd-only --gof-plots --author "Thandi Castillo" --seed 20262085
```

### 086_pd_only_1cmt_oral_3grp_idr4

**PD-only, stimulation of loss.** Turnover response driven by the PK model; no concentrations. Author: Vikram Oyelaran.

```
nlmx generate --output projects/086_pd_only_1cmt_oral_3grp_idr4 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr4 --pd-only --gof-plots --author "Vikram Oyelaran" --seed 20262086
```

### 087_pd_only_2cmt_infusion_3grp_idr1

**PD-only, inhibition of production after a two-compartment infusion.** Turnover response driven by a two-compartment infusion PK model; no concentrations. Author: Hana Bianchi.

```
nlmx generate --output projects/087_pd_only_2cmt_infusion_3grp_idr1 --structure 2cmt-infusion --groups 3 --doses "50,100,200" --pd-model idr1 --pd-only --gof-plots --author "Hana Bianchi" --seed 20262087
```

### 088_pd_only_1cmt_oral_4grp_idr3_qd_7days

**PD-only, stimulation of production for a week.** Seven daily doses in four groups; the responses are sampled after the first and the last dose. Author: Selma Andrade.

```
nlmx generate --output projects/088_pd_only_1cmt_oral_4grp_idr3_qd_7days --structure 1cmt-oral --groups 4 --doses "25,50,100,200" --n-doses 7 --dose-interval 24 --pd-model idr3 --pd-sample-times "0,2,4,8,12,24" --pd-only --gof-plots --author "Selma Andrade" --seed 20262088
```

### 089_pd_only_1cmt_infusion_3grp_idr2

**PD-only, inhibition of loss during an infusion.** Three dose groups given as 2-hour infusions. Author: Eleni Chaudhry.

```
nlmx generate --output projects/089_pd_only_1cmt_infusion_3grp_idr2 --structure 1cmt-infusion --groups 3 --doses "100,200,400" --infusion-duration 2 --pd-model idr2 --pd-only --gof-plots --author "Eleni Chaudhry" --seed 20262089
```

### 090_pd_only_1cmt_oral_3grp_idr4_sparse

**PD-only, stimulation of loss, sparse responses.** Four response times only (0, 4, 12 and 24 h), a sparse design. In this one realisation EC50 is estimated at 1.41 against a true 1 (+41 %); a single fit shows the deviation, not the precision. Author: Aiko Chaudhry.

```
nlmx generate --output projects/090_pd_only_1cmt_oral_3grp_idr4_sparse --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr4 --pd-sample-times "0,4,12,24" --pd-only --gof-plots --author "Aiko Chaudhry" --seed 20262090
```

## J. PD-only, dose input: dose-response designs (091–096)

### 091_dose_response_emax_4grp

**A dose-response design.** With --pd-input dose the response is a model of the dose itself (ED50 in mg, default 50): no PK model at all. The four default groups are 10, 30, 100 and 300 mg, and the responses at the default times are repeated measurements of the same dose-response. Author: Vera Valdez.

```
nlmx generate --output projects/091_dose_response_emax_4grp --pd-model emax --pd-only --pd-input dose --subjects 80 --gof-plots --author "Vera Valdez" --seed 20262091
```

### 092_dose_response_linear_4grp

**A linear dose-response.** A response that rises in proportion to the dose. Author: Rafael Maldonado.

```
nlmx generate --output projects/092_dose_response_linear_4grp --pd-model linear --pd-only --pd-input dose --subjects 80 --gof-plots --author "Rafael Maldonado" --seed 20262092
```

### 093_dose_response_sigmoid_emax_4grp

**A sigmoid dose-response.** A Hill coefficient of 2 on the dose. Author: Dominik Barros.

```
nlmx generate --output projects/093_dose_response_sigmoid_emax_4grp --pd-model sigmoid-emax --pd-only --pd-input dose --subjects 80 --gof-plots --author "Dominik Barros" --seed 20262093
```

### 094_dose_response_emax_6grp

**Six dose levels.** Doses from 1 to 300 mg in six groups of 15 subjects. Author: Darius Marino.

```
nlmx generate --output projects/094_dose_response_emax_6grp --groups 6 --doses "1,3,10,30,100,300" --subjects-per-group 15 --pd-model emax --pd-only --pd-input dose --gof-plots --author "Darius Marino" --seed 20262094
```

### 095_dose_response_emax_falling

**A falling dose-response.** A response that falls from 100 by up to 50 units (ED50 40 mg), with an additive error of 3 units, measured once per subject at 24 h. A sparse design with one response per subject. In this one realisation the fit gives an ED50 of 152 mg against a true 40 mg, an additive SD of 0.008 against a true 3 and no variability in ED50; a single fit cannot say which feature of the design causes this, and the covariance step wrote no covariance files. Author: Selma Abbasi.

```
nlmx generate --output projects/095_dose_response_emax_falling --pd-model emax --pd-only --pd-input dose --subjects 80 --pd-typical "E0=100,EMAX=-50,ED50=40" --pd-add-error 3 --pd-sample-times 24 --gof-plots --author "Selma Abbasi" --seed 20262095
```

### 096_dose_response_sigmoid_large_n

**A large dose-response study.** Six dose levels and 300 subjects, one response per subject (at 24 h). Author: Ulrich Sandhu.

```
nlmx generate --output projects/096_dose_response_sigmoid_large_n --groups 6 --doses "5,15,50,150,450,1350" --subjects 300 --pd-model sigmoid-emax --pd-only --pd-input dose --pd-typical "ED50=120,HILL=1.5" --pd-sample-times 24 --gof-plots --author "Ulrich Sandhu" --seed 20262096
```

## K. PD-only with several responses and complex designs (097–100)

### 097_pd_only_1cmt_oral_3grp_emax_idr1

**PD-only with two responses.** Two endpoints (DVID 2 Emax and DVID 3 inhibition of production) and no concentrations. Author: Zainab Salazar.

```
nlmx generate --output projects/097_pd_only_1cmt_oral_3grp_emax_idr1 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model "emax,idr1" --pd-typical "EC50=2,BASE=50,IC50=0.5" --pd-error "additive,proportional" --pd-only --gof-plots --author "Zainab Salazar" --seed 20262097
```

### 098_dose_response_emax_linear_two_endpoints

**A dose-response design with two endpoints.** An Emax and a linear response, both models of the dose. Author: Joaquin Hartmann.

```
nlmx generate --output projects/098_dose_response_emax_linear_two_endpoints --pd-model "emax,linear" --pd-only --pd-input dose --subjects 80 --pd-typical "ED50=40,E0_3=20,SLOPE=0.05" --gof-plots --author "Joaquin Hartmann" --seed 20262098
```

### 099_phase2_dose_ranging_6grp_sigmoid

**Phase 2 dose ranging.** Six doses from 5 to 450 mg, 40 subjects per dose, a sigmoid dose-response (ED50 80 mg, Hill 2), a proportional error of 10 % and one response per subject at 24 h. Author: Rhea Valdez.

```
nlmx generate --output projects/099_phase2_dose_ranging_6grp_sigmoid --groups 6 --group-names "A,B,C,D,E,F" --doses "5,15,50,150,300,450" --subjects-per-group 40 --pd-model sigmoid-emax --pd-only --pd-input dose --pd-typical "ED50=80,HILL=2" --pd-error proportional --pd-prop-error 10 --pd-sample-times 24 --gof-plots --author "Rhea Valdez" --seed 20262099
```

### 100_pd_only_2cmt_oral_lag_ode_6grp_everything

**Everything at once, PD-only.** Six groups of unequal size, a two-compartment oral model with a lag written as $DES, repeated dosing and a stimulation-of-loss response with a proportional error and sparse sampling. SVG plots as well as PNG. Author: Leandro Aguilar.

```
nlmx generate --output projects/100_pd_only_2cmt_oral_lag_ode_6grp_everything --structure 2cmt-oral-lag --ode --groups 6 --group-names "A,B,C,D,E,F" --doses "10,20,40,80,160,320" --subjects-per-group "15,15,20,20,25,25" --n-doses 3 --dose-interval 24 --typical "CL=4,V=40,Q=4,VP=60,KA=1.3,ALAG=0.4" --iiv "CL=35,V=25,KA=45,Q=25,VP=30" --pd-model idr4 --pd-sample-times "0,2,4,8,12,24" --pd-only --plot-format both --gof-plots --author "Leandro Aguilar" --seed 20262100
```

## After generating

Every project folder holds `data/analysis.csv` (with a DVID column: 0 dose, 1 concentration, 2 and up responses), `truth.ctl`, `groups.csv`, the fitted `models/run201.*` (the PK/PD or PD model; the `.cov`, `.cor` and `.coi` files only when the covariance step produced a matrix), the fitted PK model `models/run101.*` in the PK/PD projects (and `run102.*` with `--covariate-model`), the goodness-of-fit plots in `gof/`, the settings for the next steps (`nlmx.covar` and `nlmx.vpc` of the PK model in the PK/PD projects, `nlmx.forest` with `--covariate-model`, and `nlmx.gen`, which makes the project again) and a `README.md` that lists the structural estimates with their true values. For example:

```
cd projects/001_1cmt_oral_2grp_emax_minimal
nlmx fit models/run201.ctl --plots --gof-stratify DVID   # refit; plots per endpoint
nlmx cov -c nlmx.covar --method frozen --output out_frozen
nlmx vpc -c nlmx.vpc --plots
nlmx nca data/analysis.csv --obs-filter "DVID == 1"      # NCA of the concentrations only
```
