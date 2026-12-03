# Scheduled workflows (all times IST)

Deterministic jobs (`--no-agent`, no model cost) refresh data before each agent workflow runs.
Only HIGH-priority alerts are delivered immediately; everything else goes into scheduled reports.

## Daily (after market close)

1. `ief news --since <yesterday 18:00 IST ISO> --json` - stories are already de-duplicated (one row per
   cluster, `reports` = number of outlets).
2. Delegate `ief-market-intel` to assess stories touching holdings, watchlist names, or macro/policy
   (RBI, SEBI, budget, inflation, rupee, crude, Fed, China, trade). It submits `news_assessment`
   (HIGH priority creates an immediate alert).
3. Delegate `ief-redflag` only if a story or filing suggests a governance issue for a holding.
4. `ief report daily --store` and summarise the top 5 items in your final answer.

## Weekly (Saturday)

1. For each sector with holdings or watchlist names, delegate its sector analyst to refresh
   `sector_research`.
2. Delegate `ief-scanner` to run screens and propose watchlist candidates (and names to avoid).
3. `ief report weekly --store`.

## Monthly (1st)

1. Delegate `ief-portfolio`: allocation A/B, drift vs targets, deployment suggestions for the month's cash.
2. Delegate `ief-performance`: returns vs TRI benchmarks with period caveats.
3. Delegate `ief-risk` across holdings: `ief analyse SYM` per holding, then risk reviews.
4. `ief report monthly --store`.

## Quarterly (after results season: 15 Feb, 15 May, 15 Aug, 15 Nov)

For each holding: `ief-fundamental` extracts the quarter's figures and management commentary with links;
`ief-valuation` refreshes the model; `ief-redflag` reviews governance; then you re-issue the
recommendation (a new row - history is preserved) and write a new thesis version if the thesis changed.
`ief report quarterly --store`.

## Annually (April, after FY close)

Full fund review: `ief report annual --store`, sector allocation review, rebalancing proposals and an
investment-policy review memo for the Fund Manager. You propose; only the Fund Manager changes policy.
