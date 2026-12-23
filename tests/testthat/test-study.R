sim <- simulate_ewars(ewars_scenarios()$none, n_sites = 10, seed = 1)
truth <- sim$truth[, .(est = sum(cases)), by = .(week_start, syndrome)]

test_that("the score is zero for the truth itself and for any constant multiple of it", {

  # log(est / truth) is a constant, which score() removes, so the error is exactly 0
  expect_equal(score(truth, sim)$rmse, rep(0, 4))
  expect_equal(score(truth[, .(week_start, syndrome, est = 3 * est)], sim)$rmse, rep(0, 4), tolerance = 1e-12)
})

test_that("the score matches a hand calculation", {

  # use the first 84 of the 85 weeks so they split into two equal halves; double the truth in
  # the first half: the centred log ratios are then +log(2)/2 and -log(2)/2, so the RMSE is log(2)/2
  est <- truth[week_start < max(week_start)][order(syndrome, week_start)]
  est[, first_half := seq_len(.N) <= .N / 2, by = syndrome]
  est[first_half == TRUE, est := 2 * est]
  est[, first_half := NULL]
  expect_equal(score(est, sim)$rmse, rep(log(2) / 2, 4), tolerance = 1e-12)
})

test_that("a chunk of repetitions runs, stacks and summarises", {
  res <- run_chunk("all", seeds = 1, n_sites = 15)
  expect_named(res, c("score", "delta", "beta"))
  expect_setequal(res$score$estimator, c("naive", "completeness", "site_model", "national_model"))

  # one chunk of one seed: 4 estimators x 4 syndromes scores, 4 conflict effects, 2 reporting terms
  expect_equal(nrow(res$score), 16)
  expect_equal(nrow(res$delta), 4)
  expect_equal(nrow(res$beta), 2)

  tab <- summarise_study(list(res))
  expect_named(tab, c("series_error", "disease_effect", "reporting_effect"))
  expect_equal(unique(tab$series_error$reps), 1L)
})
