# 08_validity.R
# Validity and robustness checks for the RD:
# density at the cutoff, balance on predetermined variables, placebo cutoffs,
# bandwidth sensitivity, and the contemporaneous (same-week) position change.

source(here::here("R", "00_config.R"))
source(here::here("R", "rd_helpers.R"))
library(dplyr)
library(rddensity)

panel <- readRDS(here("data", "processed", "rd_panel.rds")) %>%
  mutate(week      = as.numeric(date),
         d_net_lag = 100 * d_net_lag,
         log_oi    = log(oi)) %>%
  group_by(market) %>%
  mutate(net_level    = 100 * dplyr::lead(net_mm),
         net_level_dm = net_level - mean(net_level, na.rm = TRUE)) %>%
  ungroup()

# 1. Density of the running variable at zero (no bunching expected: nobody controls a 12-month return)
dens <- rddensity(X = panel$r12, c = 0)
density_test <- data.frame(test = "Density of 12-month return at zero", p_value = dens$test$p_jk)
write.csv(density_test, here("output", "tables", "rd_density.csv"), row.names = FALSE)

# 2. Balance: predetermined variables should not jump at the cutoff
balance <- bind_rows(
  rd_row(panel$sigma,  panel$r12, panel$week, "Ex-ante volatility"),
  rd_row(panel$log_oi, panel$r12, panel$week, "Log open interest")
)
write.csv(balance, here("output", "tables", "rd_balance.csv"), row.names = FALSE)

# 3. Placebo cutoffs for the level result: jumps should appear only at zero
placebo <- bind_rows(lapply(c(-0.2, -0.1, 0.1, 0.2), function(c0) {
  sub <- if (c0 < 0) filter(panel, r12 < 0) else filter(panel, r12 >= 0)   # stay on one side of the true cutoff
  rd_row(sub$net_level_dm, sub$r12, sub$week, paste("Placebo cutoff at", c0), c = c0)
}))
write.csv(placebo, here("output", "tables", "rd_placebo.csv"), row.names = FALSE)

# 4. Bandwidth sensitivity for the level result
h_opt <- rd_row(panel$net_level_dm, panel$r12, panel$week, "Optimal bandwidth")$bandwidth
bandwidths <- bind_rows(
  rd_row(panel$net_level_dm, panel$r12, panel$week, "Half the optimal bandwidth",   h = h_opt / 2),
  rd_row(panel$net_level_dm, panel$r12, panel$week, "Optimal bandwidth",            h = h_opt),
  rd_row(panel$net_level_dm, panel$r12, panel$week, "Double the optimal bandwidth", h = 2 * h_opt)
)
write.csv(bandwidths, here("output", "tables", "rd_bandwidths.csv"), row.names = FALSE)

# 5. Contemporaneous position change (same week as the signal; see reverse-causality caveat)
contemporaneous <- rd_row(panel$d_net_lag, panel$r12, panel$week,
                          "Same-week change in net position")
write.csv(contemporaneous, here("output", "tables", "rd_contemporaneous.csv"), row.names = FALSE)
