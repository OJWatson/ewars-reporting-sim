# ewarssim

A small simulation study of reporting bias in EWARS (the WHO Early Warning, Alert and Response System) syndromic surveillance in Gaza. It simulates weekly facility-level forms in which conflict changes both the true number of cases and the share of cases that get reported, then compares four ways of estimating the true national trend. It uses no real data: the conflict series, facilities and cases are all made up.

## Install

In R, install the dependencies, then the package from this folder:

```r
install.packages(c("data.table", "mgcv", "ggplot2", "knitr", "rmarkdown", "devtools"))
devtools::install()          # or, without installing: pkgload::load_all()
```

## Where to start

Read the vignettes in `vignettes/` in this order (each takes 20-30 minutes):

1. `01-the-problem.Rmd`: what problem we are solving
2. `02-simulating-data.Rmd`: how the fake EWARS data are made
3. `03-four-estimators.Rmd`: four ways to estimate the true trend
4. `04-simulation-study.Rmd`: running and scoring a simulation study
5. `05-simulation-results.Rmd`: the full study (100 repetitions of six scenarios), how it was run and what it found

Open each file in RStudio and run the code chunks one at a time, or build them all with `devtools::build_vignettes()`.

## Analysis scripts

Run from the repository root, in order (see `analysis/README.md`):

- `analysis/01_one_example.R`: one simulated dataset per scenario, plotted against the truth (about 1 minute); saves `analysis/plots/simulation_example_awd.png`.
- `analysis/02_sim_study.R`: 20 repetitions per scenario, about 20 minutes on a laptop; writes summary tables to `analysis/data-out/`. For 100 repetitions, run each `run_chunk()` call as a separate task on a cluster.
- `analysis/03_sim_study_cluster.R`: the full study behind vignette 5 (100 repetitions per scenario as 60 tasks on the DIDE cluster); stores every repetition's scores in `inst/extdata/`.

## Layout

- `R/`: the package: `simulate.R` (making the data), `estimators.R` (the four methods), `study.R` (scoring and repeating).
- `vignettes/`: the tutorials.
- `analysis/`: the numbered scripts and their outputs.
- `inst/extdata/`: the full study's results, one row per repetition, read by vignette 5.
