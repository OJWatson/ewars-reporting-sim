# Simulate one dataset, fit all four estimators and score them

Simulate one dataset, fit all four estimators and score them

## Usage

``` r
run_one(scenario, seed, n_sites = 100)
```

## Arguments

- scenario:

  Name of a scenario in
  [`ewars_scenarios()`](https://ojwatson.github.io/ewars-reporting-sim/reference/ewars_scenarios.md).

- seed:

  Random seed.

- n_sites:

  Number of facilities.

## Value

A list: `score` (error of each estimator), `delta` (site model's
conflict effect on disease against the truth), `beta` (national model's
reporting effects) and `series` (the estimated national series).
