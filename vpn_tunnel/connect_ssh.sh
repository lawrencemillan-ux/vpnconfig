#!/usr/bin/env bash
# connect_ssh.sh
# Attempts to create a dynamic SOCKS5 proxy via SSH.
# Tries OpenSSH port 444 first; falls back to Dropbear port 90 if 444 fails.
# Requires: ssh (OpenSSH) and sshpass for password login. Install sshpass if missing.
#
# Usage:
#   ./connect_ssh.sh
#
# After successful connection you'll have a SOCKS5 proxy at localhost:1080.

set -euo pipefail

HOST="kyovpn.server-vvip.com"
USER="trial-xx"
PASS="kyo"
PORTS=(444 90)   # try these ports in order
SOCKSPORT=1080

# Check for ssh and sshpass
command -v ssh >/dev/null 2>&1 || { echo "ssh not found. Install OpenSSH client."; exit 1; }
command -v sshpass >/dev/null 2>&1 || {
  echo "sshpass not found. Attempting to continue, but you'll be prompted for password if sshpass is missing."
  SSHPASS_AVAILABLE=false
} 
if [ -z "${SSHPASS_AVAILABLE:-}" ]; then SSHPASS_AVAILABLE=true; fi

try_connect() {
  local port=$1
  echo "Trying SSH on ${HOST}:${port} ..."
  if [ "$SSHPASS_AVAILABLE" = true ]; then
    # -N: do not execute remote command, -D: dynamic forward (SOCKS), -o ServerAlive...
    sshpass -p "${PASS}" ssh -o StrictHostKeyChecking=no -o ServerAliveInterval=60 -o ExitOnForwardFailure=yes -N -D ${SOCKSPORT} -p ${port} ${USER}@${HOST} &
    SSH_PID=$!
    sleep 2
    # check if process still alive
    if ps -p ${SSH_PID} > /dev/null 2>&1; then
      echo "SSH SOCKS5 proxy started at localhost:${SOCKSPORT} (pid ${SSH_PID})."
      echo "To stop: kill ${SSH_PID}"
      wait ${SSH_PID}
      return 0
    else
      echo "SSH failed to start on port ${port}."
      return 1
    fi
  else
    # Ask for password interactively
    ssh -o StrictHostKeyChecking=no -o ServerAliveInterval=60 -o ExitOnForwardFailure=yes -N -D ${SOCKSPORT} -p ${port} ${USER}@${HOST} &
    SSH_PID=$!
    sleep 2
    if ps -p ${SSH_PID} > /dev/null 2>&1; then
      echo "SSH SOCKS5 proxy started at localhost:${SOCKSPORT} (pid ${SSH_PID})."
      echo "To stop: kill ${SSH_PID}"
      wait ${SSH_PID}
      return 0
    else
      echo "SSH failed to start on port ${port}."
      return 1
    fi
  fi
}

for p in "${PORTS[@]}"; do
  if try_connect "$p"; then
    exit 0
  fi
done

echo "All connection attempts failed."
exit 2
