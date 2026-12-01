---
title: UFC Fight Predictions
summary: Scraping every UFC bout from UFCStats in R, then predicting winners in Python from fighters' past performance, with features and splits built so no future information can leak into training.
cover: ./cover.png
coverAlt: Bar chart of test accuracy on 154 held-out UFC fights. Logistic regression 60.4 percent, XGBoost 59.1 percent, coin flip 50 percent.
tags: [R, rvest, Python, scikit-learn, XGBoost, Web scraping]
featured: true
order: 2
repo: https://github.com/andrewaguerra/ufc-predictions
---

## The question

Using only what was known about two fighters before they stepped into the cage, how
well can a model pick the winner?

## The data

I wrote an R scraper (`rvest` and `httr2`, with retries and a progress bar) that walks
every completed event on [UFCStats](http://ufcstats.com), then every fight on each card,
then the round-by-round stats. Re-runs only fetch new cards. A cleaning script reshapes
the head-to-head tables into one row per fighter per fight: strikes landed, attempted and
avoided, takedowns, knockdowns, submission attempts, and control.

## The approach

The hard part of sports prediction is leakage: it's easy to accidentally train on
information from the fight you're predicting. The Python pipeline guards against it at
every step:

- **Pre-fight features only.** Each stat becomes an exponentially weighted average of a
  fighter's *previous* fights (half-life of 5 fights), plus win streak, days since the
  last fight, and experience. Post-fight columns are dropped.
- **One row per bout.** Each fight is the difference between the two fighters' features,
  with fighters ordered alphabetically so neither side is systematically the winner
  (50.2% balance).
- **Split by time, not at random.** The model trains on the earliest 80% of fights and is
  tested on the latest 20%, and an assertion stops the run if any training fight is
  newer than a test fight.

## Results

On 154 held-out fights from May 2023 onward, **logistic regression reached 60.4%
accuracy** (ROC AUC 0.589, Brier score 0.251). XGBoost scored 59.1%. Both beat a coin
flip, and the simpler model generalized better on this dataset of 769 usable fights.

## What I learned

- **An honest number matters more than a big one.** A random train/test split would let
  the model learn from fights that happened after the ones it's tested on. A temporal
  split gives the accuracy that should hold up on next weekend's card.
- **Simple models can win on small data.** With only 615 training fights, logistic
  regression beat XGBoost on every metric, including calibration (log loss and Brier score).
- **Next step:** compare against betting-market odds, which are the real benchmark.
