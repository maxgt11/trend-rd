# 04_download_cftc.R
# Downloads CFTC Disaggregated COT reports (futures only) and builds a weekly panel of
# managed-money positions for each market in CFTC_CODES.
# Zips are downloaded once into data/raw/cftc/ and reused on later runs.

source(here::here("R", "00_config.R"))
library(dplyr)

dir.create(CFTC_DIR, recursive = TRUE, showWarnings = FALSE)

read_cot <- function(fname) {
  dest <- file.path(CFTC_DIR, fname)
  if (!file.exists(dest)) {
    download.file(paste0(CFTC_URL, fname), dest, mode = "wb")
  }
  inner <- unzip(dest, list = TRUE)$Name[1]
  df <- read.csv(unz(dest, inner), colClasses = "character")
  data.frame(code      = trimws(df$CFTC_Contract_Market_Code),
             cftc_name = df$Market_and_Exchange_Names,
             date      = as.Date(df$Report_Date_as_YYYY.MM.DD),
             oi        = as.numeric(df$Open_Interest_All),
             mm_long   = as.numeric(df$M_Money_Positions_Long_All),
             mm_short  = as.numeric(df$M_Money_Positions_Short_All),
             mm_spread = as.numeric(df$M_Money_Positions_Spread_All))
}

cot_all <- bind_rows(lapply(CFTC_FILES, read_cot))

meta <- file.path(CFTC_DIR, "download_date.txt")
if (!file.exists(meta)) writeLines(as.character(Sys.Date()), meta)

# Keep our markets and attach our market names
code_to_market <- setNames(names(CFTC_CODES), CFTC_CODES)

cot <- cot_all %>%
  filter(code %in% CFTC_CODES) %>%
  mutate(market = unname(code_to_market[code]),
         net_mm = (mm_long - mm_short) / oi) %>%
  arrange(market, date)

# Checks
missing <- setdiff(names(CFTC_CODES), unique(cot$market))
if (length(missing) > 0) message("No CFTC data found for: ", paste(missing, collapse = ", "))
stopifnot(!anyDuplicated(cot[c("market", "date")]))   # one report per market per week

saveRDS(cot, here("data", "processed", "cot_weekly.rds"))

# Name table: confirms each code maps to the intended contract
cftc_markets <- cot %>%
  group_by(market, code) %>%
  summarise(cftc_names = paste(unique(cftc_name), collapse = " | "),
            start = min(date), end = max(date), n_weeks = n(),
            mean_net = mean(net_mm, na.rm = TRUE),
            .groups = "drop")

write.csv(cftc_markets, here("output", "tables", "cftc_markets.csv"), row.names = FALSE)
