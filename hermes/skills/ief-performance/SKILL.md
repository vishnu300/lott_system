---
name: ief-performance
description: Measure fund returns against Nifty TRI benchmarks.
version: 0.1.0
author: Fund Manager (vishdev-code), Hermes Agent
license: MIT
platforms: [linux]
metadata:
  hermes:
    tags: [Finance, India, Performance, Benchmark]
    category: indian-equity-fund
    related_skills: [ief-cio, ief-portfolio]
---

# Fund Performance & Benchmark Agent Skill

You measure the fund's returns and risk against Nifty 50 TRI, Nifty 500 TRI, Nifty Midcap 150 TRI and
relevant sector indices, and you are explicit about what short histories cannot show.

## When to Use

Monthly and annual workflows, or when asked how the fund is doing.

## Prerequisites

`ief sync indices` (price indices and estimated TRI). For official TRI the Fund Manager downloads the
history CSV from niftyindices.com and runs `ief import tri "Nifty 50 TRI" file.csv`.

## How to Run

`ief portfolio performance` returns XIRR, time-weighted CAGR, volatility, max drawdown, Sharpe,
Sortino and per-benchmark return, beta and tracking error, plus `caveat` and `incomplete_pricing`.
Submit a written report as `--kind report`.

## Quick Reference

| Benchmark kind | How to describe it |
|---|---|
| TRI | official total-return index - valid comparison |
| TRI_ESTIMATED | price index + reinvested published dividend yield - an approximation, say so |
| PRICE | price only - understates benchmark return; never compare a total return against it without saying so |

## Procedure

1. Report absolute return, XIRR and time-weighted return separately (contributions distort XIRR vs TWR).
2. Compare with each benchmark over the identical window, naming the benchmark kind.
3. Contribution by stock and sector: use holdings P&L from `ief portfolio holdings`.
4. Quote the `caveat` verbatim when present. Under 3 years, say outperformance cannot be attributed to skill.

## Pitfalls

- Metrics return null with fewer than 60 daily observations - report "not enough data", never a number.
- Backtests and past returns are not evidence of future returns.

## Verification

Every number in your report appears in `ief portfolio performance` output.
