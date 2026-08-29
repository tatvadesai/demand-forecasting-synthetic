# Case study: forecasting demand when history is short and decisions cannot wait

> **Evidence label — unverified private-case narrative:** The context, evaluation design, modelling choices, and decision narrative below have not been verified against the private source. The public synthetic evidence is separate and does not test Extra Trees, reconciliation, or territory allocation.

## Context

The unverified private-case narrative describes a regional consumer-goods distributor that needed a practical plan for inventory and monthly procurement. It says the goal was not simply to minimise a modelling score: it was to make a defendable P50 plan, quantify an order-up-to buffer, reconcile product groups, and clearly flag what the model could not know. This reconciliation claim is not verified by the public package.

## Evaluation design

The pipeline used weekly Monday-start series. An early year supplied lag context only; later comparable years supplied model training; the most recent completed fiscal year was held out. Rolling-origin folds preserved time order and prevented future information from leaking into the past.

The primary scale-free metric was Mean Absolute Scaled Error (MASE). Values below 1 mean the method beat a same-week-last-year baseline. **Unverified private-case allocation methodology:** The narrative says WAPE was used for the territory-allocation experiment, where the question was how accurately an already-known aggregate could be split across territories. This public package does not independently verify that methodology or any private-case values.

## Modelling choices

The target was log-normalised by the trailing 52-week average. Calendar features, normalised lags, rolling summaries, festival indicators, and weather features captured seasonality without treating an old absolute sales level as a current one.

**Unverified private-case Extra Trees claim:** The private-case narrative says an Extra Trees model was selected from a multi-model comparison because it consistently beat the seasonal baseline without overreacting to a one-year level shift. It also says the final system calibrated systematic bias from holdout results and calculated the P80 multiplier from empirical out-of-sample residuals. The public synthetic workflow does not use or evaluate Extra Trees.

## Decision that mattered

**Unverified private-case allocation claim:** The private-case narrative says one experiment tested whether each territory should receive its own monthly trend model and failed. It says the model chased a temporary spike, produced material upward bias, and missed the later recovery. It also says the system retained a simpler, recency-weighted multi-year allocation method. The public synthetic workflow does not reproduce this experiment. Exact private-case metrics are deliberately omitted until an authorised person reverifies them against the private source.

This is a central portfolio lesson: a model should be kept only when it improves the decision, not when it is more sophisticated.

## Public reproducibility evidence

The package includes a separate synthetic-data evaluation. It regenerates fictional weekly demand, reserves the final 52 weeks, compares harmonic regression with a seasonal-naive baseline, verifies the metric calculations, and writes a chart and report to `docs/generated/`. These illustrative results test only the public workflow. They are not evidence for the private-case Extra Trees, reconciliation, or allocation claims, and they are not evidence of private business performance.

## What would improve the system

The highest-value additions are distributor inventory, order intent before seasonal pre-loading, and SKU-level stock-out records. Those inputs resolve business uncertainty that more model tuning cannot.
