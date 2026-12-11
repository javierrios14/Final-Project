# Final Project - Can Financial Fundamentals Predict Stock Returns?
# Intro to Data Science final project: linear regression of annual S&P 500
# stock returns (2010-2016) on six fundamental indicators.
#
# Data: Kaggle NYSE dataset (https://www.kaggle.com/datasets/dgawlik/nyse)
#   - fundamentals.csv            (included in this repo)
#   - prices-split-adjusted.csv   (download from Kaggle)
#   - securities.csv              (download from Kaggle)
# Packages (install once): install.packages(c("tidyverse", "broom", "gtsummary"))

library(tidyverse)
library(broom)
library(gtsummary)

# ---- Load data -------------------------------------------------------------
fundamentals <- read.csv("fundamentals.csv")
adjusted_prices <- read.csv("prices-split-adjusted.csv")
securities <- read.csv("securities.csv")

# ---- Explore: check for missing values -------------------------------------
sum(is.na(fundamentals))
sum(is.na(securities))
sum(is.na(adjusted_prices))

# ---- Clean fundamentals ------------------------------------------------------
# Drop the index column Kaggle adds, then remove incomplete rows.
fundamentals <- fundamentals |>
  select(-any_of(c("X", "x"))) |>
  drop_na()

# ---- Engineer the target: annual return --------------------------------------
# Percentage change between each stock's first and last closing price per year.
annual_returns <- adjusted_prices |>
  mutate(date = as.Date(date), year = format(date, "%Y")) |>
  arrange(symbol, date) |>
  group_by(symbol, year) |>
  summarise(
    start_price = first(close),
    end_price = last(close),
    .groups = "drop"
  ) |>
  mutate(annual_return = (end_price - start_price) / start_price * 100)

# ---- Merge fundamentals with annual returns ----------------------------------
# Join on ticker AND year: each annual return is matched only with that same
# year's fundamentals. (The original class version joined on ticker only,
# duplicating every return across all years of fundamentals; fixing this
# shrank n from 8,871 to 1,289 and changed the findings - see README.)
fundamentals <- fundamentals |>
  mutate(year = format(as.Date(Period.Ending), "%Y"))

stocks <- annual_returns |>
  inner_join(fundamentals, by = c("symbol" = "Ticker.Symbol", "year" = "year")) |>
  select(-Period.Ending)

# ---- Select model variables ----------------------------------------------------
data_model <- stocks |>
  select(
    annual_return,
    Earnings.Per.Share,
    Profit.Margin,
    Operating.Margin,
    After.Tax.ROE,
    Total.Revenue,
    Current.Ratio
  ) |>
  drop_na()

# ---- Fit the linear regression model -------------------------------------------
model <- lm(
  annual_return ~ Earnings.Per.Share + Profit.Margin + Operating.Margin +
    After.Tax.ROE + Total.Revenue + Current.Ratio,
  data = data_model
)

summary(model)

# ---- Regression table (gtsummary) ------------------------------------------------
tbl_regression(
  model,
  label = list(
    Earnings.Per.Share ~ "Earnings Per Share",
    Profit.Margin ~ "Profit Margin",
    Operating.Margin ~ "Operating Margin",
    After.Tax.ROE ~ "Return on Equity",
    Total.Revenue ~ "Total Revenue",
    Current.Ratio ~ "Current Ratio"
  )
) |>
  bold_p(t = 0.05) |>
  bold_labels() |>
  add_significance_stars() |>
  modify_header(label = "Financial Indicator") |>
  modify_caption("Linear Regression of Predictors of Annual Stock Return")

# ---- Plot 1: EPS vs. annual return -----------------------------------------------
ggplot(
  data_model |>
    filter(
      Earnings.Per.Share > -30, Earnings.Per.Share < 30,
      annual_return > -50, annual_return < 100
    ),
  aes(x = Earnings.Per.Share, y = annual_return)
) +
  geom_point(alpha = 0.2, color = "steelblue", size = 1.5) +
  geom_density_2d(color = "orange", alpha = 1) +
  geom_smooth(method = "lm", color = "red", se = TRUE) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray40") +
  labs(
    title = "Does Higher EPS Predict Better Returns?",
    subtitle = "Each dot equals one S&P 500 company in a given year (2010-2016)",
    x = "Earnings Per Share (USD)",
    y = "Annual Return (%)"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    plot.subtitle = element_text(color = "gray40", size = 10)
  )

# ---- Plot 2: residuals (how far off were the predictions?) ------------------------
data_model$fitted <- fitted(model)
data_model$residuals <- residuals(model)

ggplot(
  data_model |>
    filter(fitted > 5, fitted < 25, residuals > -75, residuals < 100),
  aes(x = fitted, y = residuals)
) +
  geom_point(alpha = 0.2, color = "steelblue", size = 1.5) +
  geom_hline(yintercept = 0, color = "red", linetype = "dashed", linewidth = 0.8) +
  geom_smooth(se = FALSE, color = "orange", linewidth = 1) +
  labs(
    title = "How Far Off Were Our Predictions?",
    subtitle = "Each dot shows the gap between predicted and actual stock return",
    x = "Predicted Annual Return (%)",
    y = "Prediction Error (%)",
    caption = "A perfect model would have all dots randomly scattered around the red line"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    plot.subtitle = element_text(color = "gray40", size = 10)
  )

# ---- Plot 3: coefficient plot (which indicators matter?) ----------------------------
tidy(model) |>
  filter(term != "(Intercept)") |>
  mutate(
    term = recode(
      term,
      "Earnings.Per.Share" = "Earnings Per Share",
      "Profit.Margin" = "Profit Margin",
      "Operating.Margin" = "Operating Margin",
      "After.Tax.ROE" = "Return on Equity",
      "Total.Revenue" = "Total Revenue",
      "Current.Ratio" = "Current Ratio"
    ),
    significant = p.value < 0.05
  ) |>
  ggplot(aes(x = reorder(term, estimate), y = estimate)) +
  geom_col(aes(fill = significant), show.legend = TRUE) +
  geom_errorbar(
    aes(ymin = estimate - std.error, ymax = estimate + std.error),
    width = 0.3
  ) +
  coord_flip() +
  scale_fill_manual(
    values = c("gray70", "steelblue"),
    labels = c("Not Significant", "Significant"),
    name = ""
  ) +
  labs(
    title = "Which Financial Indicators Actually Matter?",
    subtitle = "Longer bars = stronger effect on annual stock return",
    x = "",
    y = "Effect on Annual Return (%)",
    caption = "Error bars show uncertainty. Gray bars are not statistically significant."
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    plot.subtitle = element_text(color = "gray40", size = 10),
    legend.position = "top"
  )
