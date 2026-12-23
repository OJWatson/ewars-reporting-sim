# 1. What problem are we solving?

## The idea in one sentence

Every week, health facilities in Gaza send in a form saying how many
people they saw with each syndrome. A **syndrome** is a group of
symptoms that is counted without waiting for a lab test, for example
acute watery diarrhoea (AWD). The system that collects these forms is
called **EWARS** (the WHO Early Warning, Alert and Response System). Its
job is to spot outbreaks early.

The number on the form is not the number of people who were ill. It is:

> **reported cases = true cases x share of true cases that end up
> reported**

The “share reported” depends on many things: whether sick people can
reach a facility, whether the facility is open, and whether somebody has
time to fill in and send the form.

## Why conflict makes this hard

Conflict can change **both** parts of that sum.

- It can change the **true cases**. Displacement into crowded shelters,
  damaged water systems and less food can all really increase diarrhoea.
- It can change the **share reported**. Roads are unsafe, facilities
  close, staff leave, forms are late or missing.

Suppose that in a heavy-fighting week the number of reported AWD cases
falls. Did AWD really fall, or did fewer forms arrive? Looking only at
the reported numbers, you cannot tell. That is the problem this project
studies.

## A toy example in four lines of R

Each line below is one week. Read the code, run it, and look at the
output.

``` r

# Three weeks: first calm, then fighting, then calm again
true_cases <- c(100, 100, 100)

# The share of cases that get reported (0.9 means 90 per cent)
share_reported <- c(0.9, 0.5, 0.9)

# What the surveillance system shows us
reported <- true_cases * share_reported
reported
#> [1] 90 50 90
```

The reported numbers fell in week 2 (to 50) although nothing happened to
the true cases. Now the opposite story:

``` r

# True cases double in week 2, and the reporting share drops by half
true_cases <- c(100, 200, 100)
share_reported <- c(0.9, 0.45, 0.9)
true_cases * share_reported
#> [1] 90 90 90
```

This gives 90, 90, 90: a flat line. Real disease doubled and the reports
show nothing. The same reported series can come from very different
truths, so a method is needed that separates the two.

## How a study can help

We do not know the truth in real data. So we **make up** a world where
we do know it: we choose how many true cases there are and exactly how
conflict affects reporting. We then produce fake forms, hand them to
each method, and see whether the method finds the truth we hid. That is
a **simulation study**, and the rest of these vignettes build one.

This project is **only** a simulation study. Clinic-by-clinic EWARS
counts from Gaza are not available to us; what is public is the
Gaza-wide weekly totals printed in the WHO situation reports. So the
simulation does two jobs: it shows what those national totals can and
cannot tell us, and it shows what kind of data, if it existed, would
answer the question properly.

## Try this

1.  Change `share_reported` in the first toy example so week 3 is 0.2.
    What do the reports show?
2.  Find true cases and shares for three weeks that give reported counts
    of 80, 80, 80 while the truth rises each week.
3.  In your own words: why can a single weekly count never tell us which
    part (true cases or share reported) changed?

Next: *Simulating EWARS data*.
