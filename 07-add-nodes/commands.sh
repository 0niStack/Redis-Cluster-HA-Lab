#!/usr/bin/env bash
# Add a new master (7006) and its replica (7007) to the running cluster, then reshard
set -euo pipefail

# 1. Config files for the new nodes (same as step 1)
for port in 7006 7007; do
  mkdir -p /opt/redis-cluster/$port
  cat > /opt/redis-cluster/$port/redis.conf << CONF
port $port
bind 0.0.0.0
protected-mode no
cluster-enabled yes
cluster-config-file nodes-$port.conf
cluster-node-timeout 5000
appendonly yes
appendfilename "appendonly-$port.aof"
dir /opt/redis-cluster/$port
maxmemory 256mb
maxmemory-policy allkeys-lru
logfile /opt/redis-cluster/$port/redis.log
loglevel notice
CONF
done

# 2. Start the new instance on 7006 and add it as a master
redis-server /opt/redis-cluster/7006/redis.conf --daemonize yes
sleep 2
redis-cli --cluster add-node 127.0.0.1:7006 127.0.0.1:7000

# 3. Find node IDs
NEW_ID=$(redis-cli -p 7006 cluster myid)
SOURCE_ID=$(redis-cli -p 7000 cluster myid)   # take slots from the master on 7000
echo "new master: $NEW_ID"
echo "source    : $SOURCE_ID"

# 4. Reshard: move 4096 hash slots to the new master
redis-cli --cluster reshard 127.0.0.1:7000 \
  --cluster-from "$SOURCE_ID" \
  --cluster-to "$NEW_ID" \
  --cluster-slots 4096 \
  --cluster-yes

# 5. Add a replica for the new master
redis-server /opt/redis-cluster/7007/redis.conf --daemonize yes
sleep 2
redis-cli --cluster add-node 127.0.0.1:7007 127.0.0.1:7000 \
  --cluster-slave \
  --cluster-master-id "$NEW_ID"

# 6. Check
sleep 3
redis-cli --cluster check 127.0.0.1:7000
