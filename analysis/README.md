Run from the repository root, in order.

- `01_one_example.R`: one simulated dataset per scenario, four estimators against the truth, to `plots/`.
- `02_sim_study.R`: repeated simulations, scored; summary tables to `data-out/`.
- `03_sim_study_cluster.R`: the full study (100 repetitions x 6 scenarios) as 60 DIDE cluster tasks; every repetition to `../inst/extdata/`.
