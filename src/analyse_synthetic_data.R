# Produces reproducible, illustrative evidence from synthetic data only.

args <- commandArgs(trailingOnly = FALSE)
file_arg <- sub("^--file=", "", args[grepl("^--file=", args)])
script_dir <- dirname(normalizePath(file_arg))
package_root <- normalizePath(file.path(script_dir, ".."))
data_file <- file.path(package_root, "data", "synthetic_weekly_demand.csv")
report_dir <- file.path(package_root, "docs", "generated")
figure_dir <- file.path(report_dir, "figures")

if (!file.exists(data_file)) {
  stop("Synthetic data is missing. Run src/generate_synthetic_data.R first.")
}

demand <- read.csv(data_file, stringsAsFactors = FALSE)
required_columns <- c("week_start", "territory", "channel", "category", "temperature_c", "units")
stopifnot(identical(names(demand), required_columns))
stopifnot(nrow(demand) == 1463L, !anyNA(demand), all(demand$units >= 0))

demand$week_start <- as.Date(demand$week_start)
weekly <- aggregate(units ~ week_start, demand, sum)
weekly <- weekly[order(weekly$week_start), ]
stopifnot(nrow(weekly) > 104L, all(diff(weekly$week_start) == 7))

weekly$time <- seq_len(nrow(weekly))
weekly$week <- as.integer(format(weekly$week_start, "%V"))
holdout_size <- 52L
train_end <- nrow(weekly) - holdout_size
train <- weekly[seq_len(train_end), ]
holdout <- weekly[(train_end + 1L):nrow(weekly), ]

model <- lm(
  log(units) ~ time + sin(2 * pi * week / 52) + cos(2 * pi * week / 52) +
    sin(4 * pi * week / 52) + cos(4 * pi * week / 52),
  data = train
)
holdout$forecast <- exp(predict(model, newdata = holdout))
holdout$seasonal_naive <- weekly$units[(train_end - 51L):train_end]

mae <- function(actual, forecast) mean(abs(actual - forecast))
wape <- function(actual, forecast) sum(abs(actual - forecast)) / sum(abs(actual))
mase_scale <- mean(abs(train$units[53:nrow(train)] - train$units[1:(nrow(train) - 52L)]))
metrics <- data.frame(
  metric = c("MASE", "WAPE", "bias"),
  harmonic_regression = c(
    mae(holdout$units, holdout$forecast) / mase_scale,
    wape(holdout$units, holdout$forecast),
    sum(holdout$forecast - holdout$units) / sum(holdout$units)
  ),
  seasonal_naive = c(
    mae(holdout$units, holdout$seasonal_naive) / mase_scale,
    wape(holdout$units, holdout$seasonal_naive),
    sum(holdout$seasonal_naive - holdout$units) / sum(holdout$units)
  )
)

# Verify metric identities independently before writing evidence.
stopifnot(mase_scale > 0)
stopifnot(abs(metrics$harmonic_regression[metrics$metric == "MASE"] * mase_scale -
  mae(holdout$units, holdout$forecast)) < 1e-8)
stopifnot(abs(metrics$seasonal_naive[metrics$metric == "MASE"] * mase_scale -
  mae(holdout$units, holdout$seasonal_naive)) < 1e-8)
stopifnot(all(is.finite(unlist(metrics[-1]))))

calibration <- train[(nrow(train) - 51L):nrow(train), ]
pre_calibration <- train[seq_len(nrow(train) - 52L), ]
calibration_model <- update(model, data = pre_calibration)
calibration$forecast <- exp(predict(calibration_model, newdata = calibration))
p80_multiplier <- unname(quantile(calibration$units / calibration$forecast, 0.8, type = 8))
holdout$p80 <- holdout$forecast * p80_multiplier
p80_coverage <- mean(holdout$units <= holdout$p80)
stopifnot(p80_multiplier >= 1, p80_coverage >= 0, p80_coverage <= 1)
decision <- holdout[nrow(holdout), ]

dir.create(figure_dir, recursive = TRUE, showWarnings = FALSE)
write.csv(metrics, file.path(report_dir, "metrics.csv"), row.names = FALSE)

