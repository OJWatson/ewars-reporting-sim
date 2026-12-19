# One simulated dataset per scenario, with the truth and each estimator's national AWD series.
# Run from the repository root.

library(ewarssim)
library(data.table)
library(ggplot2)

scenarios <- ewars_scenarios()

# Simulate one dataset per scenario and fit the four estimators
sims <- lapply(scenarios, simulate_ewars, seed = 1)
series <- rbindlist(lapply(names(scenarios), function(sc) {
  r <- run_one(sc, seed = 1)
  truth <- sims[[sc]]$truth[, .(estimator = "truth", est = sum(cases)), by = .(week_start, syndrome)]
  cbind(scenario = sc, rbind(r$series, truth, use.names = TRUE))
}))

# Divide each series by its own mean so shapes can be compared
series[, rel := est / mean(est), by = .(scenario, estimator, syndrome)]
series[, scenario := factor(scenario, names(scenarios))]

dir.create("analysis/plots", showWarnings = FALSE)
g <- ggplot(series[syndrome == "awd"], aes(week_start, rel, colour = estimator)) +
  geom_line(data = ~ .x[estimator != "truth"], linewidth = 0.4) +
  geom_line(data = ~ .x[estimator == "truth"], colour = "black", linewidth = 0.8) +
  facet_wrap(~scenario, ncol = 2) +
  labs(x = NULL, y = "Weekly AWD cases relative to the series mean", colour = "Estimator",
       title = "Simulated AWD: truth (black) and four estimators") +
  theme_bw(base_size = 9) + theme(legend.position = "bottom")
ggsave("analysis/plots/simulation_example_awd.png", g, width = 8, height = 8, dpi = 150)
