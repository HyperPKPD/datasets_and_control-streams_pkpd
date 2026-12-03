;; ============================================================================
;; Run         : truth
;; Purpose     : Simulation (truth) model: the true PK and PD parameter values and the
;;               covariate effects used to simulate data/analysis.csv. Not meant to be estimated.
;; Model       : 1-compartment oral (first-order absorption); PD: Emax direct effect
;; Data        : data/analysis.csv - 100 subject(s) in 2 group(s), simulated by nlmx (PK/PD)
;; Author      : Giulia Gunnarsson
;; Date        : 2026-12-03
;; Version     : 1.0 - written by nlmx 4.44.0 (`nlmx generate`)
;; ============================================================================
$PROBLEM TRUTH (simulation only) - 1-compartment oral (first-order absorption); PD: Emax direct effect

; --- Data --------------------------------------------------------------------
; dose (AMT) in mg, concentrations in mg/L, time in hours, response in its own units
; covariate units: WT kg, AGE years, EGFR mL/min/1.73m2, CRCL mL/min
; DVID: 0 dose, 1 concentration, 2 response
$INPUT ID TIME AMT RATE ADDL II EVID MDV DV CMT DVID GROUP DOSE WT AGE SEX EGFR CRCL BLQ
$DATA data/analysis.csv IGNORE=@

; --- Structural model --------------------------------------------------------
$SUBROUTINES ADVAN2 TRANS2                  ; one compartment, first-order absorption

$PK
; Individual parameter = typical value * covariate effects * exp(ETA).
; MU-referenced: MU_k = log(typical value), parameter = exp(MU_k + ETA(k)).
; Continuous covariates enter as (COV/reference)**exponent (reference: WT 70 kg,
; AGE 45 years, EGFR/CRCL 95); SEX as factor**SEX (factor for SEX = 1).
MU_1 = LOG(THETA(1)*(EGFR/95)**0.6*(WT/70)**0.75)  ; log typical CL; covariates: EGFR (true effect 0.6), WT (true effect 0.75)
CL = EXP(MU_1 + ETA(1))                     ; individual clearance (L/h)
MU_2 = LOG(THETA(2)*(WT/70)**1)             ; log typical V; covariates: WT (true effect 1)
V = EXP(MU_2 + ETA(2))                      ; individual central volume of distribution (L)
KA = THETA(3)                               ; first-order absorption rate constant (1/h), no IIV
S2 = V                                      ; scale: concentration (mg/L) = amount/volume
; Pharmacodynamic parameters: typical value * exp(ETA).
E0 = THETA(6)*EXP(ETA(3))                   ; individual baseline response (response units)
EMAX = THETA(7)                             ; maximum drug effect, no IIV
EC50 = THETA(8)*EXP(ETA(4))                 ; individual concentration at half the maximum effect (mg/L)

$ERROR
CP = F                                      ; concentration (mg/L)
IF (CP.LT.0) CP = 0                         ; no negative concentration
EFF = E0 + EMAX*CP/(EC50 + CP)              ; Emax: hyperbolic effect
; residual error by endpoint: concentration combined proportional + additive residual error, response additive residual error
IF (DVID.EQ.2) THEN
  IPRED = EFF                               ; individual prediction: response
  W = THETA(9)                              ; SD of the response error
ELSE
  IPRED = CP                                ; individual prediction: concentration (mg/L)
  W = SQRT(THETA(4)**2*IPRED**2 + THETA(5)**2)  ; SD of the concentration error
ENDIF
IF (W.LE.0) W = 1E-6                        ; guard against a zero SD
IRES = DV - IPRED                           ; individual residual
IWRES = IRES/W                              ; individual weighted residual
Y = IPRED + W*EPS(1)                        ; observation

; --- Parameters --------------------------------------------------------------
; initial values (in a fitted run: the final estimates)
$THETA
(0, 3.2)                                    ; THETA(1) TVCL: typical clearance (L/h)
(0, 42)                                     ; THETA(2) TVV: typical central volume of distribution (L)
(0, 1.1)                                    ; THETA(3) TVKA: typical first-order absorption rate constant (1/h)
(0, 0.15, 1)                                ; THETA(4) proportional residual error (SD as a fraction of IPRED)
(0, 0.02)                                   ; THETA(5) additive residual error (SD, mg/L)
(0, 10)                                     ; THETA(6) TVE0: typical baseline response (response units)
(0, 20)                                     ; THETA(7) TVEMAX: typical maximum drug effect
(0, 1)                                      ; THETA(8) TVEC50: typical concentration at half the maximum effect (mg/L)
(0, 1)                                      ; THETA(9) PD additive residual error (SD, response units)
$OMEGA
0.086178                                    ; ETA(1) IIV CL (variance; CV ~ 29%)
0.060625                                    ; ETA(2) IIV V (variance; CV ~ 25%)
0.039221                                    ; ETA(3) IIV E0 (variance; CV ~ 20%)
0.086178                                    ; ETA(4) IIV EC50 (variance; CV ~ 29%)
$SIGMA 1 FIX                                ; EPS(1): unit variance, scaled by W in $ERROR

; --- Estimation --------------------------------------------------------------
$ESTIMATION METHOD=1 INTERACTION MAXEVAL=9999 PRINT=5  ; FOCE with interaction
$COVARIANCE PRINT=E                         ; standard errors; eigenvalues

; --- Output tables (Xpose naming) --------------------------------------------
; sdtab: observations, predictions and residuals (DVID: 1 concentration, 2 response)
$TABLE ID TIME EVID MDV DV IPRED PRED RES WRES CWRES IWRES CMT DVID GROUP DOSE BLQ
       NOPRINT ONEHEADER FILE=sdtab_truth
; patab: individual parameters and random effects
$TABLE ID CL V KA E0 EMAX EC50 ETA1 ETA2 ETA3 ETA4
       NOPRINT ONEHEADER FIRSTONLY FILE=patab_truth
; cotab: covariates
$TABLE ID WT AGE SEX EGFR CRCL NOPRINT ONEHEADER FIRSTONLY FILE=cotab_truth
