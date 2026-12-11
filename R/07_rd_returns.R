# 07_rd_returns.R
# Reduced form: do forward returns jump when the trailing 12-month return crosses zero?

source(here::here("R", "00_config.R"))
source(here::here("R", "rd_helpers.R"))
library(dplyr)
library(ggplot2)

panel <- readRDS(here("data", "processed", "rd_panel.rds")) %>%
  mutate(r1w_fwd = 100 * r1w_fwd,      # percent
         r4w_fwd = 100 * r4w_fwd,
         week    = as.numeric(date))

reduced_form <- bind_rows(
  rd_row(panel$r1w_fwd, panel$r12, panel$week, "1-week forward return"),
  rd_row(panel$r4w_fwd, panel$r12, panel$week, "4-week forward return")
)

write.csv(reduced_form, here("output", "tables", "rd_returns.csv"), row.names = FALSE)

h    <- reduced_form$bandwidth[2]
bins <- rd_bins(panel, "r4w_fwd")

p <- ggplot() +
  geom_point(data = bins, aes(bin, mean_y), size = 1.5) +
  geom_smooth(data = filter(panel, abs(r12) <= h) %>% mutate(side = r12 >= 0),
              aes(r12, r4w_fwd, group = side), method = "lm", se = TRUE,
              colour = "black", linewidth = 0.6) +
  geom_vline(xintercept = 0, linetype = "dashed") +
  labs(x = "Trailing 12-month log return", y = "4-week forward log return (%)") +
  theme_minimal()

ggsave(here("output", "figures", "rd_returns.png"), p, width = 7, height = 4.5)
