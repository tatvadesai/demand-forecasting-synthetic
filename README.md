# Demand Forecasting Under Real Operating Constraints

An anonymised case study of a weekly demand-forecasting and inventory-planning system built for a regional consumer-goods distributor.

> This repository contains a synthetic dataset and a documented methodology. It intentionally excludes source sales data, customer and supplier names, locations, product names, transaction exports, forecast values, and Git history.

## Unverified private-case narrative

> **Evidence label:** This section describes an unverified private case. The public synthetic workflow does not reproduce or verify these statements.

### The business decision

The business needed a weekly-to-monthly planning view that separated the central demand forecast from uncertain add-ons, reconciled product categories, and gave procurement a P50 plan quantity plus a P80 order-up-to level.

The operational constraint mattered as much as model choice: the available history was short, demand levels changed between years, distributors ordered in lumpy inventory cycles, and stock-outs hid true demand.

### Method

- Aggregate transaction history to weekly series.
- Retain an early period solely for lag warm-up; train on later comparable years and reserve the most recent full year as holdout.
- Model the log of sales divided by the trailing 52-week average, allowing older data to teach seasonal shape without asserting that its absolute level still applies.
- Compare candidate models using rolling-origin validation. Select the method that outperformed the seasonal baseline while remaining stable across folds.
- Estimate P80 using empirical out-of-sample residuals rather than an unsupported parametric interval.
- The private-case narrative says component forecasts were reconciled to the most reliable aggregate forecast. This reconciliation claim is unverified in this public package.
- Revalidate each month against a standing, unseen fiscal-year period.

### Private-case evidence boundary

- **Unverified Extra Trees claim:** The private-case narrative records that Extra Trees was the selected aggregate model and beat the same-week-last-year baseline on a held-out period.
- **Unverified allocation claim:** The private-case narrative records that a recency-weighted allocation improved on a static prior-year allocation and that a more complex per-territory trend model was rejected.
- This public package does not claim to reverify private-case metrics. Publication still requires owner permission and metric verification by an authorised person against the private source.

## Verified public synthetic evidence

Reproducible, illustrative metrics from fictional data are generated in `docs/generated/synthetic-results.md`. They test only the public harmonic-regression workflow. They do not test Extra Trees, reconciliation, or territory allocation and must not be presented as private-case or business outcomes.

## What this project demonstrates

- Forecasting under data limitations rather than a leaderboard exercise.
- A documented, but unverified, private-case approach to model selection, uncertainty treatment, and post-model reconciliation.
- Decision-making from negative results.
- The distinction between predictable retail demand and lumpy distributor ordering.

## Public evidence boundary

| Claim type | Public status |
|---|---|
| Harmonic regression versus seasonal-naive on fictional weekly demand | Verified by `scripts/reproduce.sh` |
| Synthetic MASE, WAPE, bias, and P80 coverage | Verified and labelled synthetic |
| Extra Trees selection, forecast reconciliation, and territory allocation | Unverified private-case narrative |
| Real sales, inventory, procurement, or business impact | Excluded |

Resume and website copy must use only the verified synthetic figures unless an
authorised person reverifies a private claim against the restricted source.

## Limitations

- The source data did not fully capture downstream distributor inventory or order intent.
- Some demand was censored by stock-outs.
- Annual growth was regime-changing and cannot be reliably inferred from a handful of annual observations alone.
- This repository is a methodology case study, not reusable production software.

## Contents

- `docs/case-study.md` — full business and modelling narrative.
- `src/generate_synthetic_data.R` — generates an intentionally fictional weekly dataset with the same analytical shape.
- `src/analyse_synthetic_data.R` — verifies and evaluates the fictional dataset, then creates a chart, metrics table, and report.
- `scripts/check_public_package.sh` — rejects known restricted identifiers, unsafe data types, links, history, and missing evidence artifacts.

## Run the synthetic data generator

```bash
scripts/reproduce.sh
```

Requires base R and `rg` (ripgrep). The package check reports an installation command if `rg` is unavailable. The reproduction command can run from any directory. It regenerates the dataset and evidence, verifies metric identities, and runs the public-package controls.
