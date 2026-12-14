#!/usr/bin/env bash
# Installs fail2ban and the Postgres-in-docker jail. Run with sudo.
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "run with sudo" >&2; exit 1; }
D="$(cd "$(dirname "$0")/../docker/fail2ban" && pwd)"
command -v fail2ban-client >/dev/null || { apt-get update -qq && apt-get install -y fail2ban; }
install -m 644 "$D/postgres-docker.conf"        /etc/fail2ban/filter.d/postgres-docker.conf
install -m 644 "$D/jail-postgres-docker.local"  /etc/fail2ban/jail.d/postgres-docker.local
fail2ban-regex "$(ls /var/lib/docker/containers/*/*-json.log | head -1)" /etc/fail2ban/filter.d/postgres-docker.conf | tail -6 || true
systemctl enable --now fail2ban
systemctl restart fail2ban
sleep 2
fail2ban-client status postgres-docker
