# Operating Guide

All commands run from any directory once `~/.local/bin` is on PATH (`ief` is linked there by
`hermes/install.sh`). Times are IST.

## 1. First-time setup (once)

```bash
cd ~/indian-equity-fund
ief init                       # choose Fund Manager username + password (min 10 chars); loads config/fund_policy.yaml
ief universe seed              # starter universe (60+ large caps across the 8 sectors), each symbol verified on NSE MCP
ief sync indices               # Nifty indices + estimated TRI (≈5 min first time)
ief sync prices --scope universe --months 24   # ≈10-15 min first time (paced 1 request/second)
ief sync news
```

Edit `config/fund_policy.yaml` **before** `ief init` if you want different starting values (capital,
targets, charges). After init, change policy only through Settings or `ief policy set`.

Recommended data loading per company you research:
1. Screener.in → company page → *Export to Excel* → `ief import screener SUNPHARMA ~/Downloads/Sun\ Pharma.xlsx`
2. niftyindices.com → Historical Data → Total Returns Index → CSV → `ief import tri "Nifty 50 TRI" file.csv`
3. Index/mutual fund look-through: AMC monthly portfolio → CSV with `name,isin,symbol,sector,weight_pct`
   → `ief import disclosure <scheme_code> file.csv --as-of 2026-10-31`

## 2. Dashboard

```bash
ief dashboard            # http://127.0.0.1:8601  (local only; log in with the Fund Manager account)
```

## 3. Recording real transactions (only you can)

Use the dashboard Holdings page, or the CLI (prompts for your password):

```bash
ief txn add --type CONTRIBUTION --amount 10000 --date 2026-12-01
ief txn charges --side BUY --quantity 5 --price 1970          # estimate before you trade
ief txn add --type BUY --symbol SUNPHARMA --quantity 5 --price 1970 --charges 13.12 --date 2026-12-02
ief txn add --type DIVIDEND --symbol SUNPHARMA --quantity 5 --price 5.5 --charges 0 --date 2027-08-01
ief txn add --type SPLIT --symbol XYZ --ratio-num 5 --ratio-den 1 --date ...   # 1 -> 5
ief txn add --type BONUS --symbol XYZ --ratio-num 1 --ratio-den 1 --date ...   # 1 extra per 1 held
ief txn reverse --id 12 --note "price typo"                   # mistakes are reversed, never edited
ief txn verify                                                 # check chain + your signatures
```

Enter charges from the contract note (they are the authority; the estimator is a guide).

## 4. Agents (Hermes)

Prerequisite: a working model provider (see §8). Then:

```bash
hermes -z "Load ief-cio and evaluate SUNPHARMA end to end (13-step framework)."
ief recs list                       # what the CIO recorded (gate-checked)
ief recs memo --id 3                # investment-committee memorandum
ief recs decide --id 3 --decision approved --note "start with 5 shares"   # password
ief agent activity                  # every accepted / rejected agent submission
```

Scheduled workflows: `hermes cron list`. Deterministic jobs are active; CIO jobs are paused until you
run `hermes cron resume ief-cio-daily` (and weekly/monthly/quarterly/annual). Jobs only fire while the
Hermes gateway runs: `hermes gateway install` (service) or `hermes gateway run` (foreground).

| Job | Schedule (IST) | LLM | What |
|---|---|---|---|
| ief-sync-market | 18:30 Mon-Fri | no | prices (holdings + watchlist), corporate actions, indices, TRI estimate, NAVs, news |
| ief-sync-news | 08,11,14,17,21:00 | no | RSS feeds, de-duplicated |
| ief-alerts | every 30 min | no | delivers undelivered HIGH alerts, then stamps them |
| ief-report-daily/weekly/monthly/quarterly/annual | 19:00 weekdays / Sat 09:00 / 1st 09:00 / 20 Feb,May,Aug,Nov / 20 Apr | no | report stored + PDF in `exports/` |
| ief-backup | 23:45 daily | no | verified online backup, integrity check |
| ief-cio-daily … annual | 19:30 weekdays, Sat 10:00, 1st 10:00, 15 Feb/May/Aug/Nov, 15 Apr | **yes (paused)** | agent workflows in `ief-cio/references/workflows.md` |

## 5. Backup and recovery

- Automatic: `ief-backup` keeps the last 30 verified copies in `backups/`.
- Manual: `ief backup --dest /media/usb/ief`. Copy `backups/` off the machine regularly (encrypted).
- Restore: stop the dashboard and Hermes gateway, then
  `cp backups/fund-YYYYMMDD-HHMMSS.db var/fund.db && rm -f var/fund.db-wal var/fund.db-shm && ief verify`.
- The password is not recoverable. Without it the ledger can still be read, but new transactions and
  approvals cannot be signed and signatures cannot be verified. Store it in a password manager.

## 6. Configuration

| What | Where |
|---|---|
| Sector targets, limits, alert thresholds, charges, tax rates, benchmarks | Dashboard Settings or `ief policy set --file changes.yaml --reason "..."` |
| Company sector override / conglomerate exposure | `ief universe reclassify --symbol X --sector "..." --reason ...` / `company_sector_exposure` |
| Job schedules / delivery | `hermes cron edit <job> --schedule ... --deliver telegram` |
| Database location | `IEF_DB` env var (default `var/fund.db`) |

## 7. Troubleshooting

| Symptom | Fix |
|---|---|
| `fund policy not initialised` | run `ief init` |
| `This action needs the Fund Manager's password at an interactive terminal` | run the command yourself in a terminal (agents cannot) |
| Holding shows "price unavailable" | `ief sync prices SYMBOL`; NSE MCP has EQ/BE series only |
| Valuation refuses (`shares outstanding unavailable`, `need 3 years of revenue`) | import the Screener export or have the fundamental agent submit filed figures |
| Risk = INSUFFICIENT_DATA | fewer than 60% of risk dimensions have data - load fundamentals and shareholding |
| Benchmark labelled TRI_ESTIMATED | import the official TRI CSV |
| `ief verify` fails | the database was edited outside the app - restore the last good backup and investigate |
| Cron jobs never run | `hermes cron status` - start the gateway |
| Agent run: `No LLM provider configured` | §8 |

## 8. Enabling the agents (needs your decision)

Hermes currently has no usable model (anonymous Nous key expired 2026-11-25). Options:
- `hermes auth upgrade` - sign in with a Nous account (check its tier's model access and limits).
- `hermes model` - choose a provider and enter an API key (e.g. Anthropic, OpenRouter). Paid per token.
Rough usage: a full 13-step company evaluation ≈ 6-10 agent runs; daily workflow ≈ 1-3 runs.
Costs depend entirely on the model chosen; start with the daily job only and watch usage.

## 9. Uninstall the Hermes wiring

`bash hermes/uninstall.sh` removes jobs, the skills symlink, cron wrappers and the CLI link. Data stays.
