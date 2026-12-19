# Simulation study: repeated datasets per scenario, each scored for the four estimators.
# Run from the repository root. About 10 s per repetition, so 20 repetitions x 6 scenarios takes
# roughly 20 minutes on a laptop; set reps <- 2 for a quick test. For 100 repetitions, send each
# run_chunk() call to a cluster as its own task (the same code, nothing else changes).

library(ewarssim)
library(data.table)

reps <- 20
n_sites <- 100

# One chunk of repetitions per scenario
res <- lapply(names(ewars_scenarios()), function(sc) run_chunk(sc, seeds = 1:reps, n_sites = n_sites))
tab <- summarise_study(res)

dir.create("analysis/data-out", showWarnings = FALSE)
fwrite(tab$series_error, "analysis/data-out/sim_study_series_error.csv")
fwrite(tab$disease_effect, "analysis/data-out/sim_study_disease_effect.csv")
fwrite(tab$reporting_effect, "analysis/data-out/sim_study_national_reporting_effect.csv")
