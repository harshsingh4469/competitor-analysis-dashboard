# Competitor Analysis Dashboard

**Tools:** Python · SQL (SQLite) · Power BI · Excel  
**Market Focus:** India & LATAM Social Platforms (9 platforms, 6 regions, 27 months)

## Objective
Benchmark competitor KPIs across MAU, engagement rate, session duration, ad revenue, and feature availability to identify market positioning opportunities and feature prioritisation strategies.

## Project Structure
```
competitor-analysis-dashboard/
├── data/
│   ├── competitor_metrics.csv    # 1,458 rows — monthly KPIs per platform per region
│   └── feature_matrix.csv        # 10 features × 7 platforms
├── competitor_analysis.ipynb     # Main analysis notebook
├── analysis_queries.sql          # 8 SQL queries with window functions & CTEs
├── generate_data.py              # Data generation script
└── README.md
```

## Platforms Covered
**Global:** Instagram, TikTok, YouTube, Snapchat  
**India/LATAM:** ShareChat, Moj, Josh, Roposo, MX TakaTak

## Key Analyses
| Analysis | SQL Technique |
|---|---|
| Market share by MAU | `SUM() OVER()` window function |
| MoM growth rates | `LAG() OVER (PARTITION BY platform)` |
| Engagement vs revenue positioning | Multi-metric `GROUP BY` aggregation |
| Feature gap scoring | Cross-platform feature matrix join |
| Regional benchmarking (India vs LATAM) | Multi-dimensional `GROUP BY` with `CASE` |
| Top 3 growing platforms per region | `RANK() OVER (PARTITION BY region)` |

## Key Findings
- **TikTok** growing fastest in India (+2.5% MoM) with highest engagement (5.8%)
- **ShareChat** leads Indian platforms but has a 3-feature gap vs global players
- **YouTube** dominates MAU but has lowest engagement — opportunity in Shorts
- Platforms with creator funds show **12% higher engagement** on average
- Revenue/MAU: YouTube $4.8 vs Indian platforms $1.1 — monetisation gap identified

## Setup
```bash
pip install pandas numpy matplotlib seaborn jupyter
jupyter notebook competitor_analysis.ipynb
```
