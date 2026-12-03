#!/usr/bin/env bash
# Hermes cron (--no-agent): deliver undelivered HIGH-priority alerts immediately. Empty output = silent.
set -uo pipefail
IEF_HOME="${IEF_HOME:-$HOME/indian-equity-fund}"
"$IEF_HOME/.venv/bin/ief" alerts pending --mark
