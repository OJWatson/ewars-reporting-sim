# Simulate weekly EWARS forms and the truth behind them

Builds facilities, simulates conflict, true cases, how many sick people
reach a facility, which facilities are open, which forms are sent and
how late. Returns the forms in the shape of a WHO export (one row per
facility-week) together with the truth.

## Usage

``` r
simulate_ewars(
  par,
  n_sites = 100,
  seed = 1,
  holidays = ewars_holidays(),
  pop_total = 2100000,
  size = 20
)
```

## Arguments

- par:

  One scenario from
  [`ewars_scenarios()`](https://ojwatson.github.io/ewars-reporting-sim/reference/ewars_scenarios.md).

- n_sites:

  Number of facilities.

- seed:

  Random seed, so the same inputs give the same data.

- holidays:

  Dates of the Monday that starts each holiday week.

- pop_total:

  Total population of Gaza.

- size:

  Spread of the counts: smaller means noisier (negative binomial size).

## Value

A list: `forms` (what an analyst sees), `truth` (true cases by
governorate, week and syndrome), `z` (conflict), `pop` (population) and
`par`.
