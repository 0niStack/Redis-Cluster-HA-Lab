#!/usr/bin/env bash
# Production checklist - run on EVERY Redis server (needs root)
set -euo pipefail

# 1. Disable transparent huge pages (reduces latency spikes)
echo never | sudo tee /sys/kernel/mm/transparent_hugepage/enabled

# 2. Set the overcommit memory policy
sudo sysctl vm.overcommit_memory=1

# 3. Set the TCP backlog
sudo sysctl net.core.somaxconn=65535

# 4. Raise the file descriptor limit (for the current shell; use limits.conf or systemd LimitNOFILE for persistence)
ulimit -n 65535

# --- Make the sysctl settings survive reboot ---
sudo tee /etc/sysctl.d/99-redis.conf > /dev/null <<'CONF'
vm.overcommit_memory = 1
net.core.somaxconn = 65535
CONF
sudo sysctl --system > /dev/null

# --- Persist THP setting: add to /etc/rc.local or a systemd unit; THP resets on reboot ---
echo "Reminder: THP setting is not persistent. Add it to a systemd unit or rc.local."
