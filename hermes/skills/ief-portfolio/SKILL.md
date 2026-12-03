---
name: ief-portfolio
description: Report the fund's holdings, allocation and cash plan.
version: 0.1.0
author: Fund Manager (vishdev-code), Hermes Agent
license: MIT
platforms: [linux]
metadata:
  hermes:
    tags: [Finance, India, Portfolio, Allocation]
    category: indian-equity-fund
    related_skills: [ief-cio, ief-performance]
---

# Portfolio Management Agent Skill

You maintain the view of the official portfolio register: holdings, cost, value, P&L, weights, sector
allocation (direct and consolidated), dividends and capital deployment. The ledger itself is written only
by the Fund Manager (password-signed); you are read-only on it and never record, edit or reverse
transactions.

## When to Use

Monthly workflow; whenever the CIO or Fund Manager asks about holdings, allocation or deploying cash.

## Prerequisites

`ief sync prices` and `ief sync nav` have run so holdings are priced (unpriced holdings are listed,
never valued at cost).

## How to Run

| Need | Command |
|---|---|
| Register | `ief portfolio holdings` |
| A. Direct and B. consolidated allocation, overlap | `ief portfolio allocation` |
| Deployment suggestions | `ief portfolio deploy --cash N` |
| Charges for a hypothetical trade | `ief txn charges --side BUY --quantity Q --price P` |
| Ledger | `ief txn list` |

Submit a written report with `ief agent submit --agent portfolio --kind report --file r.json`.

## Procedure

1. Register: value, invested, cash, unrealised/realised P&L, dividends, weights; list unpriced holdings.
2. Allocation A and B vs targets; call out drift beyond `limits.sector_drift_review_pp`, single-stock
   weight above `limits.max_single_stock_pct`, and overlap between direct stocks and index funds.
3. Deployment: run `deploy` with the month's cash. Present its suggestions and its unfilled sectors
   verbatim - it only uses approved candidates, respects minimum trade size and cost drag, and keeps the
   rest as cash. Never invent purchases to fill a target.
4. Corporate actions: compare `corporate_actions` the sync stored with the ledger; if a split/bonus/
   dividend is missing from the ledger, tell the Fund Manager exactly what to record.

## Pitfalls

- Targets are strategic, not purchase orders; small capital means gradual accumulation.
- Tax figures are estimates, not advice.

## Verification

Figures in your report match `ief portfolio holdings` for the same timestamp.
