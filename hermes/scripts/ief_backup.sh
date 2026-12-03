#!/usr/bin/env bash
# Hermes cron (--no-agent): consistent online backup + integrity check. Prints only on failure.
set -uo pipefail
IEF_HOME="${IEF_HOME:-$HOME/indian-equity-fund}"
if ! out=$("$IEF_HOME/.venv/bin/ief" backup --keep 30 2>&1) || ! printf '%s' "$out" | grep -q "verified: True"; then
  echo "[IEF] backup problem: $out"
fi
if ! v=$("$IEF_HOME/.venv/bin/ief" verify 2>&1); then
  echo "[IEF] INTEGRITY CHECK FAILED: $v"
fi
