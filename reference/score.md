# Error of an estimated national series

Takes log(estimate / truth) each week, subtracts each syndrome's average
(so only the shape over time is judged, not the level) and returns the
root mean square. Zero means the estimate tracks the truth exactly. For
small errors the value is roughly the typical percentage error divided
by 100.

## Usage

``` r
score(est, sim)
```

## Arguments

- est:

  A national series: `week_start`, `syndrome`, `est`.

- sim:

  Output of
  [`simulate_ewars()`](https://ojwatson.github.io/ewars-reporting-sim/reference/simulate_ewars.md).

## Value

A data.table with `syndrome` and `rmse`.
