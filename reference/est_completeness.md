# Estimator 2: completeness-corrected total

Divides each governorate's reported cases by the share of expected
facilities that sent a form. A facility is expected in a week if it sent
a form at least once in the four weeks either side.

## Usage

``` r
est_completeness(sim)
```

## Arguments

- sim:

  Output of
  [`simulate_ewars()`](https://ojwatson.github.io/ewars-reporting-sim/reference/simulate_ewars.md).

## Value

A data.table with `week_start`, `syndrome` and `est`.
