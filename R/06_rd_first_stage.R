# 06_rd_first_stage.R
# First stage: does the next-week change in managed-money net position jump
# when the trailing 12-month return crosses zero?

source(here::here("R", "00_config.R"))
source(here::here("R", "rd_helpers.R"))
library(dplyr)
library(ggplot2)

panel <- readRDS(here("data", "processed", "rd_panel.rds")) %>%
  mutate(d_net_fwd = 100 * d_net_fwd,        # percentage points of open interest
         week      = as.numeric(date))

# Next report's net position, and the same demeaned by market.
# Grouped so lead() never crosses markets.
panel <- panel %>%
  group_by(market) %>%
  mutate(net_level    = 100 * dplyr::lead(net_mm),
         net_level_dm = net_level - mean(net_level, na.rm = TRUE)) %>%
  ungroup()

first_stage <- bind_rows(
  rd_row(panel$d_net_fwd, panel$r12, panel$week, "Change in net position, 12m signal"),
  rd_row(panel$d_net_fwd, panel$r12, as.numeric(factor(panel$market)),
         "Change in net position, 12m signal, clustered by market"),
  rd_row(panel$net_level, panel$r12, panel$week, "Level of net position, 12m signal"),
  rd_row(panel$net_level, panel$r12, as.numeric(factor(panel$market)),
         "Level of net position, 12m signal, clustered by market"),
  rd_row(panel$net_level_dm, panel$r12, panel$week,
         "Level of net position (demeaned by market), 12m signal"),
  rd_row(panel$d_net_fwd, panel$r3,  panel$week, "Change in net position, 3m signal")
)

write.csv(first_stage, here("output", "tables", "rd_first_stage.csv"), row.names = FALSE)

# RD plot: binned means plus a linear fit on each side within the optimal bandwidth
h    <- first_stage$bandwidth[1]
bins <- rd_bins(panel, "d_net_fwd")

p <- ggplot() +
  geom_point(data = bins, aes(bin, mean_y), size = 1.5) +
  geom_smooth(data = filter(panel, abs(r12) <= h) %>% mutate(side = r12 >= 0),
              aes(r12, d_net_fwd, group = side), method = "lm", se = TRUE,
              colour = "black", linewidth = 0.6) +
  geom_vline(xintercept = 0, linetype = "dashed") +
  labs(x = "Trailing 12-month log return",
       y = "Next-week change in managed-money net position (pp of OI)") +
  theme_minimal()

ggsave(here("output", "figures", "rd_first_stage.png"), p, width = 7, height = 4.5)
