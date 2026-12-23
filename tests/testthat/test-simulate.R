test_that("the weeks are the 85 Mondays from 16 October 2023 to 26 May 2025", {

  # 85 weeks is the length of the real weekly EWARS series this mimics (2023-W42 to 2025-W22)
  w <- ewars_weeks()
  expect_length(w, 85)
  expect_true(all(format(w, "%u") == "1"))
  expect_equal(range(w), data.table::as.IDate(c("2023-10-16", "2025-05-26")))
})

test_that("holiday weeks fall inside the simulated weeks", {
  expect_true(all(ewars_holidays() %in% ewars_weeks()))
})

test_that("population shares add up to one in every week", {

  # each row is a week and each column a governorate, so rows must sum to 1
  p <- pop_shares(ewars_weeks())
  expect_equal(dim(p), c(85, 5))
  expect_equal(rowSums(p), rep(1, 85), tolerance = 1e-12)
})

test_that("conflict is standardised to mean 0 and standard deviation 1", {

  # conflict_z() rescales over all governorate-weeks, so this holds by construction
  z <- conflict_z(ewars_weeks())
  expect_equal(dim(z), c(85, 5))
  expect_equal(mean(z), 0, tolerance = 1e-12)
  expect_equal(stats::sd(as.vector(z)), 1, tolerance = 1e-12)
})

test_that("the six scenarios exist and 'none' switches every effect off", {
  sc <- ewars_scenarios()
  expect_named(sc, c("none", "reporting", "access", "disease", "all", "all_injuries"))
  expect_true(all(unlist(sc$none) == 0))

  # only the injuries scenario changes other consultations
  expect_equal(sc$all_injuries$eta, 0.2)
  expect_equal(sc$all$eta, 0)
})

test_that("the same seed gives the same dataset and a different seed does not", {
  a <- simulate_ewars(ewars_scenarios()$all, n_sites = 10, seed = 1)
  b <- simulate_ewars(ewars_scenarios()$all, n_sites = 10, seed = 1)
  c <- simulate_ewars(ewars_scenarios()$all, n_sites = 10, seed = 2)
  expect_identical(a$forms, b$forms)
  expect_false(identical(a$forms, c$forms))
})

test_that("the forms have the WHO export columns and never report more cases than happened", {
  sim <- simulate_ewars(ewars_scenarios()$all, n_sites = 20, seed = 3)
  expect_true(all(c("epi_week", "location_id", "Governorate Name EN", "total_cases_assessed",
                    paste0(ewars_syndromes, "_cases")) %in% names(sim$forms)))
  expect_named(sim, c("forms", "truth", "z", "pop", "par"))

  # reported cases are a subset of true cases, so each syndrome's reported total is at most its true total
  for (s in ewars_syndromes) {
    expect_lte(sum(sim$forms[[paste0(s, "_cases")]]), sum(sim$truth[syndrome == s, cases]))
  }
})
