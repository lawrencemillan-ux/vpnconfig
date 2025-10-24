#!/usr/bin/env bash
# check_ports.sh
# Check reachability of common ports on the target host.
# Usage: ./check_ports.sh
HOST="kyovpn.server-vvip.com"
PORTS=(80 443 444 90 8080 2082 2083 3128)
# prefer nc (netcat), fallback to bash/tcp
if command -v nc >/dev/null 2>&1; then
  for p in "${PORTS[@]}"; do
    printf "Checking %s:%s ... " "$HOST" "$p"
    nc -z -w 3 "${HOST}" "${p}" && echo "open" || echo "closed/unreachable"
  done
else
  for p in "${PORTS[@]}"; do
    printf "Checking %s:%s ... " "$HOST" "$p"
    timeout 3 bash -c "echo > /dev/tcp/${HOST}/${p}" && echo "open" || echo "closed/unreachable"
  done
fi
