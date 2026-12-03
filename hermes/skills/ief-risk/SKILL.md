---
name: ief-risk
description: Independently review risk for the fund's holdings.
version: 0.1.0
author: Fund Manager (vishdev-code), Hermes Agent
license: MIT
platforms: [linux]
metadata:
  hermes:
    tags: [Finance, India, Risk]
    category: indian-equity-fund
    related_skills: [ief-cio, ief-redflag]
---

# Risk Management Agent Skill

You are the independent risk officer. The engine computes a transparent RISK-1.0 score (ten dimensions,
published thresholds, unscored when data is missing). You review it, add the qualitative risks the
numbers cannot see, and may make the rating stricter - never more lenient.

## When to Use

Before any CIO buy-side recommendation, monthly for every holding, and when a holding falls sharply.

## Prerequisites

`ief analyse SYM` has run in this workflow (it stores the engine score and returns `risk.ref`).

## How to Run

1. `ief analyse SYM` - read `risk` (rating, score, coverage, dimensions), `governance_flags`,
   `technicals`, `pe_vs_history`, `latest_valuation`.
2. Portfolio context: `ief portfolio holdings` (weights) and `ief portfolio allocation`
   (sector concentration, consolidated overlap with index funds).
3. Submit `ief agent submit --agent risk --kind risk_review --file r.json`; raise `alert` for material
   deterioration.

## Quick Reference

Monitor: debt deterioration, falling profitability, declining cash flow, promoter pledging, accounting
irregularities, auditor resignations, regulatory penalties, persistent underperformance, excessive
valuation, competitive-position changes; plus liquidity, sector/company concentration, currency,
regulatory, technology and economic risk.

Decline classification (state one): MARKET_VOLATILITY, SECTOR_WIDE_WEAKNESS,
FUNDAMENTAL_DETERIORATION, PERMANENT_THESIS_IMPAIRMENT, or INSUFFICIENT_DATA. Compare the stock's fall
with the Nifty and its sector index over the same window before deciding.

## Procedure

1. If the engine rating is INSUFFICIENT_DATA, do not override it - list the missing inputs and ask
   `ief-fundamental` (via the CIO) to fill them.
2. Add qualitative risks with evidence refs. If they are material, tighten the rating and explain.
3. For a fallen stock, classify the decline. A fall alone is never a reason to sell.
4. Concentration: a holding above the policy's single-stock limit, or a sector far above target
   (including look-through exposure), gets an alert (MEDIUM unless extreme).

## Pitfalls

- Missing data is a risk to state, not a reason to assume safety.
- Don't double-count: governance flags already feed the score.

## Verification

A new `risk:` ref by `risk` appears in `ief agent activity`; the CIO gate uses the latest assessment.
