# Estimator 4: national model

A model of the national weekly totals only: a smooth trend per syndrome
(incidence) plus conflict and holidays as reporting effects, and a
shared random effect for each week that moves every syndrome together.
The estimate is the trend with the reporting terms switched off.

## Usage

``` r
est_national_model(sim)
```

## Arguments

- sim:

  Output of
  [`simulate_ewars()`](https://ojwatson.github.io/ewars-reporting-sim/reference/simulate_ewars.md).

## Value

A list: `est` (national series) and `beta` (the estimated reporting
effects of conflict and of holidays, with standard errors).
