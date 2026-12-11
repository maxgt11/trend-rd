# Trend Followers and Futures Prices: A Regression Discontinuity Design

STAT 5200 final project (Max Garcia-Tunon). Tests whether managed-money positions
and prices jump when a commodity futures market's trailing 12-month return crosses
zero, the signal behind time series momentum. The report is `paper/report.pdf`.

## Reproducing the results

1. Open `trend-rd.Rproj` in RStudio (R 4.5.2).
2. Run `renv::restore()` to install the package versions recorded in `renv.lock`.
3. Run `source("run_all.R")`. This rebuilds every table and figure and renders the report.

The raw data snapshots are committed, so the scripts never re-download them. To refresh
the data, delete the files in `data/raw/` and rerun.

## Structure

```
R/00_config.R           settings: tickers, CFTC codes, file paths, parameters
R/01_download_prices.R  Yahoo Finance daily futures prices (snapshot in data/raw/)
R/02_build_returns.R    daily log returns
R/03_volatility.R       ex-ante EWMA volatility (60-day center of mass)
R/04_download_cftc.R    CFTC Disaggregated COT managed-money positions
R/05_build_panel.R      weekly panel: running variable and outcomes
R/06_rd_first_stage.R   RD on managed-money positions
R/07_rd_returns.R       RD on forward returns
R/08_validity.R         density test, balance, placebo cutoffs, bandwidths
R/rd_helpers.R          shared RD functions
data/raw/               raw data snapshots (download dates recorded in the .txt files)
data/processed/         intermediate files, created by the scripts (not committed)
output/tables/          all tables as CSV
output/figures/         all figures
paper/report.Rmd        the report; reads everything from output/
```

## Data sources

- Yahoo Finance front-month futures prices, downloaded with `quantmod`.
- CFTC Disaggregated Commitments of Traders, futures only:
  https://www.cftc.gov/MarketReports/CommitmentsofTraders/HistoricalCompressed/index.htm
