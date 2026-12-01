---
title: Marketing Mix Simulator (Capstone)
summary: A configurable Python pipeline that generates realistic synthetic advertising data — spend, impressions, and revenue across channels — for testing marketing mix models. I built the revenue simulation.
cover: ./spend_stacked.png
coverAlt: Stacked area chart of simulated weekly ad spend on TikTok and LinkedIn over 26 weeks.
tags: [Python, NumPy, pandas, Simulation, Marketing mix modeling]
team: true
order: 4
repo: https://github.com/pstat197/capstone-BlueAlphaProject2
---

## The project

Marketing mix models (MMM) estimate how much revenue each advertising channel drives.
Testing them is hard because real data never tells you the true answer. Our UC Santa
Barbara PSTAT 197 capstone team built a simulator that does: you describe channels in a
YAML file (spend distributions, costs per thousand impressions, true return on
investment, saturation, carry-over), and the pipeline generates weekly data where the
true effect of every channel is known.

The pipeline runs in four stages: load and validate the config, sample weekly spend per
channel, convert spend into noisy impressions, and turn impressions into revenue. Each
stage has its own test suite, and a poster script produces the figures below.

## My part: revenue simulation

I wrote the first version of the revenue stage (`revenue_generation.py`), which turns
each channel's weekly impressions into revenue:

- **Saturation.** A Hill curve, `x^s / (x^s + K^s)`, so each extra impression on a
  channel adds less revenue as volume grows.
- **Adstock.** Geometric carry-over, so an ad keeps working in the weeks after it runs.
- **Revenue.** Transformed impressions are scaled by each channel's true return on
  investment, added to baseline revenue, and given Gaussian noise. The output is a weeks ×
  channels matrix plus a total.

I also reworked its random-number handling so a single seed makes a run reproducible, and
added a channel-toggle module that switches whole channels, or just their saturation or
adstock effects, on and off for specific weeks.

![Simulated weekly revenue](./revenue_over_time.png)

![Total weekly spend vs. revenue](./spend_vs_revenue.png)

## What I learned

- **Simulation is how you test an estimator.** If you know the true answer, you can tell
  whether a model actually recovers it.
- **Working in a shared codebase.** Agreeing on interfaces between stages (matrix shapes,
  config fields, a shared random generator) mattered as much as the math inside each one.
