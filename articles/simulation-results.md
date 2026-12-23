# 5. Results of the full simulation study

The previous vignette ran a tiny study (two repetitions) to show how the
pieces fit. This one shows the **full study**: 100 repetitions of each
of the six scenarios, 600 fake datasets in all. It explains how it was
run, then goes through what it found, one question at a time.

``` r

library(ewarssim)
library(data.table)
#> 
#> Attaching package: 'data.table'
#> The following object is masked from 'package:base':
#> 
#>     %notin%
library(ggplot2)
```

## How the study was run

### The plan, in five parts

Morris, White and Crowther (2019) suggest describing every simulation
study in five parts, known by the letters **ADEMP**. Writing them down
before running anything stops you changing the question after seeing the
answer.

| Part | What it means | In this study |
|----|----|----|
| **A**ims | The question the study answers | Can we recover the true weekly trend of each syndrome, and the true effect of conflict on disease, when conflict also changes reporting? |
| **D**ata-generating mechanisms | The fake worlds we simulate | Six scenarios (below), each with 100 facilities in five governorates, 85 weeks |
| **E**stimands | The true quantities we want to recover | \(1\) the shape of the national weekly count of true cases of each syndrome; (2) the conflict effect on true disease, `delta` |
| **M**ethods | The ways of estimating them | Raw total, completeness-corrected total, national model, facility-level model (vignette 3) |
| **P**erformance measures | How we score the methods | Error of the trend (RMSE on the relative scale: roughly the typical percentage error divided by 100), bias (average error) and 90% interval coverage (how often the interval contains the truth) of the conflict effect, all explained in vignette 4 |

### The six scenarios

Each scenario switches on a different way that conflict acts. The
numbers are what one standard deviation more conflict does, on the **log
scale**: an effect of 0.3 multiplies something by exp(0.3), about 1.35
(35 per cent more), and -0.5 multiplies it by about 0.6 (40 per cent
less). For the three that act on chances (beta, kappa, gamma) the effect
is on the log-odds, which works the same way for small chances. The
columns:

- `beta`: chance that an open facility sends in its weekly form
  (reporting)
- `kappa`: chance that a facility closes that week (reporting)
- `gamma`: chance that a sick person reaches a facility (access; hits
  every syndrome and every other visit)
- `delta`: true number of cases of each syndrome (real disease); AWD
  shown
- `lambda`: how late forms are sent (reporting)
- `eta`: other visits that are not one of the four syndromes, such as
  injuries

