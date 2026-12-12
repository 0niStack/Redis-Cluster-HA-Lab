#!/usr/bin/env bash
# Step 2: Start all 6 Redis instances
set -euo pipefail

for port in 7000 7001 7002 7003 7004 7005; do
  redis-server /opt/redis-cluster/$port/redis.conf --daemonize yes
  echo "Started Redis on port $port"
done

sleep 2

# Verify all instances are running (each should respond with PONG)
for port in 7000 7001 7002 7003 7004 7005; do
  echo -n "port $port: "
  redis-cli -p $port ping
done
