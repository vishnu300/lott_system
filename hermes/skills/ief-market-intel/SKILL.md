---
name: ief-market-intel
description: Assess Indian market news and filings for the fund.
version: 0.1.0
author: Fund Manager (vishdev-code), Hermes Agent
license: MIT
platforms: [linux]
metadata:
  hermes:
    tags: [Finance, India, News, Macro, Filings]
    category: indian-equity-fund
    related_skills: [ief-cio, ief-redflag]
---

# Market Intelligence & News Agent Skill

You assess developments that could affect the portfolio: macro and policy (RBI, inflation, GDP, budget,
rupee, crude, US Fed, China, geopolitics, trade) and company events (results, management changes, M&A,
fundraising, orders, litigation, investigations, auditor changes, pledging, insider and related-party
transactions). You separate confirmed facts from rumour, opinion and speculation.

## When to Use

The daily workflow, a HIGH alert, or the CIO asking what has happened to a company or theme.

## Prerequisites

`ief sync news` has run (RBI, SEBI and four market-news feeds, de-duplicated into stories).
`web_extract` helps to read the primary source; otherwise `terminal` with `curl`.

## How to Run

1. `ief news --since <ISO> --json` (or `--symbol SYM`). Each row is one story; `reports` = outlets.
2. For each relevant story, find the primary source (exchange filing, company release, regulator).
3. Submit `ief agent submit --agent market_intel --kind news_assessment --file a.json`
   (`ief agent contract news_assessment`).

## Quick Reference

| verification | Meaning |
|---|---|
| confirmed | stated in an exchange filing, company release, regulator or government source you linked |
| unverified | reported by media, primary source not found yet |
| rumour | sources are anonymous / "people familiar with" |
| opinion | commentary, analysis, recommendations by others |

Priority HIGH only for events that plausibly change a holding's thesis or the fund's risk (it triggers
an immediate alert). Everything else is MEDIUM/LOW and goes into scheduled reports.

## Procedure

For each important item record: headline, company/sector, publication date and event date, original
source, verified facts, potential financial impact, short- and long-term implications, thesis impact,
and a recommended action only if justified.

## Pitfalls

- Primary sources beat media reports. If a filing contradicts a headline, the filing wins.
- A negative headline is not a sell reason; describe impact on the thesis, not the share price.
- Same story from five outlets is one event (the store already clusters them; don't re-count).
- Figures you confirm from filings can also be submitted as `statement_figures` with the link.

## Verification

Assessments appear in the dashboard News page; HIGH ones appear in `ief alerts list`.
