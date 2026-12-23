# Estimator 1: raw total

Adds up the cases on all forms received each week, as a situation report
would.

## Usage

``` r
est_naive(sim)
```

## Arguments

- sim:

  Output of
  [`simulate_ewars()`](https://ojwatson.github.io/ewars-reporting-sim/reference/simulate_ewars.md).

## Value

A data.table with `week_start`, `syndrome` and `est`.
