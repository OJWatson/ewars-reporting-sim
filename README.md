# ewarssim

<!-- badges: start -->
[![R-CMD-check](https://github.com/OJWatson/ewars-reporting-sim/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/OJWatson/ewars-reporting-sim/actions/workflows/R-CMD-check.yaml)
[![test-coverage](https://github.com/OJWatson/ewars-reporting-sim/actions/workflows/test-coverage.yaml/badge.svg)](https://github.com/OJWatson/ewars-reporting-sim/actions/workflows/test-coverage.yaml)
<!-- badges: end -->

A simulation study of reporting bias in EWARS (the WHO Early Warning, Alert and Response System) syndromic surveillance in Gaza. Every week, health facilities report how many people they saw with each syndrome (a group of symptoms, such as acute watery diarrhoea). In conflict, the reported number can change because more people are ill, or because fewer cases get reported: facilities close, people cannot reach them, and forms go missing. `ewarssim` simulates weekly facility-level forms in which conflict changes both, then compares four ways of estimating the true national trend.

It is purely a simulation exercise and uses no real data: the conflict series, facilities and cases are all made up. Clinic-by-clinic EWARS data from Gaza are not available; the public data are the Gaza-wide weekly totals in the WHO situation reports. The study shows what those national totals can and cannot tell us, and what data would be needed to do better.

Website, with all the guides: <https://ojwatson.github.io/ewars-reporting-sim/>

## Install

```r
install.packages("remotes")
remotes::install_github("OJWatson/ewars-reporting-sim", build_vignettes = TRUE)
```

## Example

```r
library(ewarssim)

# One fake dataset where conflict cuts reporting, cuts access and raises disease
sim <- simulate_ewars(ewars_scenarios()$all, n_sites = 100, seed = 1)
head(sim$forms)    # what an analyst sees: one row per facility per week
head(sim$truth)    # what really happened

# Two of the four ways to estimate the true national trend, scored against the truth
score(est_naive(sim), sim)
score(est_site_model(sim)$est, sim)
```

## Where to start

Read the guides (vignettes) in this order, each 20-30 minutes. They are on the website, or in R with `browseVignettes("ewarssim")`:

1. What problem are we solving?
2. Simulating EWARS data
3. Four ways to estimate the true trend
4. Running a simulation study
5. Results of the full simulation study (100 repetitions of six scenarios)

## What it found

- The Gaza-wide weekly totals cannot separate a conflict effect on reporting from a conflict effect on disease: a model of the totals calls a real rise in disease a change in reporting.
- Holiday dips in reporting can be removed reliably.
- Clinic-by-clinic counts, compared with each clinic's other consultations, would separate the two, unless conflict also brings in many other visits (such as injuries). These data are not available for Gaza.

## Analysis scripts

Run from the repository root (see `analysis/README.md`):

- `analysis/01_one_example.R`: one simulated dataset per scenario, plotted against the truth (about 1 minute); saves `analysis/plots/simulation_example_awd.png`.
- `analysis/02_sim_study.R`: 20 repetitions per scenario, about 20 minutes on a laptop; writes summary tables to `analysis/data-out/`.
- `analysis/03_sim_study_cluster.R`: the full study behind vignette 5 (100 repetitions per scenario as 60 tasks on a computer cluster); stores every repetition's scores in `inst/extdata/`.

## Layout

- `R/`: the package: `simulate.R` (making the data), `estimators.R` (the four methods), `study.R` (scoring and repeating).
- `vignettes/`: the guides.
- `analysis/`: the numbered scripts and their outputs.
- `inst/extdata/`: the full study's results, one row per repetition, read by vignette 5.
- `tests/`: checks that run on every change.

## Prior work

The idea of using a series that conflict affects only through reporting as a yardstick comes from `vrcmort` (<https://github.com/OJWatson/vrcmort>), a model of under-reporting in vital registration during conflict. How to design and report the simulation study follows Morris, White and Crowther (2019), *Statistics in Medicine* 38(11):2074-2102, doi:10.1002/sim.8086.

## Licence

MIT.
