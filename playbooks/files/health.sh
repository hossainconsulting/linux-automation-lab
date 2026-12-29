#!/usr/bin/env bash
set -euo pipefail
echo "host=$(hostname) date=$(date -Iseconds)"
echo "disk_root_used=$(df --output=pcent / | tail -1 | tr -d ' ')"
echo "mem_avail_mb=$(free -m | awk '/Mem:/ {print $7}')"
echo "failed_units=$(systemctl --failed --no-legend | wc -l)"
echo "load=$(cut -d' ' -f1-3 /proc/loadavg)"
