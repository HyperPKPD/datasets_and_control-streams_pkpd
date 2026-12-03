;; ============================================================================
;; Run         : run201
;; Purpose     : PK/PD model, sequential: the population PK parameters are fixed to the PK
;;               fit (run101); the PD parameters and the individual PK ETAs are estimated.
;; Model       : 1-compartment oral (first-order absorption); PD: linear direct effect
;; Data        : ../data/analysis.csv - 100 subject(s) in 3 group(s), simulated by nlmx (PK/PD)
;; Author      : Oskar Quintero
;; Date        : 2026-12-03
;; Version     : 1.0 - written by nlmx 4.44.0 (`nlmx generate`)
;; ============================================================================
$PROBLEM run201 PK/PD model - 1-compartment oral (first-order absorption); PD: linear direct effect

; --- Data --------------------------------------------------------------------
; dose (AMT) in mg, concentrations in mg/L, time in hours, response in its own units
; covariate units: WT kg, AGE years, EGFR mL/min/1.73m2, CRCL mL/min
; DVID: 0 dose, 1 concentration, 2 response
$INPUT ID TIME AMT RATE ADDL II EVID MDV DV CMT DVID GROUP DOSE WT AGE SEX EGFR CRCL BLQ
$DATA ../data/analysis.csv IGNORE=@

; --- Structural model --------------------------------------------------------
$SUBROUTINES ADVAN2 TRANS2                  ; one compartment, first-order absorption

$PK
; Individual parameter = typical value * covariate effects * exp(ETA).
; MU-referenced: MU_k = log(typical value), parameter = exp(MU_k + ETA(k)).
MU_1 = LOG(THETA(1))                        ; log typical CL
CL = EXP(MU_1 + ETA(1))                     ; individual clearance (L/h)
MU_2 = LOG(THETA(2))                        ; log typical V
V = EXP(MU_2 + ETA(2))                      ; individual central volume of distribution (L)
KA = THETA(3)                               ; first-order absorption rate constant (1/h), no IIV
S2 = V                                      ; scale: concentration (mg/L) = amount/volume
; Pharmacodynamic parameters: typical value * exp(ETA).
E0 = THETA(6)*EXP(ETA(3))                   ; individual baseline response (response units)
SLOPE = THETA(7)                            ; slope: response change per mg/L, no IIV

$ERROR
CP = F                                      ; concentration (mg/L)
IF (CP.LT.0) CP = 0                         ; no negative concentration
EFF = E0 + SLOPE*CP                         ; linear: baseline + slope * driver
; residual error by endpoint: concentration combined proportional + additive residual error, response additive residual error
IF (DVID.EQ.2) THEN
  IPRED = EFF                               ; individual prediction: response
  W = THETA(8)                              ; SD of the response error
ELSE
  IPRED = CP                                ; individual prediction: concentration (mg/L)
  W = SQRT(THETA(4)**2*IPRED**2 + THETA(5)**2)  ; SD of the concentration error
ENDIF
IF (W.LE.0) W = 1E-6                        ; guard against a zero SD
IRES = DV - IPRED                           ; individual residual
IWRES = IRES/W                              ; individual weighted residual
Y = IPRED + W*EPS(1)                        ; observation

; --- Parameters --------------------------------------------------------------
; population PK parameters FIX (from the PK fit, run101); PD parameters estimated
; initial values (in a fitted run: the final estimates)
$THETA
3.173229 FIX                                ; THETA(1) TVCL: typical clearance (L/h)
42.116027 FIX                               ; THETA(2) TVV: typical central volume of distribution (L)
1.067257 FIX                                ; THETA(3) TVKA: typical first-order absorption rate constant (1/h)
0.15638 FIX                                 ; THETA(4) proportional residual error (SD as a fraction of IPRED)
0.023277 FIX                                ; THETA(5) additive residual error (SD, mg/L)
(0, 9.815128)                               ; THETA(6) TVE0: typical baseline response (response units)
(0, 4.002978)                               ; THETA(7) TVSLOPE: typical slope: response change per mg/L
(0, 1.006057)                               ; THETA(8) PD additive residual error (SD, response units)
$OMEGA
0.166833 FIX                                ; ETA(1) IIV CL (variance; CV ~ 41%)
0.118506 FIX                                ; ETA(2) IIV V (variance; CV ~ 34%)
0.037904                                    ; ETA(3) IIV E0 (variance; CV ~ 19%)
$SIGMA 1 FIX                                ; EPS(1): unit variance, scaled by W in $ERROR

; --- Estimation --------------------------------------------------------------
$ESTIMATION METHOD=1 INTERACTION MAXEVAL=9999 PRINT=5  ; FOCE with interaction
$COVARIANCE PRINT=E                         ; standard errors; eigenvalues

; --- Output tables (Xpose naming) --------------------------------------------
; sdtab: observations, predictions and residuals (DVID: 1 concentration, 2 response)
$TABLE ID TIME EVID MDV DV IPRED PRED RES WRES CWRES IWRES CMT DVID GROUP DOSE BLQ
       NOPRINT ONEHEADER FILE=sdtab201
; patab: individual parameters and random effects
$TABLE ID CL V KA E0 SLOPE ETA1 ETA2 ETA3
       NOPRINT ONEHEADER FIRSTONLY FILE=patab201
; cotab: covariates
$TABLE ID WT AGE SEX EGFR CRCL NOPRINT ONEHEADER FIRSTONLY FILE=cotab201
