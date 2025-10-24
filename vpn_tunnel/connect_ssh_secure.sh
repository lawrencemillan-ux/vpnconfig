#!/usr/bin/env bash
# connect_ssh_secure.sh
# Safer version of connect_ssh.sh: reads credentials from .env or environment
# If SSH_PASS is not set, it will prompt for the password interactively.
#
# Usage:
#   cp vpn_tunnel/.env.sample vpn_tunnel/.env
#   # edit vpn_tunnel/.env to add SSH_PASS or export SSH_PASS in your shell
#   ./connect_ssh_secure.sh

set -euo pipefail

# Load .env if present (simple key=value loader)
ENVFILE="$(dirname "$0")/.env"
if [ -f "$ENVFILE" ]; then
  # shellcheck disable=SC1090
  set -o allexport
  # shellcheck disable=SC1090
  . "$ENVFILE"
  set +o allexport
fi

HOST=${SSH_HOST:-kyovpn.server-vvip.com}
USER=${SSH_USER:-trial-xx}
PORT=${SSH_PORT:-444}
SOCKSPORT=${SOCKS_PORT:-1080}

if [ -z "${SSH_PASS:-}" ]; then
  read -rsp "SSH password for ${USER}@${HOST}: " SSH_PASS
  echo
fi

# Prefer sshpass if available
if command -v ssh >/dev/null 2>&1 || command -v sshpass >/dev/null 2>&1; then
  if command -v sshpass >/dev/null 2>&1; then
    sshpass -p "$SSH_PASS" ssh -o StrictHostKeyChecking=no -o ServerAliveInterval=60 \
      -o ExitOnForwardFailure=yes -N -D "${SOCKSPORT}" -p "${PORT}" "${USER}@${HOST}"
  else
    # sshpass not found: ssh will prompt for password
    ssh -o StrictHostKeyChecking=no -o ServerAliveInterval=60 -o ExitOnForwardFailure=yes \
      -N -D "${SOCKSPORT}" -p "${PORT}" "${USER}@${HOST}"
  fi
else
  echo "ssh client not found. Install OpenSSH client." >&2
  exit 1
fi
