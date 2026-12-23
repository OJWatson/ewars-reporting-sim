# 3. Four ways to estimate the true trend

We have forms with missing weeks and a hidden truth. Here are four ways
to estimate the national weekly trend of each syndrome, from simplest to
most elaborate.

``` r

library(ewarssim)
library(data.table)
#> 
#> Attaching package: 'data.table'
#> The following object is masked from 'package:base':
#> 
#>     %notin%
library(ggplot2)
sim <- simulate_ewars(ewars_scenarios()$all, n_sites = 30, seed = 1)
```

Note that the methods can only get the **shape** of the trend right
(when it goes up and down), not the level, because sick people who never
reach a facility are invisible to all of them. So later we compare
shapes.

## 1. Raw total (`est_naive`)

Add up every case on every form received that week. This is what a
situation report does.

**Assumes:** the share reported is the same every week. If forms go
missing in bad weeks, the total drops even if disease did not.

## 2. Completeness-corrected total (`est_completeness`)

Work out, for each governorate and week, the **completeness**: the share
of facilities we expected a form from that did send one. Divide the
reported cases by it. If only half the forms arrived, double the count.

**Assumes:** each facility that sends a form sees the same kind of
patients as one that does not, and missing forms are the only problem.
It does not fix patients being unable to reach a facility.

## 3. National model (`est_national_model`)

Fit a statistical model to the national weekly totals. A **statistical
model** is a formula that describes how a count depends on other things,
with numbers (coefficients) estimated from the data. This one says: the
log of the count = a smooth trend for each syndrome + an effect of
conflict + an effect of holiday weeks + a random bump for each week
shared by all syndromes. The estimate of the true trend is the smooth
trend, with conflict and holidays removed.

**Assumes:** anything that moves all syndromes together is reporting,
and anything that moves one syndrome only is disease. If conflict really
raises every syndrome, this model wrongly calls it reporting.

## 4. Facility-level model (`est_site_model`)

Fit a model to each facility’s weekly counts, using the facility’s
**other consultations** (everyone seen with something other than the
four syndromes) as the comparison. Other consultations are affected by
access and by whether the facility is open and reporting, but not by
syndrome-specific disease. So if AWD rises **relative to** other
consultations when conflict rises, that is more likely real disease.

**Assumes:** conflict does not change the other consultations
themselves. In the `all_injuries` scenario it does (injuries), and this
method then goes wrong.

## Identifiability with a simple example

A quantity is **identifiable** if the data can, in principle, tell it
apart from the alternatives. Take one week and two weeks’ reported
cases:

``` r

# Truth A: disease doubles, reporting halves
A <- c(true = 100 * 2, share = 0.8 / 2)
# Truth B: nothing changes at all
B <- c(true = 100, share = 0.8)
A["true"] * A["share"]
#> true 
#>   80
B["true"] * B["share"]
#> true 
#>   80
```

Both give 80 reported cases. With only reported totals, A and B are
indistinguishable, so no method, however clever, can decide. A method
needs **extra information**, for example other syndromes or other
consultations that react to reporting but not to the disease. That is
exactly what methods 3 and 4 use, and why each has an assumption that
can fail.

## Run all four

``` r

est <- list(raw = est_naive(sim),
            completeness = est_completeness(sim),
            national = est_national_model(sim)$est,
            facility = est_site_model(sim)$est)
est <- rbindlist(lapply(names(est), function(e) cbind(method = e, est[[e]])))
truth <- sim$truth[, .(method = "truth", est = sum(cases)), by = .(week_start, syndrome)]
d <- rbind(est, truth)

# Divide each series by its own average to compare shapes
d[, rel := est / mean(est), by = .(method, syndrome)]
ggplot(d[syndrome == "awd"], aes(week_start, rel, colour = method, linewidth = method == "truth")) +
  geom_line() +
  scale_linewidth_manual(values = c(0.4, 1), guide = "none") +
  labs(x = NULL, y = "AWD relative to its average", colour = NULL) +
  theme_bw()
```

![](four-estimators_files/figure-html/run-1.png)

Which line follows the truth most closely, in the weeks when conflict is
worst? Compare with the plot of conflict in the previous vignette.

## Try this

1.  Repeat with `ewars_scenarios()$reporting` (conflict changes
    reporting only). Which methods now do well? Which does worst, and
    why?
2.  Repeat with `$disease` (conflict changes real disease only). The
    national model should now struggle. Why does it misread this?
3.  Repeat with `$all_injuries`. What happens to the facility-level
    method?
4.  The estimate from
    [`est_site_model()`](https://ojwatson.github.io/ewars-reporting-sim/reference/est_site_model.md)
    also returns `$delta`, its estimate of how much conflict changes
    each syndrome. Compare it with `ewars_scenarios()$all$delta`.

Next: *Running a simulation study*.
