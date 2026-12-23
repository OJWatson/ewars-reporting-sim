# Simulated conflict intensity by governorate and week

Invented, not real data. Each governorate gets a slowly wandering
baseline (a random walk that is pulled back towards zero) plus a few
stylised episodes: heavy fighting in the north in late 2023, in Khan
Younis in early 2024 and in Rafah in May 2024, and a dip everywhere
during the January to March 2025 ceasefire. The result is standardised
over all cells to have mean 0 and standard deviation 1, so an effect
"per SD" means per one unit of this scale.

## Usage

``` r
conflict_z(weeks)
```

## Arguments

- weeks:

  Dates of the Monday that starts each week.

## Value

A matrix with one row per week and one column per governorate.
