# 00_config.R
# All settings for the project. Every other script sources this file.

library(here)

# --- Prices (Yahoo front-month futures; same snapshot as the TSMOM replication) ---
TICKERS <- c(
  crude = "CL=F", brent = "BZ=F", natgas = "NG=F", heatoil = "HO=F", rbob = "RB=F",
  gold = "GC=F", silver = "SI=F", platinum = "PL=F", copper = "HG=F",
  corn = "ZC=F", wheat = "ZW=F", soybeans = "ZS=F", soymeal = "ZM=F", soyoil = "ZL=F",
  coffee = "KC=F", cocoa = "CC=F", sugar = "SB=F", cotton = "CT=F",
  cattle = "LE=F", hogs = "HE=F"
)

START_DATE <- "1990-01-01"

RAW_PRICES <- here("data", "raw", "yahoo_futures.csv")
RAW_META   <- here("data", "raw", "yahoo_futures_download_date.txt")

# Market-specific start dates, overriding START_DATE.
# Platinum: Yahoo is missing roughly half of trading days in 2006-2009.
MARKET_START <- c(platinum = "2010-01-01")

# Annualization (MOP 2012)
TRADING_DAYS <- 261

# Ex-ante volatility (used for vol-scaled running variable and balance checks)
VOL_COM    <- 60     # center of mass of EWMA weights, in days
TARGET_VOL <- 0.40

# --- CFTC Disaggregated Commitments of Traders (futures only, weekly, as of Tuesday) ---
CFTC_URL   <- "https://www.cftc.gov/files/dea/history/"
CFTC_FILES <- c("fut_disagg_txt_hist_2006_2016.zip",
                paste0("fut_disagg_txt_", 2017:2026, ".zip"))
CFTC_DIR   <- here("data", "raw", "cftc")

# CFTC contract market codes for each Yahoo market.
# Verified by the name table that 04_download_cftc.R writes (output/tables/cftc_markets.csv).
# Brent excluded: CFTC covers only NYMEX's small Brent contract (from 2011);
# most Brent speculation trades on ICE Futures Europe, which the CFTC does not report.
CFTC_CODES <- c(
  crude = "067651", natgas = "023651", heatoil = "022651", rbob = "111659",
  gold = "088691", silver = "084691", platinum = "076651", copper = "085692",
  corn = "002602", wheat = "001602", soybeans = "005602", soymeal = "026603", soyoil = "007601",
  coffee = "083731", cocoa = "073732", sugar = "080732", cotton = "033661",
  cattle = "057642", hogs = "054642"
)

# --- RD panel ---
LOOKBACK_DAYS <- 364   # trailing 52-week window for the trend signal

# Folders the scripts write to. data/processed is git-ignored, so it doesn't exist on a fresh clone.
for (d in c(here("data", "processed"), here("output", "tables"), here("output", "figures"))) {
  dir.create(d, recursive = TRUE, showWarnings = FALSE)
}
