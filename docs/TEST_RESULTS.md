# Test Results - 2026-11-30

Run: `cd ~/indian-equity-fund && .venv/bin/python -m pytest` → **131 passed** (≈31 s), Python 3.14.4,
pandas 2.3.3, numpy 2.5.5, Streamlit 1.67.0. All tests use temporary databases; none touch `var/`.

| File | Tests | Brief §14 Phase 8 coverage |
|---|---:|---|
| `test_security_and_history.py` | 11 | security restrictions, database persistence: append-only triggers on ledger/research/policy/audit; password authority; forged-row detection; audit-chain tamper detection; policy versioning and validation |
| `test_portfolio.py` | 17 | financial calculations, portfolio returns, allocation: FIFO lots, realised P&L, cash, reversals, splits/bonus (tax-correct lots), dividends net of TDS, statutory charges, STCG/LTCG estimate with set-off and exemption, XIRR (known value + SIP brute-force), period caveats, drawdown, risk-stat minimum observations, unpriced holdings, segment exposure, consolidated look-through + overlap, deployment never forcing a purchase |
| `test_analysis.py` | 20 | valuation calculations, risk alerts, missing data: ratios with named missing inputs, lender metric exclusion, CAGR history rule, UNKNOWN (not PASS) quality checks, DCF vs independent computation, impossible assumptions, ordered scenarios, justified P/B, meaningless multiples refused, EXCESSIVE flag, confidence, RSI/technicals, unscored risk dimensions, flag overrides, decline classification, quantitative red flags, flag lifecycle |
| `test_decision_gate.py` | 10 | CIO gate G1-G10, human approval, IC memo |
| `test_data_and_agents.py` | 16 | news de-duplication (exact, near-duplicate, templated same-source, query-string identity), missing-data storage, correction superseding, AMFI parsing, TRI estimate vs official precedence, split/bonus price adjustment, Screener import mapping, end-to-end research pipeline, manual valuation confidence cap, agent permissions, sector isolation, source-link requirement, risk-agent tighten-only, alert consolidation |
| `test_monitor_and_sectors.py` | 2 | sector classification; drawdown review alert de-duplicated and never a sell signal |
| `test_hermes_integration.py` | 18 | skill frontmatter (Hermes standards), skills reference only real agents/kinds, contracts cover every kind, no agent may submit human-authority actions, cron scripts valid bash |
| `test_dashboard.py` | 37 | dashboard responsiveness: all 12 pages render (empty + seeded DB), login gating, wrong password, write flows need confirmation, signed decisions, report/PDF export, analysis/valuation buttons, policy validation |

## Live checks (real sources / real Hermes)

| Check | Result |
|---|---|
| NSE MCP bhavcopy + live servers: initialize, tools/list, calls | ✅ 25 + 18 tools; prices, indices (P/E, P/B, yield), corporate actions with adjustment factors |
| Universe verification | ✅ 61/61 seed symbols verified (after fixing the `LT` prefix-search cap) |
| 24-month price sync (3 symbols), 3 index histories, TRI estimation | ✅ ~550 trading days each |
| RSS ingestion (6 feeds) | ✅ 221 items; after fixes, 3 clusters - all genuine cross-outlet duplicates |
| Research pipeline on real prices without fundamentals | ✅ risk INSUFFICIENT_DATA, quality UNKNOWN, valuation refused - nothing guessed |
| Hermes skill discovery | ✅ 10/10 `ief-*` skills listed |
| Hermes cron, deterministic jobs (`hermes cron run`) | ✅ news sync silent-success, alerts silent, daily report PDF; monthly correctly reports `policy not initialised` |
| Dashboard launch (`ief dashboard`) | ✅ health ok, HTTP 200, bound to 127.0.0.1 only |
| **Live LLM agent run (`hermes -z` with `ief-market-intel`)** | ❌ **not possible**: Hermes has no usable model provider (expired anonymous Nous key) - needs the Fund Manager's decision |

## Defects found by testing and fixed

1. Ledger hash mismatch: ints hashed as `5000`, read back as `5000.0` → numeric normalisation before hashing.
2. Vacuous append-only test (DELETE on an empty table never fires a trigger) → tests now seed rows first.
3. News: RBI releases collapsed into one (query string stripped) → query kept, only tracking params dropped.
4. News: templated same-outlet headlines merged ("Appeal No. 7167" / "7168") → clustering is cross-outlet only, entity- and number-consistent.
5. Symbol verification missed `LT` (prefix search capped at 50) → direct-quote fallback.
6. Backup verification crashed (row factory) → verified with the project connection.
7. Cron scripts: bash `${x: -N}` returned empty for short strings → `tail -c`.
8. Installer passed the prompt before the schedule → argument order fixed.
9. CIO skill hidden from Hermes (unquoted `: ` in YAML) → quoted; frontmatter now tested.
10. Dashboard: duplicate Plotly element IDs; Reports-page PDF session-key collision (fixed by the dashboard build).
11. pandas 2.3 / numpy 2.5 `Timedelta` deprecation → `DateOffset`.

## Not yet tested (and why)

- Agent workflows end to end with a model - blocked on provider configuration.
- Scheduler firing jobs on time - requires the Hermes gateway service to be running (your decision).
- Screener export parser against a real export - built to Screener's documented "Data Sheet" layout and
  tested on a synthetic workbook; first real import should be spot-checked.
- Upstox / BSE connectors - intentionally not built until you opt in.
