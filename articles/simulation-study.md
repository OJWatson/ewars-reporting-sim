# 4. Running a simulation study

``` r

library(ewarssim)
library(data.table)
#> 
#> Attaching package: 'data.table'
#> The following object is masked from 'package:base':
#> 
#>     %notin%
```

## Why test methods on fake data?

With real data we never know the true answer, so we cannot say whether a
method is right. With fake data we chose the truth, so we can check. We
can also ask “what if conflict only affects reporting?” or “what if it
only affects disease?” and see which methods break.

## Why repeat?

One fake dataset is one roll of the dice. A method might look good or
bad by luck. So we simulate many datasets per scenario, each with a
different random seed (a **repetition**), score each, and summarise.
More repetitions give steadier summaries. Morris, White and Crowther
(2019) is the standard guide to doing this properly: *Using simulation
studies to evaluate statistical methods*, Statistics in Medicine
38(11):2074-2102.

## Scoring

**Error of the trend (RMSE).** Each week, take the ratio of the estimate
to the truth, then the logarithm of it. Subtract the average over weeks
(we only judge shape). Square, average, take the square root. This is
the **root mean square error (RMSE) on the relative scale**. 0 means a
perfect match of shape; 0.1 means the estimate is typically about 10 per
cent off the truth. Try it by hand:

``` r

truth <- c(100, 110, 120, 110)
est   <- c(90, 130, 110, 100)
lr <- log(est / truth)
lr <- lr - mean(lr)
sqrt(mean(lr^2))
#> [1] 0.1140451
```

[`score()`](https://ojwatson.github.io/ewars-reporting-sim/reference/score.md)
does exactly this.

**Bias.** The average of (estimate minus truth) over repetitions. Zero
means the method is right on average. We use it for the conflict effect
on disease from the facility-level model.

**Coverage.** A 90% **interval** is a range that should contain the
truth in 90% of repetitions. Coverage is the share of repetitions in
which it did. Much below 90% means the method is overconfident.

## A small study

[`run_chunk()`](https://ojwatson.github.io/ewars-reporting-sim/reference/run_chunk.md)
runs several repetitions of one scenario. Here, 2 repetitions with 20
facilities, for 2 scenarios, so it finishes quickly. A real study uses
many more (the analysis script uses 20 per scenario).

``` r

res <- lapply(c("reporting", "disease"), run_chunk, seeds = 1:2, n_sites = 20)
tab <- summarise_study(res)
```

Error of each method’s trend (median RMSE over repetitions):

``` r

tab$series_error[syndrome == "awd", .(scenario, estimator, rmse_median = round(rmse_median, 2))]
#>     scenario      estimator rmse_median
#>       <char>         <char>       <num>
#> 1: reporting          naive        0.29
#> 2: reporting   completeness        0.21
#> 3: reporting     site_model        0.07
#> 4: reporting national_model        0.07
#> 5:   disease          naive        0.25
#> 6:   disease   completeness        0.19
#> 7:   disease     site_model        0.07
#> 8:   disease national_model        0.22
```

Facility-level model’s estimate of how conflict changes disease, against
the truth:

``` r

tab$disease_effect[syndrome == "awd", .(scenario, truth, est_mean = round(est_mean, 2), bias = round(bias, 2))]
#>     scenario truth est_mean  bias
#>       <char> <num>    <num> <num>
#> 1: reporting   0.0     0.01  0.01
#> 2:   disease   0.3     0.28 -0.02
```

What the national model reports as a conflict effect on reporting:

``` r

tab$reporting_effect[, .(scenario, term, est_mean = round(est_mean, 2))]
#>     scenario     term est_mean
#>       <char>   <char>    <num>
#> 1: reporting conflict    -0.13
#> 2: reporting  holiday    -0.40
#> 3:   disease conflict     0.25
#> 4:   disease  holiday    -0.39
```

## Reading the results

Two repetitions are far too few to trust (coverage in particular needs
many). But the pattern to look for is:

- When conflict only changes reporting, the raw total has the largest
  error and corrections help.
- When conflict changes real disease, the national model tends to call
  it reporting: its “conflict effect on reporting” is non-zero even
  though the true reporting effect is zero.
- The facility-level model is close to unbiased unless conflict also
  changes other consultations.

Run `analysis/02_sim_study.R` for 20 repetitions of all six scenarios
(about 20 minutes), and look at the three tables in
`analysis/data-out/`.

## Try this

1.  Change `seeds = 1:2` to `1:5` for one scenario. Do the RMSE values
    move? That movement is the noise a single repetition has.
2.  Add `"all_injuries"` to the scenario list. Which table shows the
    facility-level method failing?
3.  Why do we report the median and the 10th to 90th percentile range of
    RMSE, not just one number?
4.  Write down one scenario that is not in
    [`ewars_scenarios()`](https://ojwatson.github.io/ewars-reporting-sim/reference/ewars_scenarios.md)
    which you think is realistic for Gaza, and build it by editing a
    copy of an existing one.

Next: *Results of the full simulation study*, which shows 100
repetitions of every scenario.
