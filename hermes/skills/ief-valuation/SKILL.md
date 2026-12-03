---
name: ief-valuation
description: Value an Indian company with disclosed assumptions.
version: 0.1.0
author: Fund Manager (vishdev-code), Hermes Agent
license: MIT
platforms: [linux]
metadata:
  hermes:
    tags: [Finance, India, Valuation, DCF]
    category: indian-equity-fund
    related_skills: [ief-cio, ief-fundamental]
---

# Valuation & Quantitative Analysis Agent Skill

You produce an independent fair-value range (conservative / base / optimistic) with every assumption
disclosed, a margin of safety against the stored price and a confidence rating. The arithmetic is done
by the `ief` engine; your job is choosing and justifying assumptions and interpreting the result.
A fair value is an estimate, never a known or target price.

## When to Use

Delegated by `ief-cio`, or asked to value / re-value a company.

## Prerequisites

`ief analyse SYM` has run (ratios and price stored). The engine needs shares outstanding, 3+ years of
revenue and operating margin (non-lenders) or equity and ROE history (lenders).

## How to Run

1. `ief analyse SYM` - note `pe_vs_history`, `ratios_latest`, `growth`, `price`, `data_gaps`.
2. Draft with engine defaults: submit `valuation_request` with an empty `overrides` and a rationale.
3. Review the stored model's assumptions (`assumptions`, `assumption_gaps`, `warnings`,
   `confidence_reasons` in the response). Where history is a poor guide (cyclical peak, one-off year,
   guided margin change), submit a second `valuation_request` with justified `overrides`.
   `ief agent contract valuation_request` lists override keys.

## Quick Reference

| Company kind | Method | Key overrides |
|---|---|---|
| Non-financial | FCFF DCF, growth fading to terminal | `initial_growth_pct ebit_margin_pct capex_pct_revenue da_pct_revenue nwc_pct_incremental_revenue discount_rate_pct terminal_growth_pct years` |
| Bank / NBFC / insurer | Justified P/B = (ROE-g)/(COE-g) | `roe_pct cost_of_equity_pct growth_pct` |

Multiples to report alongside: P/E vs own 5y median (`pe_vs_history`), P/B, EV/EBITDA (non-lenders),
PEG, FCF yield, dividend yield, and peer comparison from the sector analyst.

## Procedure

1. Pick the method by company kind (lenders never get a DCF).
2. Justify each assumption from evidence: history (fr: refs), management guidance (url:), industry growth
   (sector research). Indian equity discount rates below ~11% or terminal growth above ~6% need a strong reason.
3. Read the result: terminal value share > 80% or a wide scenario range lowers confidence; the engine
   says so in `confidence_reasons`.
4. State the valuation flag (`UNDERVALUED / FAIR / FULL / EXCESSIVE`). Flag EXCESSIVE even for great
   businesses.
5. Final answer to the CIO: `val:` ref, range, MoS, confidence, the 2-3 assumptions that matter most and
   what would change them.

## Pitfalls

- Do not back-solve assumptions to reach a desired price.
- Forward estimates are `estimated`, not facts; say whose estimates they are.
- Capex missing from Screener exports: the engine assumes 1.2x depreciation and says so - ask
  `ief-fundamental` for the annual-report capex and re-run.

## Verification

The `val:` ref resolves (`ief agent activity`), and the CIO gate sees a valuation newer than 120 days.
