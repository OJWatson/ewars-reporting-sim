# Four ways to estimate the national weekly number of cases for each syndrome. Each returns a
# table with week_start, syndrome and est. The levels differ (cases lost because people never
# reached a facility cannot be recovered), so estimators are compared to the truth on the
# relative scale, see score().

#' Estimator 1: raw total
#'
#' Adds up the cases on all forms received each week, as a situation report would.
#'
#' @param sim Output of [simulate_ewars()].
#' @return A data.table with `week_start`, `syndrome` and `est`.
#' @export
est_naive <- function(sim) {
  # One row per form and syndrome
  long <- melt(sim$forms, id.vars = c("data_date", "location_id", "Governorate Name EN"),
               measure.vars = paste0(ewars_syndromes, "_cases"), variable.name = "syndrome", value.name = "cases")

  # Sum over facilities, per week (data_date is the Sunday, so week start is 6 days earlier)
  long[, .(est = sum(cases)), by = .(week_start = data_date - 6L, syndrome = sub("_cases", "", syndrome))]
}

#' Estimator 2: completeness-corrected total
#'
#' Divides each governorate's reported cases by the share of expected facilities
#' that sent a form. A facility is expected in a week if it sent a form at
#' least once in the four weeks either side.
#'
#' @inheritParams est_naive
#' @return A data.table with `week_start`, `syndrome` and `est`.
#' @export
est_completeness <- function(sim) {
  # Forms with the week start and a short governorate name
  f <- copy(sim$forms)[, `:=`(week_start = data_date - 6L, governorate = `Governorate Name EN`)]
  weeks <- sort(unique(sim$truth$week_start))

  # Every facility in every week, marked as reported or not
  grid <- CJ(location_id = unique(f$location_id), week_start = weeks)
  grid[, reported := f[grid, on = c("location_id", "week_start"), !is.na(total_cases_assessed)]]

  # Expected = reported at least once within four weeks either side
  grid[, expected := sapply(seq_len(.N), function(k) any(reported[max(1, k - 4):min(.N, k + 4)])), by = location_id]
  grid[, governorate := f$governorate[match(location_id, f$location_id)]]

  # Completeness: share of expected facilities that reported, by governorate and week
  compl <- grid[expected == TRUE, .(completeness = mean(reported)), by = .(governorate, week_start)]

  # Reported cases by governorate, week and syndrome
  long <- melt(f, id.vars = c("week_start", "governorate"), measure.vars = paste0(ewars_syndromes, "_cases"),
               variable.name = "syndrome", value.name = "cases")
  g <- long[, .(cases = sum(cases)), by = .(governorate, week_start, syndrome = sub("_cases", "", syndrome))]

  # Scale each governorate up by its completeness, then add up
  g <- compl[g, on = c("governorate", "week_start")]
  g[, .(est = sum(cases / completeness)), by = .(week_start, syndrome)]
}

