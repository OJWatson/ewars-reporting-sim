# 2. Simulating EWARS data

This vignette walks through
[`simulate_ewars()`](https://ojwatson.github.io/ewars-reporting-sim/reference/simulate_ewars.md),
the function that makes fake EWARS forms. Everything here is invented:
**no real data are used**.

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

## The cast of the simulation

- **Governorates**: Gaza has five (`ewars_govs`). A governorate is an
  administrative region, like a county.
- **Syndromes**: four are counted (`ewars_syndromes`): ARI (acute
  respiratory infection), AWD (acute watery diarrhoea), AJS (acute
  jaundice syndrome) and bloody diarrhoea.
- **Weeks**: 16 October 2023 to 26 May 2025, one per Monday
  ([`ewars_weeks()`](https://ojwatson.github.io/ewars-reporting-sim/reference/ewars_weeks.md)).
- **Facilities**: health sites that send a weekly form. Each belongs to
  a governorate and a partner organisation, and has a size (how many
  patients it sees).

``` r

ewars_govs
#> [1] "North Gaza"    "Gaza"          "Deir Al-Balah" "Khan Younis"  
#> [5] "Rafah"
ewars_syndromes
#> [1] "ari"              "awd"              "ajs"              "bloody_diarrhoea"
length(ewars_weeks())
#> [1] 85
```

## Step by step

[`simulate_ewars()`](https://ojwatson.github.io/ewars-reporting-sim/reference/simulate_ewars.md)
does the following, in order.

1.  **Conflict.** Makes up a conflict intensity for each governorate and
    week
    ([`conflict_z()`](https://ojwatson.github.io/ewars-reporting-sim/reference/conflict_z.md)).
    It has a slow random wander plus stylised episodes: heavy fighting
    in the north in late 2023, Khan Younis in early 2024, Rafah in May
    2024, and a calm period in the January to March 2025 ceasefire. It
    is **standardised** (average 0, standard deviation 1), so “1” means
    one standard deviation (SD) more conflict than typical.
2.  **Displacement.** People move between governorates
    ([`pop_shares()`](https://ojwatson.github.io/ewars-reporting-sim/reference/pop_shares.md)),
    so each governorate’s population changes over time.
3.  **Closures.** Each open facility has a small chance of closing each
    week, higher when there is more conflict, and closed facilities
    reopen slowly.
4.  **True cases.** Population x a slowly drifting rate for each
    syndrome x an effect of conflict on real disease.
5.  **Access.** Only some sick people reach a facility. This share falls
    with conflict and when facilities are closed.
6.  **Counts.** Each open facility gets its share of patients, with
    random noise (a negative binomial distribution, which is just a
    count distribution that allows more variation than the simpler
    Poisson).
7.  **Missing forms.** A facility’s form is sent with a probability that
    falls with conflict, is lower in holiday weeks, and differs between
    partner organisations.
8.  **Delays.** Forms that are sent arrive a few days late, later in
    conflict.

## Scenarios

The strength of each conflict effect is set by a **scenario**. See them
all with
[`ewars_scenarios()`](https://ojwatson.github.io/ewars-reporting-sim/reference/ewars_scenarios.md):

``` r

str(ewars_scenarios()$reporting)
#> List of 6
#>  $ beta  : num -0.8
#>  $ kappa : num 1
#>  $ gamma : num 0
#>  $ delta : num [1:4] 0 0 0 0
#>  $ lambda: num 0.5
#>  $ eta   : num 0
names(ewars_scenarios())
#> [1] "none"         "reporting"    "access"       "disease"      "all"         
#> [6] "all_injuries"
```

`none` has no conflict effect at all. `reporting` makes forms go missing
and facilities close. `access` makes it harder for patients to reach
facilities. `disease` changes true disease. `all` does all three.
`all_injuries` also makes conflict raise the number of other
consultations (for example injuries), which matters for the
facility-level method in the next vignette.

## Run one simulation

We use 30 facilities here so it runs in seconds.

``` r

sim <- simulate_ewars(ewars_scenarios()$all, n_sites = 30, seed = 1)
names(sim)
#> [1] "forms" "truth" "z"     "pop"   "par"
```

`sim$forms` is what an analyst would receive: one row per facility per
week **that sent a form**.

``` r

head(sim$forms[, .(epi_week, epi_year, location_id, `Governorate Name EN`,
                   total_cases_assessed, ari_cases, awd_cases)])
#>    epi_week epi_year location_id Governorate Name EN total_cases_assessed
#>       <int>    <int>       <num>              <char>                <num>
#> 1:       42     2023        1001          North Gaza                 6558
#> 2:       44     2023        1001          North Gaza                 3858
#> 3:       45     2023        1001          North Gaza                 5130
#> 4:       46     2023        1001          North Gaza                 4185
#> 5:       48     2023        1001          North Gaza                 4459
#> 6:       50     2023        1001          North Gaza                 4208
#>    ari_cases awd_cases
#>        <num>     <num>
#> 1:      1286      1106
#> 2:       886       540
#> 3:      1190       800
#> 4:      1081       963
#> 5:      1431       770
#> 6:       954       667
nrow(sim$forms)
#> [1] 1884
```

The column names copy a WHO export. `total_cases_assessed` is every
person seen at the facility that week, including those with none of the
four syndromes.

`sim$truth` holds what an analyst never sees: the true cases.

``` r

head(sim$truth)
#>    week_start governorate         syndrome      cases
#>        <IDat>      <char>           <char>      <num>
#> 1: 2023-10-16  North Gaza              ari 4776.48356
#> 2: 2023-10-16  North Gaza              awd 2968.90254
#> 3: 2023-10-16  North Gaza              ajs  395.85367
#> 4: 2023-10-16  North Gaza bloody_diarrhoea   49.48171
#> 5: 2023-10-16        Gaza              ari 9059.55639
#> 6: 2023-10-16        Gaza              awd 5376.03194
```

## Look at it

First the conflict we made up:

``` r

ggplot(sim$z, aes(week_start, z, colour = governorate)) +
  geom_line() +
  labs(x = NULL, y = "Conflict intensity (SD)", colour = NULL) +
  theme_bw()
```

![](simulating-data_files/figure-html/conflict-plot-1.png)

Then true cases of AWD against what arrived on forms, added up over all
of Gaza:

``` r

tru <- sim$truth[syndrome == "awd", .(value = sum(cases)), by = week_start][, what := "true cases"]
rep <- sim$forms[, .(value = sum(awd_cases)), by = .(week_start = data_date - 6L)][, what := "reported on forms"]
ggplot(rbind(tru, rep), aes(week_start, value, colour = what)) +
  geom_line() +
  labs(x = NULL, y = "Weekly AWD cases", colour = NULL) +
  theme_bw()
```

![](simulating-data_files/figure-html/compare-plot-1.png)

The reported line is far below the true one (most sick people never
reach a facility) and is shaped differently: that is the reporting bias
we want to correct for.

How many forms arrive each week?

``` r

n <- sim$forms[, .N, by = .(week_start = data_date - 6L)]
ggplot(n, aes(week_start, N)) + geom_col() + labs(x = NULL, y = "Forms received") + theme_bw()
```

![](simulating-data_files/figure-html/forms-per-week-1.png)

## Try this

1.  Re-run with `ewars_scenarios()$none` and compare the forms-per-week
    plot. What changes?
2.  Try `seed = 2`. The seed fixes the random numbers, so the same seed
    always gives the same data. What differs between seeds?
3.  Set `n_sites = 10`. Why is the reported line noisier?
4.  Make your own scenario: copy `par <- ewars_scenarios()$none`, set
    `par$beta <- -1.5`, and simulate. Which plot shows the effect?

Next: *Four ways to estimate the true trend*.
