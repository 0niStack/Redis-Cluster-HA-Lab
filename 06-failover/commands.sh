#!/usr/bin/env bash
# Step 6: Simulate failover (stops master on port 7001, then restarts it)
set -euo pipefail

echo "=== masters before ==="
redis-cli -p 7000 cluster nodes | grep master

echo "=== stopping master on 7001 ==="
redis-cli -p 7001 shutdown nosave || true

echo "Waiting 10 seconds for promotion..."
sleep 10

echo "=== cluster nodes after (replica should now be master) ==="
redis-cli -p 7000 cluster nodes

echo "=== cluster state ==="
redis-cli -p 7000 cluster info | grep cluster_state
# Expected: cluster_state:ok

echo "=== bring 7001 back (it rejoins as a replica) ==="
redis-server /opt/redis-cluster/7001/redis.conf --daemonize yes
sleep 5
redis-cli -p 7000 cluster nodes
