# Running and scoring the simulation study.

#' Error of an estimated national series
#'
#' Takes log(estimate / truth) each week, subtracts each syndrome's average
#' (so only the shape over time is judged, not the level) and returns the
#' root mean square. Zero means the estimate tracks the truth exactly. For
#' small errors the value is roughly the typical percentage error divided by 100.
#'
#' @param est A national series: `week_start`, `syndrome`, `est`.
#' @param sim Output of [simulate_ewars()].
#' @return A data.table with `syndrome` and `rmse`.
#' @export
score <- function(est, sim) {
  # True national cases per week and syndrome
  tru <- sim$truth[, .(truth = sum(cases)), by = .(week_start, syndrome)]

  # Log ratio of estimate to truth, with the syndrome mean removed
  d <- tru[est, on = c("week_start", "syndrome")]
  d[, lr := log(est) - log(truth)]
  d[, lr := lr - mean(lr), by = syndrome]

  # Root mean square
  d[, .(rmse = sqrt(mean(lr^2))), by = syndrome]
}

#' Simulate one dataset, fit all four estimators and score them
#'
#' @param scenario Name of a scenario in [ewars_scenarios()].
#' @param seed Random seed.
#' @param n_sites Number of facilities.
#' @return A list: `score` (error of each estimator), `delta` (site model's conflict effect on
#'   disease against the truth), `beta` (national model's reporting effects) and `series` (the
#'   estimated national series).
#' @export
run_one <- function(scenario, seed, n_sites = 100) {
  par <- ewars_scenarios()[[scenario]]

  # Fake data, then the four estimators
  sim <- simulate_ewars(par, seed = seed, n_sites = n_sites)
  sm <- est_site_model(sim)
  nm <- est_national_model(sim)
  ests <- list(naive = est_naive(sim), completeness = est_completeness(sim),
               site_model = sm$est, national_model = nm$est)

  # Collect everything with the scenario and seed attached
  list(
    delta = cbind(scenario = scenario, seed = seed, sm$delta, truth = par$delta),
    beta = cbind(scenario = scenario, seed = seed, nm$beta),
    score = rbindlist(lapply(names(ests), function(e)
      cbind(scenario = scenario, seed = seed, estimator = e, score(ests[[e]], sim)))),
    series = rbindlist(lapply(names(ests), function(e) cbind(estimator = e, ests[[e]]))))
}

#' Run several repetitions of one scenario
#'
#' Suitable as one task on a cluster.
#'
#' @param scenario Name of a scenario in [ewars_scenarios()].
#' @param seeds Vector of seeds, one repetition each.
#' @param n_sites Number of facilities.
#' @return A list of three tables stacked over seeds: `score`, `delta` and `beta`.
#' @export
run_chunk <- function(scenario, seeds, n_sites = 100) {
  res <- lapply(seeds, function(s) run_one(scenario, s, n_sites))
  keep <- c("score", "delta", "beta")
  setNames(lapply(keep, function(k) rbindlist(lapply(res, `[[`, k))), keep)
}

#' Summarise repetitions into the study tables
#'
#' @param res List of outputs from [run_chunk()] (any number of chunks).
#' @return A list of three tables: `series_error` (median and 10th/90th percentile RMSE per
#'   scenario, estimator and syndrome), `disease_effect` (bias and 90 per cent interval
#'   coverage of the site model's conflict effect on disease) and `reporting_effect` (what the
#'   national model calls a conflict effect on reporting).
#' @export
summarise_study <- function(res) {
  score <- rbindlist(lapply(res, `[[`, "score"))
  delta <- rbindlist(lapply(res, `[[`, "delta"))
  beta <- rbindlist(lapply(res, `[[`, "beta"))
  list(
    series_error = score[, .(rmse_median = median(rmse), rmse_q10 = quantile(rmse, .1),
                             rmse_q90 = quantile(rmse, .9), reps = .N),
                         by = .(scenario, estimator, syndrome)],
    disease_effect = delta[, .(truth = truth[1], est_mean = mean(est), bias = mean(est - truth),
                               coverage90 = mean(abs(est - truth) < 1.645 * se)),
                           by = .(scenario, syndrome)],
    reporting_effect = beta[, .(est_mean = mean(est), q10 = quantile(est, .1), q90 = quantile(est, .9)),
                            by = .(scenario, term)])
}
