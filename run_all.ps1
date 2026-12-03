# Generate the 100 PK/PD and PD benchmark projects of projects.md. Run from the pkpd folder:
#   powershell -ExecutionPolicy Bypass -File run_all.ps1
#
# nlmx is taken from the NLMX environment variable (full path of the executable)
# or from the PATH. A project is COMPLETE when its folder holds checksums.sha256,
# which nlmx writes at the very end of a run; a complete project is skipped.
# A folder without checksums.sha256 is an interrupted run: it is reported as
# INCOMPLETE and left alone (delete or move it, then run again).
# The console output of every command is kept in run_logs/ (logs/ holds the
# reference logs of the validation run and is not touched).
# Expected nlmx version: 4.24.6 (another version gives a warning). nlmx stops
# working after the expiry date of its build (exit code 13; see `nlmx --license`).
$ErrorActionPreference = 'Continue'

$script:nlmxExe = $env:NLMX
if (-not $script:nlmxExe) {
  $found = Get-Command nlmx -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($found) { $script:nlmxExe = $found.Source }
}
if (-not $script:nlmxExe -or -not (Test-Path $script:nlmxExe)) {
  Write-Host 'nlmx was not found. Put it on the PATH, or set NLMX to the full path of the executable'
  Write-Host '(for a build from source: <nlmx folder>\target\release\nlmx.exe).'
  exit 2
}
$versionText = (& $script:nlmxExe --version 2>&1 | Out-String)
if ($versionText -match 'nlmx (\d+\.\d+\.\d+)') { $version = $Matches[1] } else {
  Write-Host "'$($script:nlmxExe) --version' did not report a version (an expired build exits with code 13)."
  exit 2
}
if ($version -ne '4.24.6') {
  Write-Warning "nlmx $version is not the version of the reference run (4.24.6); results can differ."
}
Write-Host "nlmx: $($script:nlmxExe) ($version)"
function nlmx { & $script:nlmxExe @args }

New-Item -ItemType Directory -Force -Path projects, run_logs | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
$script:generated = 0; $script:skipped = 0; $script:failed = @(); $script:incomplete = @()

function Invoke-Project([string]$Name, [scriptblock]$Command) {
  $dir = "projects/$Name"
  if (Test-Path $dir) {
    if (Test-Path "$dir/checksums.sha256") {
      Write-Host "[skipped]    $Name (complete)"; $script:skipped++; return
    }
    Write-Host "[INCOMPLETE] ${Name}: the folder exists without checksums.sha256; delete or move it, then run again"
    $script:incomplete += $Name; return
  }
  $log = "run_logs/$Name.log"
  if (Test-Path $log) { $log = "run_logs/${Name}_$stamp.log" }
  Write-Host "[running]    $Name"
  & $Command 2>&1 | Out-File -FilePath $log -Encoding utf8
  $rc = $LASTEXITCODE
  if ($rc -ne 0) {
    Write-Host "  FAILED (exit code $rc); log: $log"; $script:failed += $Name
  } elseif (-not (Test-Path "$dir/checksums.sha256")) {
    Write-Host "  INCOMPLETE (exit code 0 but no checksums.sha256); log: $log"; $script:incomplete += $Name
  } else {
    $script:generated++
  }
}