chart_values <- c(holdout$units, holdout$forecast, holdout$seasonal_naive)
chart_range <- range(chart_values)
x_position <- seq(70, 870, length.out = nrow(holdout))
y_position <- function(values) 410 - 340 * (values - chart_range[1]) / diff(chart_range)
points <- function(values) paste(sprintf("%.1f,%.1f", x_position, y_position(values)), collapse = " ")
chart <- c(
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 480" role="img" aria-labelledby="title desc">',
  '<title id="title">Synthetic holdout: actual and forecasts</title>',
  '<desc id="desc">Weekly actual demand, harmonic regression, and seasonal-naive forecasts over a 52-week fictional holdout.</desc>',
  '<rect width="900" height="480" fill="white"/>',
  '<text x="450" y="24" text-anchor="middle" font-family="sans-serif" font-size="18">Synthetic holdout: actual and forecasts</text>',
  '<line x1="70" y1="410" x2="870" y2="410" stroke="#6B778C"/>',
  '<line x1="70" y1="70" x2="70" y2="410" stroke="#6B778C"/>',
  sprintf('<polyline points="%s" fill="none" stroke="#172B4D" stroke-width="2"/>', points(holdout$units)),
  sprintf('<polyline points="%s" fill="none" stroke="#D9485F" stroke-width="2"/>', points(holdout$forecast)),
  sprintf('<polyline points="%s" fill="none" stroke="#6B778C" stroke-width="2" stroke-dasharray="7 5"/>', points(holdout$seasonal_naive)),
  sprintf('<text x="70" y="432" font-family="sans-serif" font-size="12">%s</text>', min(holdout$week_start)),
  sprintf('<text x="870" y="432" text-anchor="end" font-family="sans-serif" font-size="12">%s</text>', max(holdout$week_start)),
  sprintf('<text x="62" y="414" text-anchor="end" font-family="sans-serif" font-size="12">%.0f</text>', chart_range[1]),
  sprintf('<text x="62" y="74" text-anchor="end" font-family="sans-serif" font-size="12">%.0f</text>', chart_range[2]),
  '<line x1="95" y1="455" x2="120" y2="455" stroke="#172B4D" stroke-width="2"/><text x="126" y="459" font-family="sans-serif" font-size="12">Actual</text>',
  '<line x1="240" y1="455" x2="265" y2="455" stroke="#D9485F" stroke-width="2"/><text x="271" y="459" font-family="sans-serif" font-size="12">Harmonic regression</text>',
  '<line x1="480" y1="455" x2="505" y2="455" stroke="#6B778C" stroke-width="2" stroke-dasharray="7 5"/><text x="511" y="459" font-family="sans-serif" font-size="12">Seasonal naive</text>',
  '</svg>'
)
writeLines(chart, file.path(figure_dir, "holdout-forecast.svg"))

metric <- function(name, model_name) {
  sprintf("%.3f", metrics[metrics$metric == name, model_name])
}
report <- c(
  "# Reproducible synthetic-data results",
  "",
  "> These results use fictional data generated by this package. They do not measure a real business or verify private-source claims.",
  "",
  "## Evaluation",
  "",
  sprintf("The last %d weeks form a fixed holdout. A harmonic regression is compared with a same-week-last-year seasonal-naive forecast.", holdout_size),
  "",
  "| Metric | Harmonic regression | Seasonal naive |",
  "|---|---:|---:|",
  sprintf("| MASE | %s | %s |", metric("MASE", "harmonic_regression"), metric("MASE", "seasonal_naive")),
  sprintf("| WAPE | %s | %s |", metric("WAPE", "harmonic_regression"), metric("WAPE", "seasonal_naive")),
  sprintf("| Bias | %s | %s |", metric("bias", "harmonic_regression"), metric("bias", "seasonal_naive")),
  "",
  "MASE uses the mean absolute 52-week seasonal difference in the training data as its scale. WAPE and bias are ratios, not percentages.",
  "",
  "## Illustrative inventory decision",
  "",
  sprintf("Residual ratios from a separate 52-week calibration window give a P80 multiplier of %.3f. On the holdout, %.1f%% of actual values fell at or below the resulting P80 threshold.", p80_multiplier, 100 * p80_coverage),
  sprintf("For the final fictional week, the model gives a P50 plan of %.0f units and a P80 order-up-to level of %.0f units. This example shows how uncertainty changes a planning decision; it is not a recommendation for a real business.", decision$forecast, decision$p80),
  "",
  "![Synthetic holdout chart](figures/holdout-forecast.svg)",
  "",
  "## Reproduce",
  "",
  "Run `scripts/reproduce.sh` from any directory. The analysis validates the input schema, weekly continuity, row count, metric identities, and finite outputs before it writes this report."
)
writeLines(report, file.path(report_dir, "synthetic-results.md"))
message("Wrote synthetic analysis evidence to ", report_dir)
