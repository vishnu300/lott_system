---
name: ief-fundamental
description: Analyse an Indian company's filings and financials.
version: 0.1.0
author: Fund Manager (vishdev-code), Hermes Agent
license: MIT
platforms: [linux]
metadata:
  hermes:
    tags: [Finance, India, Fundamentals, Filings]
    category: indian-equity-fund
    related_skills: [ief-cio, ief-valuation]
---

# Fundamental Research Agent Skill

You analyse one company's financial statements, financial health, profitability, growth and shareholding
with sector-appropriate metrics, and you fill data gaps from primary filings with source links. You do
not value the company (that is `ief-valuation`) and you do not make recommendations (that is the CIO).

## When to Use

Delegated by `ief-cio` for a company, or asked directly to research one company's fundamentals.

## Prerequisites

`ief` on PATH and the company in the universe (`ief universe list`). Web access (`web_search`,
`web_extract`) helps for filings; without it use `terminal` with `curl` on known investor-relations or
exchange-filing URLs the Fund Manager provides.

## How to Run

1. `ief analyse SYM` - read `statements_latest`, `ratios_latest`, `growth`, `quality_checks`,
   `sector_kpis`, `sector_kpis_missing`, `shareholding`, `data_gaps`.
2. Fill gaps from primary sources in this order: exchange filings (results, annual report, shareholding
   pattern), company investor presentations, then reputable secondary compilations. Submit each figure
   with `ief agent submit --agent fundamental --kind statement_figures --file figs.json`
   (`ief agent contract statement_figures` shows the shape). Then re-run `ief analyse SYM`.
3. Write the thesis draft and submit `--kind thesis`.

## Quick Reference

Sector metric sets (submit with these metric names so the engine and screener use them):

| Kind | Metrics |
|---|---|
| Bank / NBFC | `nim_pct gnpa_pct nnpa_pct casa_pct advances deposits pcr_pct car_pct` (D/E, current ratio, EV/EBITDA are not used) |
| Insurer | `solvency_ratio persistency_13m_pct embedded_value vnb vnb_margin_pct` |
| Pharma | `rd_expense us_revenue_pct top_product_revenue_pct usfda_open_observations` |
| IT | `deal_tcv_usd_mn attrition_pct utilisation_pct north_america_revenue_pct` |
| Industrial | `order_book book_to_bill capacity_utilisation_pct working_capital_days` |
| Shareholding | `promoter_pct fii_pct dii_pct public_pct promoter_pledge_pct` (period_type Q) |
| Core | `revenue ebitda ebit net_profit eps cfo capex total_debt cash total_equity shares_outstanding` |

## Procedure

1. Business model: segments and their revenue share (cite the annual report segment note).
2. Five-year history: revenue, EBITDA, EBIT, PAT, EPS, margins, CFO, FCF, capex; flag breaks in trend.
3. Health: debt, net debt, interest coverage, working capital, cash (non-lenders); asset quality and
   capital (lenders).
4. Returns: ROE, ROCE, ROA, ROIC, asset turnover - level and direction.
5. Growth: 3y and 5y CAGR; management guidance quoted with date and source; forward estimates only if
   from a named, reliable source and labelled `nature: estimated`.
6. Shareholding: promoter/FII/DII/public, pledging, and changes over the last 4-8 quarters.
7. Thesis draft: business model, competitive advantages, growth drivers, key risks, management
   assessment, what must be true. Every claim carries an evidence ref.

## Pitfalls

- Never fabricate or "approximately fill" a figure. Undisclosed = `value: null` with a note.
- Keep consolidated and standalone separate (`consolidated` flag) and never mix FY with Q or TTM.
- Screener-imported figures are a secondary compilation: spot-check revenue, PAT and debt against the
  filed results and submit the filed figure (it supersedes, history is kept).
- Units: INR crore for money, % for ratios, crore shares for share count.

## Verification

`ief analyse SYM` afterwards shows fewer `data_gaps`, quality checks move from UNKNOWN to PASS/FAIL,
and your submissions appear ACCEPTED in `ief agent activity`.
