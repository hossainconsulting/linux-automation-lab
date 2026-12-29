#!/usr/bin/env bash
set -euo pipefail
dest=/var/backups/etc
mkdir -p "$dest"
tar -czf "$dest/etc-$(date +%F).tar.gz" /etc
find "$dest" -name 'etc-*.tar.gz' -mtime +14 -delete
