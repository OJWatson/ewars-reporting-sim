# The full simulation study behind vignette 5: 100 repetitions of each of the six scenarios.
# 600 repetitions at about 10 s each is under 2 CPU hours, so it is split into 60 cluster tasks
# of 10 repetitions (one scenario each) on the DIDE cluster with hipercow. Run interactively from
# a copy of this repository on the cluster share. Any cluster, or parallel::mclapply() on a big
# machine, works the same way: each task is just one run_chunk() call.

library(data.table)
library(hipercow)

# Set up once: R 4.5.3, and install this package from the share copy -------------------------
# hipercow_init(driver = "dide-windows", r_version = "4.5.3")
# writeLines(c("data.table", "mgcv", "local::."), "pkgdepends.txt"); hipercow_provision()

# Submit: one task per scenario and block of 10 seeds -----------------------------------------
dir.create("analysis/data-out/sim-study", recursive = TRUE, showWarnings = FALSE)
chunks <- CJ(scenario = names(ewarssim::ewars_scenarios()), first = seq(1, 100, by = 10))
# Each task runs one chunk and saves it; the task function lives in a small sources file
writeLines(c(
  "run_task <- function(scenario, first) {",
  "  saveRDS(ewarssim::run_chunk(scenario, first:(first + 9)),",
  "          sprintf('analysis/data-out/sim-study/%s_%03d.rds', scenario, first))",
  "}"), "analysis/cluster_task.R")
hipercow_environment_create(sources = "analysis/cluster_task.R")
ids <- task_create_bulk_expr(run_task(scenario, first), chunks)
fwrite(cbind(chunks, id = ids$ids), "analysis/data-out/sim-study-tasks.csv")

# Combine, once all 60 tasks have finished ----------------------------------------------------
# Every repetition is kept (not only the summaries) so the vignette can show the spread.
res <- lapply(list.files("analysis/data-out/sim-study", full.names = TRUE), readRDS)
for (k in c("score", "delta", "beta")) {
  fwrite(rbindlist(lapply(res, `[[`, k)), sprintf("inst/extdata/sim_study_%s.csv", k))
}
