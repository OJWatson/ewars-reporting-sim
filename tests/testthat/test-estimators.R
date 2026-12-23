sim <- simulate_ewars(ewars_scenarios()$all, n_sites = 20, seed = 1)

# every estimator returns a national series: positive values, one per week and syndrome at most
check_series <- function(est) {
  expect_true(all(c("week_start", "syndrome", "est") %in% names(est)))
  expect_setequal(unique(est$syndrome), ewars_syndromes)
  expect_true(all(est$est > 0))
  expect_lte(nrow(est), 85 * 4)
}

test_that("the raw total is the sum of the cases on the forms", {
  est <- est_naive(sim)
  check_series(est)

  # the grand total over all weeks equals the grand total on the forms
  awd_forms <- sum(sim$forms$awd_cases)
  expect_equal(sum(est[syndrome == "awd", est]), awd_forms)
})

test_that("completeness correction never lowers the raw total", {

  # dividing by a share between 0 and 1 can only raise a count
  raw <- est_naive(sim)
  cc <- est_completeness(sim)
  check_series(cc)
  d <- raw[cc, on = c("week_start", "syndrome")]
  expect_true(all(d$i.est >= d$est - 1e-8))
})

test_that("the national model returns a series and its reporting effects", {
  nm <- est_national_model(sim)
  check_series(nm$est)
  expect_setequal(nm$beta$term, c("conflict", "holiday"))
  expect_true(all(nm$beta$se > 0))
})

test_that("the facility-level model returns a series and a conflict effect per syndrome", {
  sm <- est_site_model(sim)
  check_series(sm$est)
  expect_setequal(sm$delta$syndrome, ewars_syndromes)
  expect_true(all(sm$delta$se > 0))
})
