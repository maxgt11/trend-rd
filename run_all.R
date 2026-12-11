# run_all.R
# Reproduces every result in the project, in order.

source(here::here("R", "01_download_prices.R"))
source(here::here("R", "02_build_returns.R"))
source(here::here("R", "03_volatility.R"))
source(here::here("R", "04_download_cftc.R"))
source(here::here("R", "05_build_panel.R"))
source(here::here("R", "06_rd_first_stage.R"))
source(here::here("R", "07_rd_returns.R"))
source(here::here("R", "08_validity.R"))
rmarkdown::render(here::here("paper", "report.Rmd"))
