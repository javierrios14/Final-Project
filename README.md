# Can Financial Fundamentals Predict Stock Returns?

An Intro to Data Science final project testing whether public financial indicators can predict annual stock returns for S&P 500 companies, using linear regression in R.

> **Update (Dec 2026):** Reviewing this repo after the class, I found a data bug in the original analysis — annual returns were joined to fundamentals by ticker only, so every return was duplicated across all years of fundamentals (n = 8,871 rows, most of them mismatched). The analysis below is the **fixed, rerun version**: returns matched to the same year's fundamentals only (n = 1,289 company-years). The headline finding changed, which is exactly why the fix mattered. Original vs. fixed numbers are compared at the bottom.

## Research question

Can we predict how well a stock will perform using public financial data? Professional analysts spend enormous time and money trying to predict the market — this project runs a much simpler test: one linear regression on a handful of fundamental indicators.

## Key findings (fixed version)

- **Current Ratio was the only statistically significant predictor** (p = 0.008): higher current ratio was associated with slightly higher annual returns.
- **EPS was no longer significant at the 5% level** (estimate +0.32% return per dollar of EPS, p = 0.077) — in the original buggy version it looked highly significant (p < 0.001) only because duplicated rows made the sample look ~7x larger than it really was.
- **Overall predictive power is still low (R² = 0.022)** — the six indicators together explain about 2.2% of the variation in annual returns.
- Operating Margin showed a weak negative association (p = 0.076); Profit Margin, After-Tax ROE, and Total Revenue showed no clear effect.
- The takeaway is unchanged, and stronger for being honest: fundamentals have a small statistical relationship with returns, but prices also reflect news, global events, and human behavior, so fundamentals alone can't predict the market.

### Regression results

| Indicator | Estimate | Std. error | p-value |
|---|---|---|---|
| Intercept | 14.00 | 1.91 | < 0.001 |
| Earnings Per Share | 0.32 | 0.18 | 0.077 |
| Profit Margin | 0.05 | 0.12 | 0.650 |
| Operating Margin | -0.17 | 0.10 | 0.076 |
| After Tax ROE | -0.003 | 0.003 | 0.335 |
| Total Revenue | ~0 (per dollar) | — | 0.108 |
| Current Ratio | 0.018 | 0.007 | 0.008 |

n = 1,289 company-years, R² = 0.022, adjusted R² = 0.018.

## Data

[Kaggle: NYSE / S&P 500 stock data](https://www.kaggle.com/datasets/dgawlik/nyse) — company fundamentals and daily stock prices. Prices span 2010–2016; fundamentals are mostly 2012–2016, so the matched sample covers those years.

- `fundamentals.csv` (included in this repo): company financial indicators (KPIs) by year.
- `prices-split-adjusted.csv` and `securities.csv` (download from Kaggle, not committed here): daily prices and company info.

Cleaning and feature engineering, done in R:

1. Removed rows with missing values.
2. Engineered the target variable, **annual return**: percentage change between a stock's first and last closing price each year.
3. Merged fundamentals with annual returns **on ticker and year** into one analysis dataset.

## Method

Linear regression of annual return on six indicators: Earnings Per Share, Profit Margin, Operating Margin, After-Tax ROE, Total Revenue, and Current Ratio.

## Results in detail

### Coefficient plot
![Coefficient plot](what_matters.svg)

Only Current Ratio (blue) clears p < 0.05. EPS has the largest point estimate but its error bar crosses into "could be noise" territory once the duplicated rows are removed.

### EPS vs. annual return
![EPS scatter plot](eps_vs_return.svg)

Each dot is one company in one year. The upward slope is still there, but the scatter is wide — a weak relationship buried in noise, consistent with the low R².

### Residual plot
![Residual plot](how_far_off.svg)

Each dot is the gap between predicted and actual return. Dots scatter randomly around the zero line, so the model isn't systematically over- or under-predicting — it's just imprecise.

## What changed in the fix

| | Original (class version) | Fixed (Dec 2026) |
|---|---|---|
| Join | Ticker only (returns duplicated across years) | Ticker + year |
| n | 8,871 | 1,289 |
| R² | 0.007 | 0.022 |
| EPS estimate | +0.38, p < 0.001 | +0.32, p = 0.077 |
| Significant predictors | EPS, Total Revenue, Current Ratio | Current Ratio only |

The bug inflated the sample size, which shrank standard errors and made weak effects look highly significant. The corrected model actually explains *more* variance (R² 0.022 vs. 0.007) with far fewer, correctly matched rows.

One extra check: matching fundamentals from year Y to returns in year Y+1 (a stricter "prediction" setup, since year-Y fundamentals are only fully known after year Y ends) gives R² = 0.017 and flips EPS negative (-0.61, p < 0.001) — high-EPS years tend to be followed by weaker returns, consistent with good news already being priced in.

## Tools

- R: tidyverse, ggplot2, broom, gtsummary
- Linear regression, data cleaning, data visualization

## How to run

1. Download `prices-split-adjusted.csv` and `securities.csv` from the [Kaggle dataset](https://www.kaggle.com/datasets/dgawlik/nyse) and place them next to `fundamentals.csv`.
2. Install packages once: `install.packages(c("tidyverse", "broom", "gtsummary"))`
3. Run `Final Project R Script.R` in RStudio or with `Rscript`.

## Limitations

- Fundamentals cover mostly 2012–2016, a strong bull-market window, so results may not generalize.
- Same-year matching is an association test, not a true forecast: full-year fundamentals are reported after the year ends (see the Y → Y+1 check above).
- Annual returns are noisy; most of what moves a stock in a year isn't in these fundamentals.
- Outliers were filtered for plotting but not for fitting the model.
- Total Revenue enters unscaled, so its coefficient is ~0 per dollar; log revenue would be easier to interpret.
