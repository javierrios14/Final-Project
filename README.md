# Can Financial Fundamentals Predict Stock Returns?

An Intro to Data Science final project testing whether public financial indicators can predict annual stock returns for S&P 500 companies (2010–2016), using linear regression in R.

## Research question

Can we predict how well a stock will perform using public financial data? Professional analysts spend enormous time and money trying to predict the market — this project runs a much simpler test: one linear regression on a handful of fundamental indicators.

## Key findings

- **Earnings Per Share (EPS) was the only clearly significant predictor.** Each additional dollar of EPS was associated with about a 0.38% higher annual return.
- **The model's overall predictive power was very low (R² = 0.0007)** — the indicators explain roughly 0.07% of the variation in annual returns.
- Current Ratio and Total Revenue showed small effects; Profit Margin, Operating Margin, and Return on Equity showed little to none.
- The takeaway: fundamentals have a real but tiny statistical relationship with returns. Prices also reflect news, global events, and human behavior, so fundamentals alone can't predict the market — but they can be one small input among many.

## Data

[Kaggle: NYSE / S&P 500 stock data](https://www.kaggle.com/datasets/dgawlik/nyse) — company fundamentals and daily stock prices, 2010–2016.

- `fundamentals.csv` (included in this repo): company financial indicators (KPIs) by year.
- `prices-split-adjusted.csv` and `securities.csv` (download from Kaggle, not committed here): daily prices and company info.

Cleaning and feature engineering, done in R:

1. Removed rows with missing values.
2. Engineered the target variable, **annual return**: percentage change between a stock's first and last closing price each year.
3. Merged fundamentals with annual returns into one analysis dataset.

## Method

Linear regression of annual return on six indicators: Earnings Per Share, Profit Margin, Operating Margin, After-Tax ROE, Total Revenue, and Current Ratio. Results presented with a `gtsummary` regression table, a coefficient plot, an EPS scatter plot, and a residual (model diagnostic) plot.

## Results in detail

### Regression table
![Regression table](Rplot.png)

EPS has the strongest significance of any indicator: roughly +0.38% annual return per dollar of EPS. Current Ratio and Total Revenue show some influence, but far less.

### Coefficient plot
![Coefficient plot](what_matters.png)

The same result visually — EPS dominates, Current Ratio is small and positive, and the remaining indicators are near zero or negative. Blue bars are statistically significant; gray bars are not.

### EPS vs. annual return
![EPS scatter plot](eps_vs_return.png)

Each dot is one company in one year. The red regression line slopes upward, and negative-EPS companies cluster below zero returns — but the scatter is wide, which is exactly what a tiny R² looks like: a real relationship, buried in noise.

### Residual plot
![Residual plot](how_far_off.png)

Each dot is the gap between predicted and actual return. Dots scatter randomly around the red zero line and the orange smooth sits on zero, so the model isn't systematically over- or under-predicting — it's just imprecise, especially in the middle of the range.

## Tools

- R: tidyverse, ggplot2, broom, gtsummary
- Linear regression, data cleaning, data visualization

## How to run

1. Download `prices-split-adjusted.csv` and `securities.csv` from the [Kaggle dataset](https://www.kaggle.com/datasets/dgawlik/nyse) and place them next to `fundamentals.csv`.
2. Install packages once: `install.packages(c("tidyverse", "broom", "gtsummary"))`
3. Run `Final Project R Script.R` in RStudio or with `Rscript`.

## Limitations

- One model, six indicators, 2010–2016 only — a strong bull-market window, so results may not generalize.
- Annual returns are noisy; most of what moves a stock in a year isn't in these fundamentals.
- Outliers were filtered for plotting but not for fitting the model.
