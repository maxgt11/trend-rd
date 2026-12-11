# 05_build_panel.R
# Builds the weekly market panel for the RD: one row per market per CFTC report date (Tuesday).
# Running variable: trailing 52-week log return through the report date.
# Outcomes: next-week change in managed-money net position; 1- and 4-week forward returns.

source(here::here("R", "00_config.R"))
library(dplyr)

daily <- readRDS(here("data", "processed", "daily_vol.rds"))
cot   <- readRDS(here("data", "processed", "cot_weekly.rds"))

# Value of a daily series on the last trading day on or before each date in x.
# NA if x falls outside the market's price history.
value_at <- function(dates, values, x) {
  i   <- findInterval(as.numeric(x), as.numeric(dates))
  out <- ifelse(i > 0, values[pmax(i, 1)], NA_real_)
  out[x < min(dates) | x > max(dates)] <- NA_real_
  out
}

build_market <- function(m) {
  p  <- daily %>% filter(market == m) %>% arrange(date)
  cs <- cumsum(ifelse(is.na(p$ret), 0, p$ret))     # cumulative log return
  lp <- function(x) value_at(p$date, cs, x)

  cot %>%
    filter(market == m) %>%
    arrange(date) %>%
    mutate(r12       = lp(date) - lp(date - LOOKBACK_DAYS),
           r3        = lp(date) - lp(date - 91),
           r1w_fwd   = lp(date + 7)  - lp(date),
           r4w_fwd   = lp(date + 28) - lp(date),
           r1w_lag   = lp(date) - lp(date - 7),
           sigma     = value_at(p$date, p$sigma, date),
           next_gap  = as.numeric(dplyr::lead(date) - date),
           d_net_fwd = ifelse(next_gap <= 8, dplyr::lead(net_mm) - net_mm, NA),
           d_net_lag = net_mm - dplyr::lag(net_mm),
           cross     = sign(r12) != sign(dplyr::lag(r12)))
}

panel <- bind_rows(lapply(names(CFTC_CODES), build_market)) %>%
  filter(!is.na(r12))

saveRDS(panel, here("data", "processed", "rd_panel.rds"))

# Descriptive table: sample and number of zero crossings per market
panel_summary <- panel %>%
  group_by(market) %>%
  summarise(start      = min(date),
            end        = max(date),
            n_weeks    = n(),
            crossings  = sum(cross, na.rm = TRUE),
            mean_net   = mean(net_mm, na.rm = TRUE),
            sd_d_net   = sd(d_net_fwd, na.rm = TRUE))

write.csv(panel_summary, here("output", "tables", "panel_summary.csv"), row.names = FALSE)
