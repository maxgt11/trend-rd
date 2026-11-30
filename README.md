# Trend Followers and Futures Prices: A Regression Discontinuity Design

STAT 5200 final project. Tests whether commodity trend followers move prices
when a market's trailing 12-month return crosses zero, using CFTC managed-money
positions and a regression discontinuity at the zero cutoff.

## Reproducing the results

1. Open `trend-rd.Rproj` in RStudio.
2. Run `renv::restore()` to install the package versions used.
3. Run `source("run_all.R")`.

Raw data snapshots are in `data/raw/`. All tables and figures are written to `output/`.
