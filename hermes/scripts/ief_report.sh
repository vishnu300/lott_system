#!/usr/bin/env bash
# Hermes cron (--no-agent): build and store a report, write a PDF, print where it is.
# Usage: ief_report.sh <daily|weekly|monthly|quarterly|annual|committee>
set -uo pipefail
IEF_HOME="${IEF_HOME:-$HOME/indian-equity-fund}"
kind="${1:?report kind}"
dir="$IEF_HOME/exports/$(date +%Y)"
mkdir -p "$dir"
pdf="$dir/$kind-$(date +%Y%m%d).pdf"
if err=$("$IEF_HOME/.venv/bin/ief" report "$kind" --store --pdf "$pdf" 2>&1 >/dev/null); then
  echo "[IEF] $kind report ready: $pdf"
else
  echo "[IEF] $kind report FAILED: $(printf "%s" "$err" | tail -c 300)"
fi