Invoke-Project '001_1cmt_oral_2grp_emax_minimal' { nlmx generate --output projects/001_1cmt_oral_2grp_emax_minimal --structure 1cmt-oral --groups 2 --doses "50,100" --pd-model emax --gof-plots --author "Giulia Gunnarsson" --seed 20262001 }
Invoke-Project '002_1cmt_oral_3grp_linear' { nlmx generate --output projects/002_1cmt_oral_3grp_linear --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model linear --gof-plots --author "Oskar Quintero" --seed 20262002 }
Invoke-Project '003_1cmt_oral_3grp_sigmoid_emax' { nlmx generate --output projects/003_1cmt_oral_3grp_sigmoid_emax --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model sigmoid-emax --gof-plots --author "Selma Xu" --seed 20262003 }
Invoke-Project '004_1cmt_iv_bolus_2grp_emax' { nlmx generate --output projects/004_1cmt_iv_bolus_2grp_emax --structure 1cmt-iv --groups 2 --doses "50,100" --pd-model emax --gof-plots --author "Willem Eriksen" --seed 20262004 }
Invoke-Project '005_1cmt_infusion_3grp_emax' { nlmx generate --output projects/005_1cmt_infusion_3grp_emax --structure 1cmt-infusion --groups 3 --doses "50,100,200" --infusion-duration 2 --pd-model emax --gof-plots --author "Farid Sorensen" --seed 20262005 }
Invoke-Project '006_1cmt_oral_3grp_emax_large_n' { nlmx generate --output projects/006_1cmt_oral_3grp_emax_large_n --structure 1cmt-oral --groups 3 --group-names "Low,Mid,High" --doses "25,50,100" --subjects-per-group "60,80,100" --pd-model emax --gof-plots --author "Thandi Almeida" --seed 20262006 }
Invoke-Project '007_1cmt_oral_4grp_emax_unbalanced' { nlmx generate --output projects/007_1cmt_oral_4grp_emax_unbalanced --structure 1cmt-oral --groups 4 --doses "10,30,100,300" --subjects-per-group "12,12,24,36" --pd-model emax --gof-plots --author "Quentin Ibrahim" --seed 20262007 }
Invoke-Project '008_1cmt_oral_3grp_linear_falling' { nlmx generate --output projects/008_1cmt_oral_3grp_linear_falling --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model linear --pd-typical "E0=100,SLOPE=-8" --pd-add-error 3 --gof-plots --author "Farid Eriksen" --seed 20262008 }
Invoke-Project '009_1cmt_oral_2grp_emax_inhibition' { nlmx generate --output projects/009_1cmt_oral_2grp_emax_inhibition --structure 1cmt-oral --groups 2 --doses "50,100" --pd-model emax --pd-typical "E0=80,EMAX=-40,EC50=0.8" --pd-add-error 2 --gof-plots --author "Joaquin Takahashi" --seed 20262009 }
Invoke-Project '010_1cmt_oral_3grp_emax_proportional_error' { nlmx generate --output projects/010_1cmt_oral_3grp_emax_proportional_error --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model emax --pd-error proportional --pd-prop-error 12 --gof-plots --author "Yusuf Xu" --seed 20262010 }
Invoke-Project '011_1cmt_oral_3grp_emax_combined_error' { nlmx generate --output projects/011_1cmt_oral_3grp_emax_combined_error --structure 1cmt-oral --groups 3 --doses "25,50,100" --prop-error 20 --pd-model emax --pd-error combined --pd-prop-error 8 --pd-add-error 1 --gof-plots --author "Joaquin Papadakis" --seed 20262011 }
Invoke-Project '012_1cmt_oral_3grp_sigmoid_steep' { nlmx generate --output projects/012_1cmt_oral_3grp_sigmoid_steep --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model sigmoid-emax --pd-typical "EC50=1.5,HILL=4" --gof-plots --author "Lotte Nakagawa" --seed 20262012 }
Invoke-Project '013_1cmt_oral_3grp_emax_high_pd_iiv' { nlmx generate --output projects/013_1cmt_oral_3grp_emax_high_pd_iiv --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model emax --pd-iiv "E0=35,EC50=60" --gof-plots --author "Jamal Fontana" --seed 20262013 }
Invoke-Project '014_1cmt_oral_3grp_emax_sparse_response' { nlmx generate --output projects/014_1cmt_oral_3grp_emax_sparse_response --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model emax --pd-sample-times "0,2,6,24" --gof-plots --author "Giulia Dubois" --seed 20262014 }
Invoke-Project '015_1cmt_oral_3grp_biophase' { nlmx generate --output projects/015_1cmt_oral_3grp_biophase --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model biophase --gof-plots --author "Noemi Dubois" --seed 20262015 }
Invoke-Project '016_1cmt_oral_3grp_biophase_slow_ke0' { nlmx generate --output projects/016_1cmt_oral_3grp_biophase_slow_ke0 --structure 1cmt-oral --groups 3 --doses "50,100,200" --sample-times "1,2,4,8,12,24,48,72" --pd-model biophase --pd-typical "KE0=0.05" --pd-sample-times "0,2,4,8,12,24,36,48,72" --gof-plots --author "Eleni Lopez" --seed 20262016 }
Invoke-Project '017_1cmt_oral_3grp_biophase_fast_ke0' { nlmx generate --output projects/017_1cmt_oral_3grp_biophase_fast_ke0 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model biophase --pd-typical "KE0=3" --gof-plots --author "Leandro Dubois" --seed 20262017 }
Invoke-Project '018_1cmt_iv_bolus_3grp_biophase' { nlmx generate --output projects/018_1cmt_iv_bolus_3grp_biophase --structure 1cmt-iv --groups 3 --doses "50,100,200" --pd-model biophase --sample-times "0.25,0.5,1,2,4,6,8,12,24" --pd-sample-times "0,0.25,0.5,1,2,4,6,8,12,24" --gof-plots --author "Katarina Salazar" --seed 20262018 }
Invoke-Project '019_1cmt_infusion_3grp_biophase' { nlmx generate --output projects/019_1cmt_infusion_3grp_biophase --structure 1cmt-infusion --groups 3 --doses "100,200,400" --infusion-duration 3 --pd-model biophase --gof-plots --author "Magnus Nakagawa" --seed 20262019 }
Invoke-Project '020_2cmt_iv_bolus_3grp_biophase' { nlmx generate --output projects/020_2cmt_iv_bolus_3grp_biophase --structure 2cmt-iv --groups 3 --doses "50,100,200" --pd-model biophase --pd-typical "KE0=0.5" --gof-plots --author "Malika Sorensen" --seed 20262020 }
Invoke-Project '021_1cmt_oral_3grp_biophase_ke0_iiv' { nlmx generate --output projects/021_1cmt_oral_3grp_biophase_ke0_iiv --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model biophase --pd-iiv "KE0=50,EC50=30,E0=20" --gof-plots --author "Kiran Jovanovic" --seed 20262021 }
Invoke-Project '022_1cmt_oral_4grp_biophase_inhibition' { nlmx generate --output projects/022_1cmt_oral_4grp_biophase_inhibition --structure 1cmt-oral --groups 4 --doses "25,50,100,200" --pd-model biophase --pd-typical "E0=100,EMAX=-60,EC50=1.2,KE0=0.25" --pd-error proportional --pd-prop-error 8 --gof-plots --author "Teodor Torres" --seed 20262022 }
Invoke-Project '023_1cmt_oral_3grp_idr1' { nlmx generate --output projects/023_1cmt_oral_3grp_idr1 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr1 --gof-plots --author "Yusuf Oyelaran" --seed 20262023 }
Invoke-Project '024_1cmt_oral_4grp_idr1_qd_7days' { nlmx generate --output projects/024_1cmt_oral_4grp_idr1_qd_7days --structure 1cmt-oral --groups 4 --doses "25,50,100,200" --n-doses 7 --dose-interval 24 --pd-model idr1 --pd-sample-times "0,2,4,8,12,24" --gof-plots --author "Noemi Weiss" --seed 20262024 }
Invoke-Project '025_1cmt_infusion_3grp_idr1_slow_turnover' { nlmx generate --output projects/025_1cmt_infusion_3grp_idr1_slow_turnover --structure 1cmt-infusion --groups 3 --doses "100,200,400" --infusion-duration 2 --sample-times "1,2,4,8,12,24,48,72" --pd-model idr1 --pd-typical "KOUT=0.05" --pd-sample-times "0,4,8,12,24,48,72,96" --gof-plots --author "Rhea Banerjee" --seed 20262025 }
Invoke-Project '026_2cmt_oral_3grp_idr1_potent' { nlmx generate --output projects/026_2cmt_oral_3grp_idr1_potent --structure 2cmt-oral --groups 3 --doses "25,50,100" --pd-model idr1 --pd-typical "IC50=0.3,IMAX=0.95" --gof-plots --author "Jasmin Lindqvist" --seed 20262026 }
Invoke-Project '027_1cmt_oral_3grp_idr2' { nlmx generate --output projects/027_1cmt_oral_3grp_idr2 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr2 --gof-plots --author "Gideon Lopez" --seed 20262027 }
Invoke-Project '028_1cmt_oral_4grp_idr2_qd_7days' { nlmx generate --output projects/028_1cmt_oral_4grp_idr2_qd_7days --structure 1cmt-oral --groups 4 --doses "25,50,100,200" --n-doses 7 --dose-interval 24 --pd-model idr2 --pd-sample-times "0,2,4,8,12,24" --gof-plots --author "Dominik Nakagawa" --seed 20262028 }
Invoke-Project '029_1cmt_infusion_3grp_idr2_fast_turnover' { nlmx generate --output projects/029_1cmt_infusion_3grp_idr2_fast_turnover --structure 1cmt-infusion --groups 3 --doses "100,200,400" --infusion-duration 1 --sample-times "0.5,1,1.5,2,3,4,6,8,12" --pd-model idr2 --pd-typical "KOUT=0.5" --pd-sample-times "0,0.5,1,1.5,2,3,4,6,8,12" --gof-plots --author "Aiko Weiss" --seed 20262029 }
Invoke-Project '030_2cmt_iv_bolus_3grp_idr2' { nlmx generate --output projects/030_2cmt_iv_bolus_3grp_idr2 --structure 2cmt-iv --groups 3 --doses "50,100,200" --pd-model idr2 --gof-plots --author "Beatriz Gomez" --seed 20262030 }
Invoke-Project '031_1cmt_oral_3grp_idr3' { nlmx generate --output projects/031_1cmt_oral_3grp_idr3 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr3 --gof-plots --author "Aiko Quintero" --seed 20262031 }
Invoke-Project '032_1cmt_oral_4grp_idr3_qd_7days' { nlmx generate --output projects/032_1cmt_oral_4grp_idr3_qd_7days --structure 1cmt-oral --groups 4 --doses "25,50,100,200" --n-doses 7 --dose-interval 24 --pd-model idr3 --pd-sample-times "0,2,4,8,12,24" --gof-plots --author "Malika Teixeira" --seed 20262032 }
Invoke-Project '033_1cmt_oral_3grp_idr3_high_emax' { nlmx generate --output projects/033_1cmt_oral_3grp_idr3_high_emax --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model idr3 --pd-typical "EMAX=5,EC50=0.6" --gof-plots --author "Teodor Kimura" --seed 20262033 }
Invoke-Project '034_2cmt_oral_3grp_idr3' { nlmx generate --output projects/034_2cmt_oral_3grp_idr3 --structure 2cmt-oral --groups 3 --doses "50,100,200" --pd-model idr3 --gof-plots --author "Freya Sorensen" --seed 20262034 }
Invoke-Project '035_1cmt_oral_3grp_idr4' { nlmx generate --output projects/035_1cmt_oral_3grp_idr4 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr4 --gof-plots --author "Ulrich Maldonado" --seed 20262035 }
Invoke-Project '036_1cmt_oral_4grp_idr4_qd_7days' { nlmx generate --output projects/036_1cmt_oral_4grp_idr4_qd_7days --structure 1cmt-oral --groups 4 --doses "25,50,100,200" --n-doses 7 --dose-interval 24 --pd-model idr4 --pd-sample-times "0,2,4,8,12,24" --gof-plots --author "Jasmin Rasmussen" --seed 20262036 }
Invoke-Project '037_1cmt_infusion_3grp_idr4' { nlmx generate --output projects/037_1cmt_infusion_3grp_idr4 --structure 1cmt-infusion --groups 3 --doses "100,200,400" --infusion-duration 2 --pd-model idr4 --gof-plots --author "Renata Chaudhry" --seed 20262037 }
Invoke-Project '038_1cmt_oral_3grp_idr4_sparse_response' { nlmx generate --output projects/038_1cmt_oral_3grp_idr4_sparse_response --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr4 --pd-sample-times "0,4,12,24" --gof-plots --author "Odalys Dubois" --seed 20262038 }
Invoke-Project '039_2cmt_oral_3grp_emax' { nlmx generate --output projects/039_2cmt_oral_3grp_emax --structure 2cmt-oral --groups 3 --doses "50,100,200" --pd-model emax --gof-plots --author "Freya Papadakis" --seed 20262039 }
Invoke-Project '040_2cmt_iv_bolus_3grp_sigmoid_emax' { nlmx generate --output projects/040_2cmt_iv_bolus_3grp_sigmoid_emax --structure 2cmt-iv --groups 3 --doses "25,50,100" --pd-model sigmoid-emax --gof-plots --author "Sanjay Salazar" --seed 20262040 }
Invoke-Project '041_2cmt_infusion_3grp_emax' { nlmx generate --output projects/041_2cmt_infusion_3grp_emax --structure 2cmt-infusion --groups 3 --doses "50,100,200" --pd-model emax --gof-plots --author "Farid Kimura" --seed 20262041 }
Invoke-Project '042_3cmt_iv_bolus_3grp_emax' { nlmx generate --output projects/042_3cmt_iv_bolus_3grp_emax --structure 3cmt-iv --groups 3 --doses "50,100,200" --pd-model emax --gof-plots --author "Beatriz Yamamoto" --seed 20262042 }
Invoke-Project '043_3cmt_oral_3grp_linear' { nlmx generate --output projects/043_3cmt_oral_3grp_linear --structure 3cmt-oral --groups 3 --doses "50,100,200" --pd-model linear --gof-plots --author "Willem Valdez" --seed 20262043 }
Invoke-Project '044_1cmt_oral_lag_3grp_emax' { nlmx generate --output projects/044_1cmt_oral_lag_3grp_emax --structure 1cmt-oral-lag --groups 3 --doses "50,100,200" --typical "CL=3.5,V=40,KA=1.2,ALAG=0.75" --pd-model emax --gof-plots --author "Malika Ivanova" --seed 20262044 }
Invoke-Project '045_2cmt_oral_lag_ode_3grp_emax' { nlmx generate --output projects/045_2cmt_oral_lag_ode_3grp_emax --structure 2cmt-oral-lag --ode --groups 3 --doses "50,100,200" --pd-model emax --gof-plots --author "Marek Silva" --seed 20262045 }
Invoke-Project '046_1cmt_oral_4grp_emax_covariates' { nlmx generate --output projects/046_1cmt_oral_4grp_emax_covariates --structure 1cmt-oral --groups 4 --doses "25,50,100,200" --pd-model emax --effects "CL~WT=0.75,V~WT=1,CL~EGFR=0.6,CL~SEX=0.8" --covariate-model --gof-plots --author "Jamal Zhou" --seed 20262046 }
Invoke-Project '047_2cmt_oral_3grp_emax_bid_14doses' { nlmx generate --output projects/047_2cmt_oral_3grp_emax_bid_14doses --structure 2cmt-oral --groups 3 --doses "50,100,200" --n-doses 14 --dose-interval 12 --sample-times "0.5,1,2,3,4,6,8,12" --pd-model emax --pd-sample-times "0,1,2,4,8,12" --gof-plots --author "Giulia Torres" --seed 20262047 }
Invoke-Project '048_1cmt_oral_4grp_emax_blq' { nlmx generate --output projects/048_1cmt_oral_4grp_emax_blq --structure 1cmt-oral --groups 4 --doses "10,25,50,100" --lloq 0.1 --pd-model emax --gof-plots --author "Olivia Abbasi" --seed 20262048 }
Invoke-Project '049_1cmt_oral_3grp_emax_simultaneous' { nlmx generate --output projects/049_1cmt_oral_3grp_emax_simultaneous --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model emax --pd-fit simultaneous --gof-plots --author "Amara Aguilar" --seed 20262053 }
Invoke-Project '050_1cmt_oral_3grp_biophase_simultaneous' { nlmx generate --output projects/050_1cmt_oral_3grp_biophase_simultaneous --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model biophase --pd-fit simultaneous --gof-plots --author "Gideon Lindqvist" --seed 20262015 }
Invoke-Project '051_1cmt_oral_3grp_idr1_simultaneous' { nlmx generate --output projects/051_1cmt_oral_3grp_idr1_simultaneous --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr1 --pd-fit simultaneous --gof-plots --author "Quentin Yamamoto" --seed 20262023 }
Invoke-Project '052_1cmt_oral_3grp_sigmoid_simultaneous' { nlmx generate --output projects/052_1cmt_oral_3grp_sigmoid_simultaneous --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model sigmoid-emax --pd-fit simultaneous --gof-plots --author "Dalia Oyelaran" --seed 20262003 }
Invoke-Project '053_1cmt_oral_3grp_emax_fo' { nlmx generate --output projects/053_1cmt_oral_3grp_emax_fo --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model emax --approximation fo --gof-plots --author "Delphine Maldonado" --seed 20262053 }
Invoke-Project '054_1cmt_oral_3grp_emax_foce' { nlmx generate --output projects/054_1cmt_oral_3grp_emax_foce --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model emax --approximation foce --gof-plots --author "Noemi Nakagawa" --seed 20262053 }
Invoke-Project '055_1cmt_oral_3grp_emax_laplace' { nlmx generate --output projects/055_1cmt_oral_3grp_emax_laplace --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model emax --approximation laplace --gof-plots --author "Kiran Marino" --seed 20262053 }
Invoke-Project '056_1cmt_oral_3grp_emax_saem' { nlmx generate --output projects/056_1cmt_oral_3grp_emax_saem --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model emax --approximation saem --gof-plots --author "Dominik Almeida" --seed 20262053 }
Invoke-Project '057_1cmt_oral_3grp_emax_idr1' { nlmx generate --output projects/057_1cmt_oral_3grp_emax_idr1 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model "emax,idr1" --pd-typical "EC50=2,BASE=50,IC50=0.5" --pd-error "additive,proportional" --gof-plots --author "Dominik Chaudhry" --seed 20262057 }
Invoke-Project '058_1cmt_oral_3grp_linear_idr3' { nlmx generate --output projects/058_1cmt_oral_3grp_linear_idr3 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model "linear,idr3" --pd-typical "BASE=80,EMAX=1.5" --pd-error "additive,proportional" --gof-plots --author "Noemi Abbasi" --seed 20262058 }
Invoke-Project '059_1cmt_oral_3grp_emax_biophase' { nlmx generate --output projects/059_1cmt_oral_3grp_emax_biophase --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model "emax,biophase" --pd-typical "E0_2=10,EMAX_2=20,EC50_2=1,E0_3=60,EMAX_3=-30,EC50_3=0.8,KE0=0.2" --pd-error "additive,additive" --gof-plots --author "Soren Almeida" --seed 20262059 }
Invoke-Project '060_1cmt_oral_3grp_sigmoid_idr2' { nlmx generate --output projects/060_1cmt_oral_3grp_sigmoid_idr2 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model "sigmoid-emax,idr2" --pd-error "additive,proportional" --gof-plots --author "Quentin Pereira" --seed 20262060 }
Invoke-Project '061_1cmt_oral_3grp_emax_idr1_idr3' { nlmx generate --output projects/061_1cmt_oral_3grp_emax_idr1_idr3 --structure 1cmt-oral --groups 3 --doses "50,100,200" --subjects 90 --pd-model "emax,idr1,idr3" --pd-typical "BASE_3=50,KOUT_3=0.15,BASE_4=100,KOUT_4=0.2,EC50_2=2,EC50_4=1.5" --pd-error "additive,proportional,proportional" --gof-plots --author "Odalys Xu" --seed 20262061 }
Invoke-Project '062_1cmt_oral_3grp_four_turnover_models' { nlmx generate --output projects/062_1cmt_oral_3grp_four_turnover_models --structure 1cmt-oral --groups 3 --doses "50,100,200" --subjects 60 --pd-model "idr1,idr2,idr3,idr4" --pd-error proportional --gof-plots --author "Yusuf Aguilar" --seed 20262062 }
Invoke-Project '063_2cmt_infusion_3grp_emax_biophase_idr4' { nlmx generate --output projects/063_2cmt_infusion_3grp_emax_biophase_idr4 --structure 2cmt-infusion --groups 3 --doses "50,100,200" --subjects 90 --pd-model "emax,biophase,idr4" --pd-typical "E0_2=10,EMAX_2=20,EC50_2=1,E0_3=60,EMAX_3=-30,EC50_3=0.8,KE0=0.3,EMAX_4=2,EC50_4=1.5" --pd-error "additive,additive,proportional" --gof-plots --author "Odalys Castillo" --seed 20262063 }
Invoke-Project '064_1cmt_oral_3grp_emax_idr1_simultaneous' { nlmx generate --output projects/064_1cmt_oral_3grp_emax_idr1_simultaneous --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model "emax,idr1" --pd-typical "EC50=2,BASE=50,IC50=0.5" --pd-error "additive,proportional" --pd-fit simultaneous --gof-plots --author "Odalys Banerjee" --seed 20262064 }
Invoke-Project '065_phase1_sad_2cmt_oral_6grp_biophase' { nlmx generate --output projects/065_phase1_sad_2cmt_oral_6grp_biophase --structure 2cmt-oral --groups 6 --group-names "10mg,25mg,50mg,100mg,200mg,400mg" --doses "10,25,50,100,200,400" --subjects-per-group 8 --pd-model biophase --pd-typical "E0=10,EMAX=25,EC50=1.5,KE0=0.4" --gof-plots --author "Zainab Ibrahim" --seed 20262065 }
Invoke-Project '066_phase1_mad_1cmt_oral_5grp_idr1' { nlmx generate --output projects/066_phase1_mad_1cmt_oral_5grp_idr1 --structure 1cmt-oral --groups 5 --doses "25,50,100,150,200" --subjects-per-group 10 --n-doses 7 --dose-interval 24 --pd-model idr1 --pd-sample-times "0,2,4,8,12,24" --gof-plots --author "Lotte Fontana" --seed 20262066 }
Invoke-Project '067_icu_sedation_1cmt_infusion_4grp_biophase' { nlmx generate --output projects/067_icu_sedation_1cmt_infusion_4grp_biophase --structure 1cmt-infusion --groups 4 --doses "100,200,300,400" --infusion-duration 2 --typical "CL=12,V=55" --sample-times "0.5,1,2,3,4,6,8,12" --pd-model biophase --pd-typical "E0=5,EMAX=80,EC50=3,KE0=0.5" --pd-add-error 4 --pd-sample-times "0,0.5,1,2,3,4,6,8,12" --gof-plots --author "Xavier Chaudhry" --seed 20262067 }
Invoke-Project '068_hypertension_1cmt_oral_4grp_emax_bp' { nlmx generate --output projects/068_hypertension_1cmt_oral_4grp_emax_bp --structure 1cmt-oral --groups 4 --doses "5,10,20,40" --typical "CL=6,V=90,KA=1" --n-doses 14 --dose-interval 24 --sample-times "1,2,4,6,8,12,24" --prop-error 15 --add-error 0.005 --pd-model emax --pd-typical "E0=155,EMAX=-35,EC50=0.15" --pd-add-error 4 --pd-sample-times "0,2,4,8,24" --gof-plots --author "Katarina Varga" --seed 20262068 }
Invoke-Project '069_mab_q3w_2cmt_infusion_3grp_idr1' { nlmx generate --output projects/069_mab_q3w_2cmt_infusion_3grp_idr1 --structure 2cmt-infusion --groups 3 --doses "100,200,400" --infusion-duration 1 --typical "CL=0.02,V=3,Q=0.03,VP=2.5" --n-doses 4 --dose-interval 504 --sample-times "1,24,72,168,336,504" --pd-model idr1 --pd-typical "BASE=100,KOUT=0.02,IMAX=0.9,IC50=5" --pd-sample-times "0,24,72,168,336,504" --gof-plots --author "Rafael Andrade" --seed 20262069 }
Invoke-Project '070_pkpd_2cmt_oral_6grp_everything' { nlmx generate --output projects/070_pkpd_2cmt_oral_6grp_everything --structure 2cmt-oral --groups 6 --group-names "A,B,C,D,E,F" --doses "10,20,40,80,160,320" --subjects-per-group "15,15,20,20,25,25" --n-doses 3 --dose-interval 24 --sparse-samples 5 --lloq 0.05 --typical "CL=4,V=40,Q=4,VP=60,KA=1.3" --iiv "CL=35,V=25,KA=45,Q=25,VP=30" --prop-error 18 --add-error 0.01 --effects "CL~WT=0.75,V~WT=1,CL~EGFR=0.5,KA~AGE=-0.2" --covariate-model --pd-model idr3 --pd-typical "EMAX=3,EC50=1.2" --pd-sample-times "0,2,4,8,12,24" --plot-format both --gof-plots --author "Malika Fontana" --seed 20262070 }
Invoke-Project '071_pd_only_1cmt_oral_2grp_emax' { nlmx generate --output projects/071_pd_only_1cmt_oral_2grp_emax --structure 1cmt-oral --groups 2 --doses "50,100" --pd-model emax --pd-only --gof-plots --author "Rafael Sandhu" --seed 20262071 }
Invoke-Project '072_pd_only_1cmt_oral_3grp_linear' { nlmx generate --output projects/072_pd_only_1cmt_oral_3grp_linear --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model linear --pd-only --gof-plots --author "Vera Oyelaran" --seed 20262072 }
Invoke-Project '073_pd_only_1cmt_oral_3grp_sigmoid_emax' { nlmx generate --output projects/073_pd_only_1cmt_oral_3grp_sigmoid_emax --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model sigmoid-emax --pd-only --gof-plots --author "Ulrich Eriksen" --seed 20262073 }
Invoke-Project '074_pd_only_1cmt_iv_bolus_3grp_emax' { nlmx generate --output projects/074_pd_only_1cmt_iv_bolus_3grp_emax --structure 1cmt-iv --groups 3 --doses "50,100,200" --pd-model emax --pd-only --gof-plots --author "Gideon Ueda" --seed 20262074 }
Invoke-Project '075_pd_only_1cmt_infusion_3grp_emax' { nlmx generate --output projects/075_pd_only_1cmt_infusion_3grp_emax --structure 1cmt-infusion --groups 3 --doses "50,100,200" --infusion-duration 2 --pd-model emax --pd-only --gof-plots --author "Isidora Garner" --seed 20262075 }
Invoke-Project '076_pd_only_2cmt_oral_3grp_emax' { nlmx generate --output projects/076_pd_only_2cmt_oral_3grp_emax --structure 2cmt-oral --groups 3 --doses "50,100,200" --pd-model emax --pd-only --gof-plots --author "Renata Dubois" --seed 20262076 }
Invoke-Project '077_pd_only_1cmt_oral_3grp_biophase' { nlmx generate --output projects/077_pd_only_1cmt_oral_3grp_biophase --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model biophase --pd-only --gof-plots --author "Jamal Pereira" --seed 20262077 }
Invoke-Project '078_pd_only_1cmt_iv_bolus_3grp_biophase_slow' { nlmx generate --output projects/078_pd_only_1cmt_iv_bolus_3grp_biophase_slow --structure 1cmt-iv --groups 3 --doses "50,100,200" --pd-model biophase --pd-typical "KE0=0.1" --pd-sample-times "0,1,2,4,8,12,24,36,48" --pd-only --gof-plots --author "Lotte Dubois" --seed 20262078 }
Invoke-Project '079_pd_only_2cmt_infusion_3grp_biophase' { nlmx generate --output projects/079_pd_only_2cmt_infusion_3grp_biophase --structure 2cmt-infusion --groups 3 --doses "100,200,400" --infusion-duration 2 --pd-model biophase --pd-only --gof-plots --author "Xavier Valdez" --seed 20262079 }
Invoke-Project '080_pd_only_1cmt_oral_4grp_emax_proportional' { nlmx generate --output projects/080_pd_only_1cmt_oral_4grp_emax_proportional --structure 1cmt-oral --groups 4 --doses "10,30,100,300" --pd-model emax --pd-error proportional --pd-prop-error 12 --pd-only --gof-plots --author "Gideon Chaudhry" --seed 20262080 }
Invoke-Project '081_pd_only_1cmt_oral_3grp_emax_qd_7days' { nlmx generate --output projects/081_pd_only_1cmt_oral_3grp_emax_qd_7days --structure 1cmt-oral --groups 3 --doses "25,50,100" --n-doses 7 --dose-interval 24 --pd-model emax --pd-sample-times "0,2,4,8,12,24" --pd-only --gof-plots --author "Jamal Gunnarsson" --seed 20262081 }
Invoke-Project '082_pd_only_1cmt_oral_3grp_emax_simultaneous' { nlmx generate --output projects/082_pd_only_1cmt_oral_3grp_emax_simultaneous --structure 1cmt-oral --groups 3 --doses "25,50,100" --pd-model emax --pd-fit simultaneous --pd-only --gof-plots --author "Nikolai Ivanova" --seed 20262082 }
Invoke-Project '083_pd_only_1cmt_oral_3grp_idr1' { nlmx generate --output projects/083_pd_only_1cmt_oral_3grp_idr1 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr1 --pd-only --gof-plots --author "Mei Almeida" --seed 20262083 }
Invoke-Project '084_pd_only_1cmt_oral_3grp_idr2' { nlmx generate --output projects/084_pd_only_1cmt_oral_3grp_idr2 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr2 --pd-only --gof-plots --author "Dalia Papadakis" --seed 20262084 }
Invoke-Project '085_pd_only_1cmt_oral_3grp_idr3' { nlmx generate --output projects/085_pd_only_1cmt_oral_3grp_idr3 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr3 --pd-only --gof-plots --author "Thandi Castillo" --seed 20262085 }
Invoke-Project '086_pd_only_1cmt_oral_3grp_idr4' { nlmx generate --output projects/086_pd_only_1cmt_oral_3grp_idr4 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr4 --pd-only --gof-plots --author "Vikram Oyelaran" --seed 20262086 }
Invoke-Project '087_pd_only_2cmt_infusion_3grp_idr1' { nlmx generate --output projects/087_pd_only_2cmt_infusion_3grp_idr1 --structure 2cmt-infusion --groups 3 --doses "50,100,200" --pd-model idr1 --pd-only --gof-plots --author "Hana Bianchi" --seed 20262087 }
Invoke-Project '088_pd_only_1cmt_oral_4grp_idr3_qd_7days' { nlmx generate --output projects/088_pd_only_1cmt_oral_4grp_idr3_qd_7days --structure 1cmt-oral --groups 4 --doses "25,50,100,200" --n-doses 7 --dose-interval 24 --pd-model idr3 --pd-sample-times "0,2,4,8,12,24" --pd-only --gof-plots --author "Selma Andrade" --seed 20262088 }
Invoke-Project '089_pd_only_1cmt_infusion_3grp_idr2' { nlmx generate --output projects/089_pd_only_1cmt_infusion_3grp_idr2 --structure 1cmt-infusion --groups 3 --doses "100,200,400" --infusion-duration 2 --pd-model idr2 --pd-only --gof-plots --author "Eleni Chaudhry" --seed 20262089 }
Invoke-Project '090_pd_only_1cmt_oral_3grp_idr4_sparse' { nlmx generate --output projects/090_pd_only_1cmt_oral_3grp_idr4_sparse --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model idr4 --pd-sample-times "0,4,12,24" --pd-only --gof-plots --author "Aiko Chaudhry" --seed 20262090 }
Invoke-Project '091_dose_response_emax_4grp' { nlmx generate --output projects/091_dose_response_emax_4grp --pd-model emax --pd-only --pd-input dose --subjects 80 --gof-plots --author "Vera Valdez" --seed 20262091 }
Invoke-Project '092_dose_response_linear_4grp' { nlmx generate --output projects/092_dose_response_linear_4grp --pd-model linear --pd-only --pd-input dose --subjects 80 --gof-plots --author "Rafael Maldonado" --seed 20262092 }
Invoke-Project '093_dose_response_sigmoid_emax_4grp' { nlmx generate --output projects/093_dose_response_sigmoid_emax_4grp --pd-model sigmoid-emax --pd-only --pd-input dose --subjects 80 --gof-plots --author "Dominik Barros" --seed 20262093 }
Invoke-Project '094_dose_response_emax_6grp' { nlmx generate --output projects/094_dose_response_emax_6grp --groups 6 --doses "1,3,10,30,100,300" --subjects-per-group 15 --pd-model emax --pd-only --pd-input dose --gof-plots --author "Darius Marino" --seed 20262094 }
Invoke-Project '095_dose_response_emax_falling' { nlmx generate --output projects/095_dose_response_emax_falling --pd-model emax --pd-only --pd-input dose --subjects 80 --pd-typical "E0=100,EMAX=-50,ED50=40" --pd-add-error 3 --pd-sample-times 24 --gof-plots --author "Selma Abbasi" --seed 20262095 }
Invoke-Project '096_dose_response_sigmoid_large_n' { nlmx generate --output projects/096_dose_response_sigmoid_large_n --groups 6 --doses "5,15,50,150,450,1350" --subjects 300 --pd-model sigmoid-emax --pd-only --pd-input dose --pd-typical "ED50=120,HILL=1.5" --pd-sample-times 24 --gof-plots --author "Ulrich Sandhu" --seed 20262096 }
Invoke-Project '097_pd_only_1cmt_oral_3grp_emax_idr1' { nlmx generate --output projects/097_pd_only_1cmt_oral_3grp_emax_idr1 --structure 1cmt-oral --groups 3 --doses "50,100,200" --pd-model "emax,idr1" --pd-typical "EC50=2,BASE=50,IC50=0.5" --pd-error "additive,proportional" --pd-only --gof-plots --author "Zainab Salazar" --seed 20262097 }
Invoke-Project '098_dose_response_emax_linear_two_endpoints' { nlmx generate --output projects/098_dose_response_emax_linear_two_endpoints --pd-model "emax,linear" --pd-only --pd-input dose --subjects 80 --pd-typical "ED50=40,E0_3=20,SLOPE=0.05" --gof-plots --author "Joaquin Hartmann" --seed 20262098 }
Invoke-Project '099_phase2_dose_ranging_6grp_sigmoid' { nlmx generate --output projects/099_phase2_dose_ranging_6grp_sigmoid --groups 6 --group-names "A,B,C,D,E,F" --doses "5,15,50,150,300,450" --subjects-per-group 40 --pd-model sigmoid-emax --pd-only --pd-input dose --pd-typical "ED50=80,HILL=2" --pd-error proportional --pd-prop-error 10 --pd-sample-times 24 --gof-plots --author "Rhea Valdez" --seed 20262099 }
Invoke-Project '100_pd_only_2cmt_oral_lag_ode_6grp_everything' { nlmx generate --output projects/100_pd_only_2cmt_oral_lag_ode_6grp_everything --structure 2cmt-oral-lag --ode --groups 6 --group-names "A,B,C,D,E,F" --doses "10,20,40,80,160,320" --subjects-per-group "15,15,20,20,25,25" --n-doses 3 --dose-interval 24 --typical "CL=4,V=40,Q=4,VP=60,KA=1.3,ALAG=0.4" --iiv "CL=35,V=25,KA=45,Q=25,VP=30" --pd-model idr4 --pd-sample-times "0,2,4,8,12,24" --pd-only --plot-format both --gof-plots --author "Leandro Aguilar" --seed 20262100 }

Write-Host ''
Write-Host "generated: $($script:generated)   skipped (complete): $($script:skipped)   incomplete: $($script:incomplete.Count)   failed: $($script:failed.Count)"
if ($script:failed.Count -gt 0 -or $script:incomplete.Count -gt 0) {
  if ($script:failed.Count -gt 0) { Write-Host "Failed: $($script:failed -join ', ')" }
  if ($script:incomplete.Count -gt 0) { Write-Host "Incomplete: $($script:incomplete -join ', ')" }
  Write-Host 'Logs are in run_logs/. Delete or move a failed or incomplete project folder before running again.'
  exit 1
}
Write-Host 'All 100 projects are complete.'
