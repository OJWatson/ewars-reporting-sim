# Estimator 3: facility-level model with other consultations as the comparison

A model of each facility's syndrome count, using the facility's other
consultations as a yardstick. Other consultations share access and
reporting with the syndromes but not syndrome-specific disease, so
changes in a syndrome relative to them point to real disease. The model
has a smooth national trend per syndrome, a governorate effect and a
conflict effect per syndrome. National cases are population (with 10 per
cent error) times the predicted rate, summed over governorates.

## Usage

``` r
est_site_model(sim, pop_error = 0.1)
```

## Arguments

- sim:

  Output of
  [`simulate_ewars()`](https://ojwatson.github.io/ewars-reporting-sim/reference/simulate_ewars.md).

- pop_error:

  Standard deviation (on the log scale) of the error in the population
  figures.

## Value

A list: `est` (national series) and `delta` (the estimated conflict
effect on each syndrome, with its standard error).
