# Scenarios: what conflict does in the simulated world

Each scenario sets how strongly conflict changes things. Effects are per
SD of local conflict intensity.

- `beta`: log-odds that a facility sends in its weekly form (reporting)

- `kappa`: log-odds that an open facility closes that week (reporting)

- `gamma`: log-odds that a sick person reaches a facility (access; hits
  every syndrome and every other visit)

- `delta`: log of true incidence, one value per syndrome (real disease)

- `lambda`: log of the mean delay in sending the form (reporting)

- `eta`: log of other (non-syndrome) consultations, for example injuries

## Usage

``` r
ewars_scenarios()
```

## Value

A named list of scenarios: none, reporting, access, disease, all,
all_injuries.
