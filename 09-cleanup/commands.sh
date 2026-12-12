#!/usr/bin/env bash
# Stop everything and delete the demo cluster data
set -uo pipefail

for port in 7000 7001 7002 7003 7004 7005 7006 7007; do
  redis-cli -p $port shutdown nosave 2>/dev/null || true
done
sleep 1
sudo rm -rf /opt/redis-cluster
echo "Cluster stopped and data removed."
