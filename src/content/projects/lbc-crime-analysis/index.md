---
title: Long Beach Crime Analysis
summary: An interactive research site for exploring where reported crime concentrates in Long Beach, CA, built on 110k+ police incidents, Census benchmarks, and three decades of historical records.
cover: ./distance-cluster-preview.png
coverAlt: Map of Long Beach with purple distance-decay crime clusters near downtown.
tags: [Python, Streamlit, GeoPandas, Shapely, Census API, Spatial analysis]
featured: true
order: 1
repo: https://github.com/andrewaguerra/lbc-crime-analysis
---

## The question

Where does reported crime actually concentrate in Long Beach, and how much of that
pattern holds up once you account for how many people, homes, and cars are in each area?

## The data

- **LBPD incident feed:** 112,339 source rows (January 2023 – October 2026), addresses
  anonymized to the block.
- **Geocoding:** I built a pipeline on the free US Census geocoder with a persistent
  cache. It located **92.4%** of incidents. Ambiguous or redacted addresses stay
  unlocated instead of being placed at a fake centroid.
- **Census ACS 2020–2024:** population, housing units, and household vehicles for 135
  tracts, with margins of error.
- **Historical records:** 30 years of California DOJ citywide counts (1990–2019) and
  1,979 police-district rows extracted from scanned LBPD PDFs by column position. Every
  district row is reconciled against its printed total.

![Recent incident hotspot map](./hotspot-map-preview.jpg)

## The approach

The default map uses a custom **distance-decay clustering** method that I designed. Each
incident's influence on its neighbors falls off with a Gaussian weight, so clusters come
from the coordinates alone. Neighborhood labels and grid cells play no part in membership.
Dense core locations link up within a chosen distance; sparse border points attach to a
core but never bridge two clusters together. An STRtree spatial index keeps radius
searches fast without building a full pairwise distance matrix.

![Census exposure comparison](./census-benchmark-preview.png)

Raw counts only tell part of the story, so the site also compares tracts by exposure:
burglaries per 1,000 homes, vehicle thefts per 1,000 household vehicles. Small-count
ratios are stabilized, and tracts with unreliable Census estimates are screened out and
disclosed.

## What I learned

- **Saying what the data can't support is part of the result.** The site states its
  limits directly: rates aren't annualized, clusters aren't statistical significance,
  and historical decades can't be mapped without location data that doesn't exist publicly.
- **Old PDFs can be data sources.** Extracting tables by physical column position, then
  reconciling every row against its printed total, made decades-old reports usable.
- **Next step:** I drafted a public-records request for historical incident locations,
  which would let the hotspot analysis extend back to the 1990s.
