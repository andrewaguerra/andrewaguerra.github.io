---
title: Forecasting Global Sea Level
summary: Modeling 144 years of monthly global mean sea level with seasonal ARIMA, then showing that its striking 0.94 R² with CO2 is a textbook spurious regression.
cover: ./cover.png
coverAlt: Global mean sea level from 1880 to 2024, rising from about minus 180 millimeters to plus 84, with a short 12-month forecast at the end.
tags: [R, Time series, SARIMA, forecast, astsa]
featured: true
order: 3
repo: https://github.com/andrewaguerra/sea-level-time-series
---

## The question

Can a seasonal ARIMA model forecast global mean sea level (GMSL), and does atmospheric
CO2 add explanatory power beyond the series' own history?

This was my final project for PSTAT 174 (Time Series) at UC Santa Barbara, March 2026.
The full report and R code are in the [repository](https://github.com/andrewaguerra/sea-level-time-series).

## The data

1,729 monthly observations from January 1880 to January 2024. GMSL comes from the
Church and White (2011) reconstruction, which combines tide gauges with satellite
altimetry. Sea level rose about 264 mm over the period, accelerating after 1970. The
predictors come from public NOAA, Global Carbon Project, and NSIDC sources: CO2
concentration and emissions, N2O and methane, temperature anomalies, sea ice extent, and
El Niño indices.

## The approach

- **Box-Jenkins SARIMA.** The series has both a trend and a yearly cycle, so I
  differenced it once at lag 1 and once at lag 12, read the ACF and PACF, and compared
  nine candidate models by AIC and BIC. **SARIMA(1,1,1)×(1,1,1)₁₂** won. Every coefficient
  was significant and the residuals behaved like white noise, so I used it for a
  12-month forecast.
- **Lagged regression with ARIMA errors.** Next I regressed GMSL on CO2 to see whether
  carbon helps explain sea level beyond its own past.

## Results

The regression looks impressive at first: **R² = 0.939**, about 1.95 mm of sea level per
ppm of CO2. But the residuals were just as persistent and nonstationary as raw GMSL,
their differenced ACF matched GMSL's, and the same SARIMA model fit to the residuals had
essentially the same AIC as on GMSL itself. In other words, CO2 adds no short-run
predictive power. The high R² comes from two series that both trend upward.

## What I learned

- **A high R² between trending series means very little.** This is the classic spurious
  regression problem, and checking the residuals is what caught it.
- **Next step:** cointegration or error-correction models are the right tools for asking
  whether CO2 and sea level share a long-run equilibrium.
