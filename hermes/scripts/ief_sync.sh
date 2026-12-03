#!/usr/bin/env bash
# Hermes cron (--no-agent): refresh data from approved sources. Silent on success; prints only on failure.
# Usage: ief_sync.sh <prices|indices|nav|news|all>
set -uo pipefail
IEF_HOME="${IEF_HOME:-$HOME/indian-equity-fund}"
LOG="$IEF_HOME/var/logs/sync-$(date +%Y%m%d).log"
mkdir -p "$(dirname "$LOG")"
what="${1:-all}"
if ! out=$("$IEF_HOME/.venv/bin/ief" sync "$what" --json 2>&1); then
  echo "[IEF] sync $what FAILED: $(printf "%s" "$out" | tail -c 400)"
  exit 0
fi
echo "$(date -Is) sync $what $out" >> "$LOG"
errors=$(printf '%s' "$out" | grep -c '"ERROR' || true)
if [ "$errors" -gt 0 ]; then
  echo "[IEF] sync $what completed with $errors source error(s); see $LOG"
fi
