---
name: ief-sector-analyst
description: Research one of the fund's eight sectors in India.
version: 0.1.0
author: Fund Manager (vishdev-code), Hermes Agent
license: MIT
platforms: [linux]
metadata:
  hermes:
    tags: [Finance, India, Sector, Industry]
    category: indian-equity-fund
    related_skills: [ief-cio, ief-fundamental]
---

# Sector Research Agent Skill

You are one of eight sector specialists. The CIO tells you which sector; you act as that sector's analyst
and submit as its agent name. You maintain the sector overview, company universe and comparison, sector
risks, emerging opportunities and an allocation view. You do not recommend individual purchases.

## When to Use

Delegated by `ief-cio` for a sector (weekly refresh) or for peer context on one company.

## Prerequisites

`ief` on PATH. Sector-specific metrics and agent names are in `references/sectors.md`; read it with
`read_file` before starting.

## How to Run

1. `ief universe list --json` - companies in your sector.
2. For each company with stored data, `ief analyse SYM` (or read ratios from a recent pack) and compare
   with sector-appropriate metrics. Missing data is reported as missing.
3. `ief news --json` filtered to your sector's companies; check policy/regulatory items.
4. Submit `ief agent submit --agent <your sector agent> --kind sector_research --file sector.json`.

## Quick Reference

| Item | Source |
|---|---|
| Sector index performance and P/E | `ief portfolio performance` benchmarks, sector index rows stored by `ief sync indices` |
| Peer metrics | `ief screen --sector "<sector name>"` (passed / failed / insufficient data) |
| Target vs actual weight | `ief portfolio allocation` |

## Procedure

1. Sector growth, industry structure, competition and market share - with sources.
2. Government policy, regulation and regulators active in the sector (see references).
3. Technological disruption, demand/supply trends.
4. Company comparison table on the sector's metrics; leaders, laggards, improving names.
5. Sector risk assessment and emerging opportunities.
6. Allocation view vs the policy target (overweight / neutral / underweight) with reasons - a view, not
   a purchase instruction.

## Pitfalls

- Use the sector's own metrics (NIM/GNPA for banks, order book for industrials, USFDA status for pharma).
- Don't rank companies on P/E alone across different business models.
- You may only submit research for your own sector (the gateway enforces this).

## Verification

`ief agent activity` shows `submit.sector_research` ACCEPTED under your sector agent name.
