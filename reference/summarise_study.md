# Summarise repetitions into the study tables

Summarise repetitions into the study tables

## Usage

``` r
summarise_study(res)
```

## Arguments

- res:

  List of outputs from
  [`run_chunk()`](https://ojwatson.github.io/ewars-reporting-sim/reference/run_chunk.md)
  (any number of chunks).

## Value

A list of three tables: `series_error` (median and 10th/90th percentile
RMSE per scenario, estimator and syndrome), `disease_effect` (bias and
90 per cent interval coverage of the site model's conflict effect on
disease) and `reporting_effect` (what the national model calls a
conflict effect on reporting).
