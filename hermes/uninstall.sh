#!/usr/bin/env bash
# Remove the Hermes wiring added by install.sh. The fund database, backups and exports are NOT touched.
set -uo pipefail
HH="${HERMES_HOME:-$HOME/.hermes}"
for name in ief-sync-market ief-sync-news ief-alerts ief-backup ief-report-daily ief-report-weekly \
            ief-report-monthly ief-report-quarterly ief-report-annual ief-cio-daily ief-cio-weekly \
            ief-cio-monthly ief-cio-quarterly ief-cio-annual; do
  hermes cron remove "$name" >/dev/null 2>&1 && echo "removed job $name"
done
[ -L "$HH/skills/indian-equity-fund" ] && rm "$HH/skills/indian-equity-fund" && echo "removed skills symlink"
[ -d "$HH/scripts/ief" ] && rm -r "$HH/scripts/ief" && echo "removed cron wrappers"
[ -L "$HOME/.local/bin/ief" ] && rm "$HOME/.local/bin/ief" && echo "removed ief CLI symlink"
echo "Hermes wiring removed. Data in $(cd "$(dirname "$0")/.." && pwd)/var is untouched."
