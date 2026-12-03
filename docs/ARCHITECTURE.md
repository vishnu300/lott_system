# Architecture

## Principles → mechanisms

| Principle (brief §15) | Enforced by |
|---|---|
| Fund Manager has final authority | transactions, approvals and policy changes require a `FundManagerSession` derived from the password; rows are HMAC-signed |
| Never overwrite history | SQLite triggers abort UPDATE/DELETE on 19 append-only tables; corrections are new rows (REVERSAL, superseding flag, new thesis version) |
| Never fabricate data | `status='unavailable'` with NULL value; engines return "unavailable: missing X"; risk dimensions left UNSCORED; quality checks UNKNOWN |
| Every figure has provenance | value, unit, period type/end/label, publication date, source, URL, retrieval time, nature (reported/calculated/estimated) |
| No unsupported conclusion becomes a decision | deterministic CIO gate (G1-G10) validates every recommendation against stored evidence |
| Fundamentals before price | gate rejects technical-only evidence; SELL REVIEW cannot cite price alone; decline classifier |
| Tamper evidence | hash-chained audit log and ledger; `ief verify` / `ief txn verify` |

## Components

```
                     Fund Manager (password)
                 ┌──────────┴───────────┐
        Streamlit dashboard        ief CLI (txn / recs decide / policy set)
                 └──────────┬───────────┘
                            │ signed human-authority writes
 Hermes (gateway + cron)    ▼
  ief-cio skill ──delegate_task──► specialist skills ──► ief CLI (read --json)
        │                                          └──► ief agent submit  ─► gateway (permissions + contracts)
        │                                                                     └─► CIO gate (G1-G10)
        ▼                                                                           │
  deterministic cron (no LLM): sync / alerts / reports / backup                     ▼
                            SQLite  var/fund.db  (append-only triggers, hash chains, WAL)
                            ▲
   connectors: NSE MCP · AMFI · RSS · Screener export import · TRI CSV import
```

Code layout (`src/ief/`): `db/` store + triggers · `security.py` authority · `audit.py` hash chain ·
`policy.py` versioned policy · `sectors.py` taxonomy · `portfolio/` ledger, positions (FIFO lots,
splits, bonus), book, costs, tax, returns, performance, allocation · `analysis/` fundamentals,
valuation, technicals, risk, governance, decisions, screener · `data/` connectors + provenance store ·
`research.py` evidence pipeline · `agents/` registry, gateway, contracts · `reports/` builders, PDF/Excel ·
`dashboard/` Streamlit · `cli.py`.

## Agents

| Agent (gateway name) | Hermes skill | May submit | Reads |
|---|---|---|---|
| Chief Investment Officer (`cio`) | `ief-cio` | recommendation, thesis, report, watchlist_note | everything |
| Fundamental Research (`fundamental`) | `ief-fundamental` | thesis, statement_figures | analyse packs, filings |
| Valuation & Quant (`valuation`) | `ief-valuation` | valuation_request (engine computes) | analyse packs |
| 8 Sector Analysts (`sector_<sector>`) | `ief-sector-analyst` + `references/sectors.md` | sector_research (own sector only), statement_figures | screen, analyse, news |
| Market Intelligence (`market_intel`) | `ief-market-intel` | news_assessment, statement_figures | news, filings |
| Risk Management (`risk`) | `ief-risk` | risk_review (may only tighten), alert | analyse, portfolio |
| Portfolio Management (`portfolio`) | `ief-portfolio` | report, alert | portfolio (read-only ledger) |
| Opportunity Scanner (`scanner`) | `ief-scanner` | watchlist_candidate | screen, analyse |
| Red-Flag & Governance (`redflag`) | `ief-redflag` | governance_flag | analyse, filings, SEBI news |
| Performance & Benchmark (`performance`) | `ief-performance` | report | performance |

Input format: `ief ... --json`. Output format: the JSON contract per kind (`ief agent contract <kind>`).
No agent kind exists for transactions, approvals, reversals or policy - those need the password.

**What the agent permission table is and is not.** The gateway's per-agent permissions prevent
mistakes and keep roles separate; an LLM names itself when it submits, so the table is not a security
boundary against a misbehaving agent. The security boundaries are: (1) signed human authority -
an agent without the password cannot create a valid transaction, approval or policy version, and a
forged row shows as UNVERIFIED; (2) append-only triggers; (3) the deterministic CIO gate; (4) no broker
or bank integration exists at all.

## CIO decision gate

G1 required fields · G2 every evidence ref resolves · G3 not price/technical-only; buy-side and AVOID cite
fs/fr · G4 BLACKLIST → AVOID only, RED blocks buy-side · G5 buy-side needs valuation ≤120 days with MoS
(STRONG BUY ≥25% and confidence ≥ MEDIUM; BUY ≥10%; ACCUMULATE ≥0%) · G6 buy-side needs risk ≤180 days,
not HIGH/INSUFFICIENT_DATA (STRONG BUY not ELEVATED) · G7 HOLD/ACCUMULATE/REDUCE/SELL REVIEW need a
position · G8 SELL REVIEW needs thesis/fundamental/governance/news evidence · G9 confidence ≤ valuation
confidence · G10 buy-side needs a thesis.

## Database (SQLite, WAL)

Append-only: fund_settings, financial_statements, financial_ratios, transactions, portfolio_snapshots,
valuation_models, news_items, news_assessments, corporate_announcements, sector_research,
investment_theses, risk_assessments, governance_flags, recommendations, approvals, watchlist_events,
reports, agent_activity, audit_log. Alerts: insert-only except a single `delivered_at` stamp.
Reference/market: users, companies, company_sector_exposure, prices, corporate_actions,
benchmark_history, fund_disclosures, mf_nav. Derived cache: holdings. Full DDL: `src/ief/db/schema.sql`.

## Data-source integration plan

| Phase | Source | Status |
|---|---|---|
| Now | NSE MCP (prices, indices, corporate actions), AMFI NAV, RSS (RBI, SEBI, 4 outlets) | live, paced, provenance-tagged |
| Now | Screener Excel export, niftyindices TRI CSV, AMC portfolio disclosures (CSV) | Fund Manager downloads → `ief import` |
| Now | Filings via agents (`statement_figures` with source URL) | needs a working LLM + web tools |
| Later (opt-in) | Upstox read-only market data | needs the Fund Manager's Upstox app; order APIs never wired |
| Later (opt-in) | BSE announcements | only after reviewing BSE's terms |

Validation: Screener figures are tagged as a secondary compilation; the fundamental agent re-submits
filed figures with links (latest retrieval supersedes; the earlier row stays).

## Valuation & risk methods

FCFF DCF with linear growth fade, conservative/base/optimistic bracketing, disclosed assumptions and
gap notes (e.g. capex assumed 1.2× depreciation when unavailable); justified P/B for lenders; multiples
with own-history percentile and peer median; confidence from history length, margin stability,
terminal-value share, scenario spread and use of estimates. Risk RISK-1.0: ten dimensions with
published thresholds (`analysis/risk.py::CRITERIA`), weights, coverage rule, flag overrides.

## Security plan

- Password: scrypt hash; signing key derived separately; never stored, never read from env/args.
- Dashboard binds to 127.0.0.1 and requires login.
- No broker, bank or payment integration; Upstox (future) restricted to market-data scopes.
- Secrets (if any are added later) go in `~/.hermes/.env` / OS keyring, never in the repo; `var/`,
  `backups/`, `exports/` are git-ignored.
- Integrity: `ief verify` (chains), `ief txn verify` (signatures), nightly verified backups.
- Agents: read via CLI, write only via the gateway; every submission (accepted or rejected) is logged.