``` r

sc <- ewars_scenarios()
data.table(
  scenario = names(sc),
  `forms sent (beta)` = sapply(sc, `[[`, "beta"),
  `closures (kappa)` = sapply(sc, `[[`, "kappa"),
  `access (gamma)` = sapply(sc, `[[`, "gamma"),
  `AWD disease (delta)` = sapply(sc, function(s) s$delta[2]),
  `delays (lambda)` = sapply(sc, `[[`, "lambda"),
  `injuries (eta)` = sapply(sc, `[[`, "eta"))
#>        scenario forms sent (beta) closures (kappa) access (gamma)
#>          <char>             <num>            <num>          <num>
#> 1:         none               0.0                0            0.0
#> 2:    reporting              -0.8                1            0.0
#> 3:       access               0.0                0           -0.5
#> 4:      disease               0.0                0            0.0
#> 5:          all              -0.8                1           -0.5
#> 6: all_injuries              -0.8                1           -0.5
#>    AWD disease (delta) delays (lambda) injuries (eta)
#>                  <num>           <num>          <num>
#> 1:                 0.0             0.0            0.0
#> 2:                 0.0             0.5            0.0
#> 3:                 0.0             0.0            0.0
#> 4:                 0.3             0.0            0.0
#> 5:                 0.3             0.5            0.0
#> 6:                 0.3             0.5            0.2
```

In words:

- **none**: conflict does nothing. A check that the methods work when
  nothing is wrong.
- **reporting**: conflict only stops forms arriving (fewer sent, more
  facilities closed, longer delays).
- **access**: conflict only stops sick people reaching a facility. This
  hits every syndrome and every other visit equally.
- **disease**: conflict only changes how many people are truly ill (AWD,
  AJS and bloody diarrhoea up by 0.3 on the log scale, about 35 per
  cent, per standard deviation of conflict; ARI up 0.1).
- **all**: reporting, access and disease effects at once. The most
  realistic case.
- **all_injuries**: as *all*, but conflict also brings more people to
  facilities for other reasons, such as injuries.

### Running it

One repetition (simulate a dataset, fit the four methods, score them)
takes about 10 seconds. 600 take under two hours of computer time, so
the study was split into 60 pieces of 10 repetitions each and run at the
same time on the DIDE computer cluster at Imperial. The script is
`analysis/03_sim_study_cluster.R` in the repository. Each piece is just
one call:

``` r

run_chunk("disease", seeds = 1:10)
```

Every repetition uses a different **seed** (the starting number for the
random number generator), so the 100 repetitions of a scenario are 100
different fake datasets, and anyone running the same seed gets exactly
the same dataset.

You do not need a cluster: `analysis/02_sim_study.R` runs 20 repetitions
per scenario on a laptop in about 20 minutes, and gives the same picture
with a bit more noise.

### The stored results

Every repetition’s scores are stored in the package, so you can explore
them without rerunning anything:

``` r

read_results <- function(what) {
  fread(system.file("extdata", sprintf("sim_study_%s.csv", what), package = "ewarssim"))
}
score <- read_results("score")   # error of each method's trend, per repetition
delta <- read_results("delta")   # facility-level model's estimate of conflict's effect on disease
beta <- read_results("beta")     # national model's estimate of conflict's effect on reporting
head(score)
#>    scenario  seed    estimator         syndrome      rmse
#>      <char> <int>       <char>           <char>     <num>
#> 1:   access     1        naive              ari 0.1777641
#> 2:   access     1        naive              awd 0.1792311
#> 3:   access     1        naive              ajs 0.1727308
#> 4:   access     1        naive bloody_diarrhoea 0.2212547
#> 5:   access     1 completeness              ari 0.1054650
#> 6:   access     1 completeness              awd 0.1159255
score[, .(repetitions = uniqueN(seed)), by = scenario]
#>        scenario repetitions
#>          <char>       <int>
#> 1:       access         100
#> 2:          all         100
#> 3: all_injuries         100
#> 4:      disease         100
#> 5:         none         100
#> 6:    reporting         100
```

Some plain names for the plots:

``` r

method_names <- c(naive = "Raw total", completeness = "Completeness-corrected",
                  national_model = "National model", site_model = "Facility-level model")
scenario_order <- names(ewars_scenarios())
# The facility-level model is called site_model in the code (a site is a facility)
score[, method := factor(method_names[estimator], levels = method_names)]
score[, scenario := factor(scenario, levels = scenario_order)]
```

## Question 1: which method gets the trend right?

For every repetition we have the error of each method’s estimated trend
(RMSE: 0 is perfect, 0.1 means typically about 10 per cent off). Here
are all 100 repetitions for AWD, one dot each, with the median as a
black bar.

``` r

awd <- score[syndrome == "awd"]
ggplot(awd, aes(method, rmse, colour = method)) +
  geom_jitter(width = 0.2, alpha = 0.3, size = 0.8) +
  stat_summary(fun = median, geom = "crossbar", width = 0.6, colour = "black", linewidth = 0.3) +
  facet_wrap(~scenario, nrow = 2) +
  labs(x = NULL, y = "Error of the AWD trend (RMSE)") +
  theme_bw() +
  theme(axis.text.x = element_blank(), axis.ticks.x = element_blank(), legend.position = "bottom") +
  guides(colour = guide_legend(title = NULL, nrow = 2))
```

![](simulation-results_files/figure-html/q1-plot-1.png)

The same as a table, the median error over repetitions for AWD (change
`"awd"` to `"ari"`, `"ajs"` or `"bloody_diarrhoea"` to see the others;
the pattern is the same):

``` r

tab <- score[, .(median_rmse = round(median(rmse), 2)), by = .(scenario, method, syndrome)]
dcast(tab[syndrome == "awd"], scenario ~ method, value.var = "median_rmse")
#> Key: <scenario>
#>        scenario Raw total Completeness-corrected National model
#>          <fctr>     <num>                  <num>          <num>
#> 1:         none      0.09                   0.05           0.05
#> 2:    reporting      0.14                   0.06           0.05
#> 3:       access      0.13                   0.11           0.05
#> 4:      disease      0.09                   0.05           0.20
#> 5:          all      0.23                   0.11           0.24
#> 6: all_injuries      0.22                   0.11           0.24
#>    Facility-level model
#>                   <num>
#> 1:                 0.06
#> 2:                 0.06
#> 3:                 0.06
#> 4:                 0.06
#> 5:                 0.06
#> 6:                 0.16
```

How to read it:

- **none**: every method is close to the truth. The small error left is
  chance (a few hundred cases a week is a noisy count), and the raw
  total is a little worse only because missing forms happen at random
  even without conflict.
- **reporting**: the raw total gets worse, because in heavy-conflict
  weeks fewer forms arrive. Correcting for completeness fixes this
  almost entirely, because missing forms are exactly the problem it
  corrects for. The national model also does well here: conflict really
  does act only on reporting, which is what it assumes.
- **access**: completeness correction no longer helps, because the forms
  arrive but fewer patients reached the facility. The facility-level
  model still works: it compares each syndrome with all other visits,
  and access hits both equally. The national model works too, for the
  same reason as in *reporting*.
- **disease**: the national model now does badly. It sees all syndromes
  rise together with conflict and calls that a reporting change, so it
  removes a real rise in disease (see question 2).
- **all**: only the facility-level model stays close to the truth. The
  national model is no better than the raw total.
- **all_injuries**: the facility-level model also goes wrong (see
  question 3).

## Question 2: does the national model mistake disease for reporting?

The national model estimates a “conflict effect on reporting” from the
Gaza-wide totals. In the *disease* scenario the true effect on reporting
is zero. What does the model say?

``` r

conf <- beta[term == "conflict"]
conf[, scenario := factor(scenario, levels = scenario_order)]
ggplot(conf, aes(scenario, est)) +
  geom_hline(yintercept = 0, linetype = 2) +
  geom_boxplot(outlier.size = 0.5) +
  labs(x = "Scenario", y = "National model's conflict effect on reporting\n(log scale; 0 = no effect)") +
  theme_bw()
```

![](simulation-results_files/figure-html/q2-plot-1.png)

``` r

conf[, .(mean = round(mean(est), 2), lower_10pc = round(quantile(est, 0.1), 2),
         upper_90pc = round(quantile(est, 0.9), 2)), by = scenario]
#>        scenario  mean lower_10pc upper_90pc
#>          <fctr> <num>      <num>      <num>
#> 1:       access -0.11      -0.14      -0.09
#> 2:          all  0.04       0.01       0.08
#> 3: all_injuries  0.05       0.01       0.08
#> 4:      disease  0.26       0.22       0.31
#> 5:         none  0.00      -0.03       0.03
#> 6:    reporting -0.10      -0.13      -0.07
```

When conflict only cuts reporting, the national model correctly finds a
negative effect (about -0.1). In *access* it finds the same, although
the forms all arrive: fewer people reaching a facility looks, from the
totals, just like fewer forms. That is harmless for the trend
(question 1) but means the model’s “reporting” really means “anything
that is not disease”. But in the *disease* scenario it reports a clear
**positive** effect of conflict on reporting (about +0.26), as if
conflict made people more likely to be counted. In truth conflict made
more people ill and reporting did not change. In *all*, the real fall in
reporting and the real rise in disease roughly cancel, and the model
finds almost nothing. From the national totals alone the two stories
look identical, because both move every syndrome together.

This is the central limit of the Gaza-wide data: **anything that moves
all syndromes together is labelled reporting**. It matters for Gaza: if
reported cases there rise or fall with conflict, the national totals
alone cannot say whether disease or reporting changed.

The holiday effect, by contrast, is the same in every scenario (about
-0.23 on the log scale, so about 20 per cent fewer cases reported in a
holiday week), because in the simulation holidays stop forms being sent
whatever conflict is doing:

``` r

beta[term == "holiday", .(mean = round(mean(est), 2)), by = scenario]
#>        scenario  mean
#>          <char> <num>
#> 1:       access -0.23
#> 2:          all -0.23
#> 3: all_injuries -0.22
#> 4:      disease -0.23
#> 5:         none -0.23
#> 6:    reporting -0.23
```

## Question 3: does the facility-level model recover the effect of conflict on disease?

The facility-level model estimates `delta`, how much conflict changes
true disease, for each syndrome. We know the truth, so we can check two
things.

**Bias**: is it right on average?

``` r

delta[, scenario := factor(scenario, levels = scenario_order)]
ggplot(delta[syndrome == "awd"], aes(scenario, est)) +
  geom_boxplot(outlier.size = 0.5) +
  geom_point(aes(y = truth), colour = "red", shape = 4, size = 4, stroke = 1.5) +
  labs(x = "Scenario", y = "Estimated conflict effect on AWD (log scale)",
       caption = "Red cross: the true value") +
  theme_bw()
```

![](simulation-results_files/figure-html/q3-plot-1.png)

**Coverage**: does its 90% interval contain the truth 90% of the time?

``` r

delta[, .(truth = truth[1], mean_estimate = round(mean(est), 2), bias = round(mean(est - truth), 2),
          coverage_90 = round(mean(abs(est - truth) < 1.645 * se), 2)),
      by = .(scenario, syndrome)][order(syndrome, scenario)]
#>         scenario         syndrome truth mean_estimate  bias coverage_90
#>           <fctr>           <char> <num>         <num> <num>       <num>
#>  1:         none              ajs   0.0           0.0   0.0        0.80
#>  2:    reporting              ajs   0.0           0.0   0.0        0.91
#>  3:       access              ajs   0.0           0.0   0.0        0.86
#>  4:      disease              ajs   0.3           0.3   0.0        0.88
#>  5:          all              ajs   0.3           0.3   0.0        0.85
#>  6: all_injuries              ajs   0.3           0.1  -0.2        0.00
#>  7:         none              ari   0.0           0.0   0.0        0.90
#>  8:    reporting              ari   0.0           0.0   0.0        0.86
#>  9:       access              ari   0.0           0.0   0.0        0.88
#> 10:      disease              ari   0.1           0.1   0.0        0.88
#> 11:          all              ari   0.1           0.1   0.0        0.91
#> 12: all_injuries              ari   0.1          -0.1  -0.2        0.00
#> 13:         none              awd   0.0           0.0   0.0        0.89
#> 14:    reporting              awd   0.0           0.0   0.0        0.89
#> 15:       access              awd   0.0           0.0   0.0        0.88
#> 16:      disease              awd   0.3           0.3   0.0        0.87
#> 17:          all              awd   0.3           0.3   0.0        0.85
#> 18: all_injuries              awd   0.3           0.1  -0.2        0.00
#> 19:         none bloody_diarrhoea   0.0           0.0   0.0        0.84
#> 20:    reporting bloody_diarrhoea   0.0           0.0   0.0        0.87
#> 21:       access bloody_diarrhoea   0.0           0.0   0.0        0.82
#> 22:      disease bloody_diarrhoea   0.3           0.3   0.0        0.88
#> 23:          all bloody_diarrhoea   0.3           0.3   0.0        0.86
#> 24: all_injuries bloody_diarrhoea   0.3           0.1  -0.2        0.00
#>         scenario         syndrome truth mean_estimate  bias coverage_90
#>           <fctr>           <char> <num>         <num> <num>       <num>
```

How to read it:

- In the first five scenarios the estimates sit on the red crosses: **no
  bias**, whether conflict acts through reporting, access, disease or
  all three.
- Coverage is a little under 90%. With 100 repetitions, coverage has its
  own chance error of about 3 percentage points either way (the square
  root of 0.9 x 0.1 / 100), so values of 0.85 to 0.95 are consistent
  with 90%. Values in the low 80s suggest the intervals are a bit too
  narrow, probably because the model ignores some of the noise in the
  simulation (such as the error in the population figures). A good
  exercise: can you find the cause?
- In **all_injuries** the estimate is too low by about 0.2, which is
  exactly the size of the injury effect (`eta`), and the interval almost
  never contains the truth. The model assumes that conflict leaves other
  visits alone. When conflict also brings in injured people, the
  syndromes look smaller relative to all visits, and the model reads
  that as less disease.

## One example, by eye

Numbers like RMSE are abstract, so here is one dataset from the
*disease* scenario, with the four estimates of the AWD trend against the
truth. All series are scaled to the same average, because the methods
can only get the shape right.

``` r

sim <- simulate_ewars(ewars_scenarios()$disease, n_sites = 100, seed = 1)
ests <- list(naive = est_naive(sim), completeness = est_completeness(sim),
             national_model = est_national_model(sim)$est, site_model = est_site_model(sim)$est)
d <- rbindlist(lapply(names(ests), function(e) cbind(estimator = e, ests[[e]])))
truth <- sim$truth[, .(truth = sum(cases)), by = .(week_start, syndrome)]
d <- truth[d, on = c("week_start", "syndrome")][syndrome == "awd"]
d[, est := est / mean(est) * mean(truth), by = estimator]
d[, method := factor(method_names[estimator], levels = method_names)]
ggplot(d, aes(week_start)) +
  geom_line(aes(y = truth), colour = "black", linewidth = 1) +
  geom_line(aes(y = est, colour = method)) +
  facet_wrap(~method) +
  labs(x = NULL, y = "Weekly AWD cases", caption = "Black: the truth. Colour: the estimate.") +
  theme_bw() + theme(legend.position = "none")
```

![](simulation-results_files/figure-html/example-1.png)

The national model’s line is flatter than the truth: it has taken out
the conflict-driven rises in disease, believing them to be reporting.

## What this means for the Gaza data

The real data we have are the Gaza-wide weekly totals in the WHO
bulletins; clinic-by-clinic counts are not available. So:

1.  **The Gaza-wide weekly totals in the WHO bulletins cannot separate a
    conflict effect on reporting from a conflict effect on disease.** A
    model fitted to them gives a number, but in our simulation that
    number was wrong in exactly the way that matters. This is a result,
    not a failure: it tells us what the bulletins can and cannot say.
2.  **Holiday dips can be removed reliably**, because they affect
    reporting in a way that does not depend on conflict.
3.  **What would be needed to separate the two is clinic-by-clinic
    counts, with the total number of consultations at each clinic.** The
    facility-level model shows this works, as long as conflict does not
    also bring in many extra visits for other reasons (injury counts, if
    reported, could check this). These data are not available for Gaza,
    so this is a statement of what future surveillance should collect
    and share, not an analysis we can run.
4.  Completeness (the share of expected forms that arrived) is worth
    correcting for, but on its own it misses people who never reached a
    facility.

## Limits of the study

- The simulated world is simpler than Gaza. Real reporting may fail one
  syndrome at a time (for example a change in a lab test), which none of
  the scenarios include.
- The effects are set by us. Different sizes would change the numbers,
  though not the direction of the results.
- 100 repetitions per scenario is enough for medians and bias, but
  coverage is only known to within about 3 percentage points.

## Try this

1.  Using `score`, find the scenario and syndrome where the
    completeness-corrected total is furthest from the facility-level
    model. Why there?

2.  Using `delta`, plot bias against syndrome for the *all* scenario. Is
    ARI (true effect 0.1) estimated as well as the others (true effect
    0.3)?

3.  Does a smaller injury effect give a smaller bias? Run this (about a
    minute) and compare the result with the truth, 0.3:

    ``` r

    par <- ewars_scenarios()$all_injuries
    par$eta <- 0.1                      # half the injury effect
    fits <- lapply(1:5, function(seed) est_site_model(simulate_ewars(par, seed = seed))$delta)
    rbindlist(fits)[syndrome == "awd", mean(est)]
    ```

    Is the bias about half of what it was?

4.  Write the ADEMP table for a study you would run next, for example
    one where one syndrome’s reporting fails on its own.

## Reference

Morris TP, White IR, Crowther MJ (2019). Using simulation studies to
evaluate statistical methods. *Statistics in Medicine* 38(11):2074-2102.
<doi:10.1002/sim.8086>
