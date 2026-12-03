# nlmx generated PK/PD project

**PK model:** 1-compartment oral (first-order absorption). **Truth:** CL 3.2, V 42, KA 1.1; IIV CL 30%, V 25%. Concentration error: proportional 15% + additive SD 0.02.

**PD model:** Emax direct effect. **Truth:** E0 10, EMAX 20, EC50 1; IIV E0 20%, EC50 30%; residual error additive SD 1.

**Estimation of run201:** sequential: population PK parameters fixed to the PK fit (run101), PD parameters and individual PK ETAs estimated (--pd-fit fixed).

**Design:** 2 treatment group(s) (Group 1: 50 subjects, dose 50; Group 2: 50 subjects, dose 100); 1 dose(s) every 24 h; 100 subjects; concentrations at [0.5, 1.0, 2.0, 3.0, 4.0, 6.0, 8.0, 12.0, 24.0] h; responses at [0.0, 0.5, 1.0, 2.0, 3.0, 4.0, 6.0, 8.0, 12.0, 24.0] h (0 = baseline before the first dose).

Files:

- `data/analysis.csv` — the simulated dataset: DVID 0 dose, 1 concentration, 2 response (GROUP and DOSE identify the treatment group; `groups.csv` has the names);
- `data/units.csv` — the unit of every column (COLUMN, UNIT, SOURCE): TIME h, AMT mg, RATE mg/h, II h, DV mg/L, DOSE mg, WT kg, AGE years, EGFR mL/min/1.73m2, CRCL mL/min; the response has the unit you give as RESPONSE (none by default);
- `truth.ctl` — the model the data were simulated from;
- `models/run101` — PK model (concentrations, DVID = 1), OFV -2080.364.
- `models/run201` — PK/PD model (Emax direct effect), OFV -520.326: E0 10.2192 (truth 10), EMAX 19.4298 (truth 20), EC50 0.9087 (truth 1).
- `gof/` — goodness-of-fit plots, one set per run and endpoint (DV vs PRED, DV vs IPRED, CWRES vs TIME, CWRES vs PRED, IWRES vs IPRED, and DV with IPRED vs TIME, or DV with PRED vs DOSE in a dose-response design): `run101_base` (PK model, concentrations (mg/L)); `run201_conc` (concentrations (mg/L)); `run201_response` (responses); each file name ends with the run and the endpoint, for example `gof_dv_pred_run201_response.png`.
- `nlmx.covar`, `nlmx.vpc` — ready configurations for the PK model;
- `nlmx.gen` — the design, to generate the project again.

```
nlmx fit      models/run201.ctl --plots --gof-stratify DVID   # refit; plots per endpoint (DVID)
nlmx fit      models/run101.ctl               # refit the PK model
nlmx cov      -c nlmx.covar                  # covariate analysis of the PK model
nlmx vpc      -c nlmx.vpc --plots              # predictive check of the PK model
nlmx eda      data/analysis.csv              # exploratory analysis (concentration DVID 1, response DVID 2)
nlmx nca      data/analysis.csv --obs-filter "DVID == 1"   # NCA of the concentrations only
```
