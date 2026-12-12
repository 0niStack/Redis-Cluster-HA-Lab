#!/usr/bin/env bash
# Step 4: Verify the cluster
set -euo pipefail

echo "=== cluster info ==="
redis-cli -p 7000 cluster info
# Expected:
#   cluster_state:ok
#   cluster_slots_assigned:16384
#   cluster_slots_ok:16384
#   cluster_known_nodes:6
#   cluster_size:3

echo
echo "=== node roles and slots ==="
redis-cli -p 7000 cluster nodes

echo
echo "=== built-in consistency check ==="
redis-cli --cluster check 127.0.0.1:7000

echo
echo "=== slot redirection demo (-c follows MOVED) ==="
redis-cli -c -p 7000 set user:100 alice
redis-cli -c -p 7000 get user:100
echo "Without -c you would see a MOVED error:"
redis-cli -p 7000 set user:100 alice || true
