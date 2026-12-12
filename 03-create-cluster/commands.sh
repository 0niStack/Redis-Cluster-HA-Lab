#!/usr/bin/env bash
# Step 3: Create the cluster (3 masters + 3 replicas)
set -euo pipefail

# --cluster-yes skips the interactive confirmation (remove it to review the plan first)
redis-cli --cluster create \
  127.0.0.1:7000 \
  127.0.0.1:7001 \
  127.0.0.1:7002 \
  127.0.0.1:7003 \
  127.0.0.1:7004 \
  127.0.0.1:7005 \
  --cluster-replicas 1 \
  --cluster-yes
