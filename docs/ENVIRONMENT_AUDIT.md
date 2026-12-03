# Phase 1 - Environment Audit (2026-11-30, IST)

Read-only inspection before any change. Nothing system-wide was installed; Hermes was not reinstalled
and `~/.hermes/config.yaml` was not modified.

## Machine

| Item | Finding |
|---|---|
| OS | Ubuntu 26.04.1 LTS, kernel 7.0.0-44, x86_64 |
| CPU / RAM | 8 cores / 14 GiB (≈8 GiB available) |
| Disk | 233 GB, 45 GB free (80% used) - ample for this project (< 1 GB/year expected) |
| Python | system 3.14.4; Hermes runs its own 3.14.9 |
| Tools present | git, uv, docker, node 24, psql *client* (no PostgreSQL server), DejaVu fonts |
| Tools absent | PostgreSQL server, sqlite3 CLI, streamlit (installed into the project venv only) |

## Hermes

| Item | Finding |
|---|---|
| Version | Hermes Agent v0.23.4 (2026.9.24), git install at `~/.hermes/hermes-agent` |
| Profile | `default` only; gateway **stopped**; no messaging platforms configured |
| Model config | `anthropic/claude-opus-4.6`, provider `auto`, base URL OpenRouter - **no OpenRouter key** |
| Credentials | Nous Portal anonymous "welcome" key, obtained 2026-11-25 11:49 UTC, **expired 12:04 UTC the same day** |
| Result | **No LLM provider is usable**: a live agent run fails with `ProviderNotConfiguredError` |
| Web tools | Firecrawl / Tavily / Perplexity / Browserbase keys not set; Nous Tool Gateway needs a Nous account |
| Cron | Scheduler requires the gateway; last tick 2026-11-25; 0 jobs before this project |
| Skills | 12 bundled categories; skill categories may be symlinked (loader follows them) |
| Delegation | `delegate_task` with per-task goal/context/output_schema; children inherit toolsets |

## Data-source availability (verified from this machine)

| Source | Status | Terms / cost | Used for |
|---|---|---|---|
| **NSE official MCP servers** (`mcp.nseindia.in/bhavcopy/cm/mcp`, `/cmmkt/mcp`) | ✅ 200, no key; 25 + 18 tools | Free; informational/educational use, subject to NSE ToU, not for AI training | EOD prices (~5y), 153 indices with P/E, P/B, div. yield; corporate actions with adjustment factors; delayed live quotes |
| nseindia.com website | ❌ 403 to scripts | ToU prohibits automated scraping | not used |
| BSE website / api.bseindia.com | 200 / 403 | Corporate-data licence via Deutsche Börse; unofficial endpoints unvetted | connector disabled by default |
| Screener.in | ✅ reachable | Terms do not clearly permit automation | **manual Excel export import only** |
| AMFI NAVAll.txt | ✅ public file | Public | mutual / index fund NAVs |
| niftyindices.com TRI | manual download | Public site | official TRI CSV import |
| RBI, SEBI RSS | ✅ live | Public feeds | regulator news (primary) |
| ET Markets, Mint, Business Standard, BusinessLine RSS | ✅ live | Public RSS for syndication | market news (secondary) |
| Moneycontrol RSS | ⚠ stale (last item 2024) | - | excluded |
| PIB RSS | ⚠ returned Hindi feed | - | excluded for now |
| Upstox API | not tested | Free market-data API for account holders (needs an Upstox account + app) | optional, disabled |
| Zerodha Kite Connect | not tested | Historical data needs the ₹500/month Connect plan | not used |

Plain Nifty 50 / 500 / Midcap 150 **TRI series are not on the NSE MCP server** (only leveraged/inverse
TR variants). The platform stores the price index plus a clearly labelled `TRI_ESTIMATED` series and
prefers an official TRI CSV whenever the Fund Manager imports one.

## Current statutory rates used as configurable defaults

STT 0.1% on delivery buy and sell; stamp duty 0.015% on buys; SEBI fee ₹10/crore; GST 18% on
brokerage + exchange + SEBI charges; NSE transaction charge ≈0.00307% (revised Feb 2026 - verify on
contract note); LTCG 12.5% above ₹1.25 lakh (holding > 12 months), STCG 20%, plus 4% cess - unchanged
in Budget 2026. All are editable in the policy with a `last_verified` date.

## Missing dependencies / external services

| Need | Why | Options (your decision) |
|---|---|---|
| **A working LLM provider for Hermes** | every agent workflow | `hermes auth upgrade` (sign in to a Nous account) or `hermes model` with an API key (OpenRouter / Anthropic etc. - paid per use) |
| Hermes gateway running | scheduled jobs fire only while it runs | `hermes gateway install` (user service) - free |
| Messaging platform for HIGH alerts | "send high-priority alerts immediately" | ntfy (free), Telegram (free) via `hermes setup` |
| Web search/extract for agents (optional) | reading filings and news pages | Tavily / Firecrawl free tiers, or a Nous account's tool gateway |
| PostgreSQL (optional, later) | multi-user / concurrent writes | SQLite is used for the prototype, as the brief allows |
