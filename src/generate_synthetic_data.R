# Creates a fictional weekly demand dataset for documentation and visual examples.
# No source-business values, names, locations or product information are used.

set.seed(20260812)

args <- commandArgs(trailingOnly = FALSE)
file_arg <- sub("^--file=", "", args[grepl("^--file=", args)])
script_dir <- dirname(normalizePath(file_arg))
package_root <- normalizePath(file.path(script_dir, ".."))
out_dir <- file.path(package_root, "data")
dir.create(out_dir, showWarnings = FALSE)

weeks <- seq(as.Date("2022-04-04"), as.Date("2026-03-30"), by = "week")
territories <- paste0("Territory_", LETTERS[1:7])
grid <- expand.grid(week_start = weeks, territory = territories, KEEP.OUT.ATTRS = FALSE)
week_no <- as.integer(format(grid$week_start, "%V"))
year_index <- as.integer(format(grid$week_start, "%Y")) - 2022

seasonality <- 0.28 * sin(2 * pi * week_no / 52) +
  0.13 * cos(4 * pi * week_no / 52)
festival <- ifelse(week_no %in% c(42, 43, 44), 0.22, 0)
temperature <- 29 + 7 * sin(2 * pi * (week_no - 14) / 52) + rnorm(nrow(grid), 0, 1.2)
territory_effect <- rep(seq(-0.35, 0.35, length.out = length(territories)), each = length(weeks))
level <- exp(7.1 + territory_effect + 0.10 * year_index + seasonality + festival +
             0.018 * (temperature - mean(temperature)) + rnorm(nrow(grid), 0, 0.16))

synthetic <- data.frame(
  week_start = grid$week_start,
  territory = grid$territory,
  channel = sample(c("Distributor", "Direct_Retail"), nrow(grid), replace = TRUE, prob = c(0.8, 0.2)),
  category = sample(c("Core", "Other"), nrow(grid), replace = TRUE, prob = c(0.9, 0.1)),
  temperature_c = round(temperature, 1),
  units = round(level)
)

out_file <- file.path(out_dir, "synthetic_weekly_demand.csv")
write.csv(synthetic, out_file, row.names = FALSE)
message("Wrote synthetic weekly demand data to ", out_file)
