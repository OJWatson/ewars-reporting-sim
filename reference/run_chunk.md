# Run several repetitions of one scenario

Suitable as one task on a cluster.

## Usage

``` r
run_chunk(scenario, seeds, n_sites = 100)
```

## Arguments

- scenario:

  Name of a scenario in
  [`ewars_scenarios()`](https://ojwatson.github.io/ewars-reporting-sim/reference/ewars_scenarios.md).

- seeds:

  Vector of seeds, one repetition each.

- n_sites:

  Number of facilities.

## Value

A list of three tables stacked over seeds: `score`, `delta` and `beta`.
