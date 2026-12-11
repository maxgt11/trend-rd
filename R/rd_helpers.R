# rd_helpers.R
# Shared functions for the RD scripts.

library(rdrobust)

# Runs rdrobust at cutoff c and returns one tidy row:
# conventional estimate, robust bias-corrected CI and p-value, bandwidth, effective N.
rd_row <- function(y, x, cluster, label, c = 0, h = NULL) {
  keep <- !is.na(y) & !is.na(x)
  fit  <- if (is.null(h)) {
    rdrobust(y[keep], x[keep], c = c, cluster = cluster[keep])
  } else {
    rdrobust(y[keep], x[keep], c = c, h = h, cluster = cluster[keep])
  }
  data.frame(spec      = label,
             estimate  = unname(fit$coef[1]),
             ci_low    = unname(fit$ci["Robust", 1]),
             ci_high   = unname(fit$ci["Robust", 2]),
             p_robust  = unname(fit$pv["Robust", 1]),
             bandwidth = unname(fit$bws["h", 1]),
             n_eff     = sum(fit$N_h))
}

# Binned means for RD plots
rd_bins <- function(df, y, width = 0.025, range = 0.5) {
  df %>%
    dplyr::filter(abs(r12) <= range, !is.na(.data[[y]])) %>%
    dplyr::mutate(bin = floor(r12 / width) * width + width / 2) %>%
    dplyr::group_by(bin) %>%
    dplyr::summarise(mean_y = mean(.data[[y]]), n = dplyr::n(), .groups = "drop")
}