#' Estimator 3: facility-level model with other consultations as the comparison
#'
#' A model of each facility's syndrome count, using the facility's other
#' consultations as a yardstick. Other consultations share access and reporting
#' with the syndromes but not syndrome-specific disease, so changes in a
#' syndrome relative to them point to real disease. The model has a smooth
#' national trend per syndrome, a governorate effect and a conflict effect per
#' syndrome. National cases are population (with 10 per cent error) times the
#' predicted rate, summed over governorates.
#'
#' @inheritParams est_naive
#' @param pop_error Standard deviation (on the log scale) of the error in the population figures.
#' @return A list: `est` (national series) and `delta` (the estimated conflict effect on
#'   each syndrome, with its standard error).
#' @export
est_site_model <- function(sim, pop_error = 0.1) {
  syn_names <- ewars_syndromes; govs <- ewars_govs

  # Forms, with other consultations = total minus the four syndromes, and local conflict
  f <- copy(sim$forms)[, `:=`(week_start = data_date - 6L, governorate = `Governorate Name EN`)]
  f[, other := total_cases_assessed - rowSums(.SD), .SDcols = paste0(syn_names, "_cases")]
  f <- sim$z[f, on = c("week_start", "governorate")]

  # One row per form and syndrome; tt is the week number
  long <- melt(f, id.vars = c("week_start", "governorate", "location_id", "other", "z"),
               measure.vars = paste0(syn_names, "_cases"), variable.name = "syndrome", value.name = "cases")
  long[, `:=`(syndrome = factor(sub("_cases", "", syndrome), syn_names), governorate = factor(governorate, govs),
              tt = as.numeric(week_start - min(week_start)) / 7)]
  long <- long[other > 0]

  # The model: counts relative to other consultations (the offset)
  m <- mgcv::bam(cases ~ syndrome:governorate + s(tt, by = syndrome, k = 20) + syndrome:z + offset(log(other)),
                 family = mgcv::nb(), data = long, discrete = TRUE)

  # Pull out the conflict effect on each syndrome
  co <- summary(m)$p.table
  delta <- data.table(syndrome = syn_names, est = co[paste0("syndrome", syn_names, ":z"), 1],
                      se = co[paste0("syndrome", syn_names, ":z"), 2])

  # Predict the rate per consultation for every governorate, week and syndrome
  nd <- CJ(week_start = sort(unique(sim$truth$week_start)), governorate = factor(govs, govs),
           syndrome = factor(syn_names, syn_names))
  nd <- sim$z[, .(week_start, governorate = factor(governorate, govs), z)][nd, on = c("week_start", "governorate")]
  nd <- sim$pop[, .(week_start, governorate = factor(governorate, govs), pop)][nd, on = c("week_start", "governorate")]
  nd[, `:=`(tt = as.numeric(week_start - min(week_start)) / 7, other = 1)]

  # Population figures are never exact, so add some error
  nd[, pop_obs := pop * exp(rnorm(1, 0, pop_error)), by = .(governorate, week_start)]

  # Scale the rate up to people and add up over governorates
  nd[, est := pop_obs * exp(predict(m, nd))]
  list(est = nd[, .(est = sum(est)), by = .(week_start, syndrome = as.character(syndrome))], delta = delta)
}

#' Estimator 4: national model
#'
#' A model of the national weekly totals only: a smooth trend per syndrome
#' (incidence) plus conflict and holidays as reporting effects, and a shared
#' random effect for each week that moves every syndrome together. The
#' estimate is the trend with the reporting terms switched off.
#'
#' @inheritParams est_naive
#' @return A list: `est` (national series) and `beta` (the estimated reporting effects of
#'   conflict and of holidays, with standard errors).
#' @export
est_national_model <- function(sim) {
  syn_names <- ewars_syndromes

  # National weekly totals
  nat <- est_naive(sim)
  weeks <- sort(unique(nat$week_start))

  # National conflict: the average over governorates each week
  zn <- sim$z[, .(conflict = mean(z)), by = week_start][match(weeks, week_start)]

  # Predictors: conflict, holiday weeks, week number and a label for each week
  nat[, `:=`(conflict = zn$conflict[match(week_start, weeks)],
             holiday = as.numeric(week_start %in% ewars_holidays()), wk = factor(week_start),
             syndrome = factor(syndrome, syn_names), tt = as.numeric(week_start - min(week_start)) / 7)]

  # The model, with a random effect per week that is shared by all syndromes
  m <- mgcv::gam(round(est) ~ syndrome + s(tt, by = syndrome, k = 20) + conflict + holiday + s(wk, bs = "re"),
                 family = mgcv::nb(), data = nat, method = "REML")

  # The estimated reporting effects
  co <- summary(m)$p.table
  beta <- data.table(term = c("conflict", "holiday"), est = co[c("conflict", "holiday"), 1],
                     se = co[c("conflict", "holiday"), 2])

  # Incidence = the fit with conflict and holidays set to zero and the weekly effect left out
  nd <- copy(nat)[, `:=`(conflict = 0, holiday = 0)]
  nd[, est := exp(predict(m, nd, exclude = "s(wk)"))]
  list(est = nd[, .(week_start, syndrome = as.character(syndrome), est)], beta = beta)
}
