#' ewarssim: a simulation study of reporting bias in EWARS
#'
#' @import data.table
#' @importFrom stats predict rnorm median quantile setNames
#' @keywords internal
"_PACKAGE"

# Column names used inside data.table expressions
utils::globalVariables(c(
  ".", ".N", ".SD", ":=", "t", "g", "s", "i", "cap", "open", "share", "cases", "truth", "est", "lr",
  "rmse", "syndrome", "week_start", "governorate", "data_date", "location_id", "Governorate Name EN",
  "total_cases_assessed", "reported", "expected", "completeness", "other", "z", "pop", "pop_obs", "tt",
  "delay", "submitted", "org", "scenario", "estimator", "conflict", "wk", "holiday", "se", "term"))
