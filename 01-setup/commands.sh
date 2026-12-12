#!/usr/bin/env bash
# Step 1: Install Redis and create one config file per node (ports 7000-7005)
set -euo pipefail

# --- Install Redis (Ubuntu/Debian) ---
sudo apt-get update
sudo apt-get install -y redis-server python3-pip python3-venv
# Stop the default single instance so it does not interfere
sudo systemctl disable --now redis-server || true

# --- Create directories for each node ---
sudo mkdir -p /opt/redis-cluster/{7000,7001,7002,7003,7004,7005}

# --- Generate configuration for each node ---
for port in 7000 7001 7002 7003 7004 7005; do
sudo tee /opt/redis-cluster/$port/redis.conf > /dev/null << CONF
# Basic settings
port $port
bind 0.0.0.0
protected-mode no

# Enable cluster mode
cluster-enabled yes
cluster-config-file nodes-$port.conf
cluster-node-timeout 5000

# Persistence settings
appendonly yes
appendfilename "appendonly-$port.aof"
dir /opt/redis-cluster/$port

# Memory limit - adjust for your environment
maxmemory 256mb
maxmemory-policy allkeys-lru

# Logging
logfile /opt/redis-cluster/$port/redis.log
loglevel notice
CONF
  echo "Config written for port $port"
done

# Let the current user own the data directories
sudo chown -R "$USER":"$USER" /opt/redis-cluster
