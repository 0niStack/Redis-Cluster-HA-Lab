# redis-cluster-ha

Redis Cluster with automatic sharding, replication and failover, as **pure shell commands**
(no Makefile, no Ansible). Based on "How to Set Up Redis Cluster for High Availability"
(Nawaz Dhandalamallersjamie, OneUptime).

Demo layout: 6 instances on one machine, ports 7000-7005 → 3 masters + 3 replicas.
In production, spread nodes across different servers or availability zones.

```
Master 1 (7000)  slots 0-5460      Replica (7003 or similar)
Master 2 (7001)  slots 5461-10922  Replica
Master 3 (7002)  slots 10923-16383 Replica
```

## Requirements
- Ubuntu/Debian host with sudo (tested approach: Ubuntu 22.04/24.04)
- Python 3 (only for step 05)

## Run in order

| Step | Folder | What it does |
|------|--------|--------------|
| 01 | `01-setup/` | Install Redis, create 6 config files in `/opt/redis-cluster/<port>/` |
| 02 | `02-start/` | Start all 6 instances and ping them |
| 03 | `03-create-cluster/` | `redis-cli --cluster create ... --cluster-replicas 1` |
| 04 | `04-verify/` | `cluster info`, `cluster nodes`, `--cluster check`, MOVED demo |
| 05 | `05-app/` | Python `RedisCluster` client with hash tags and pipeline |
| 06 | `06-failover/` | Stop master 7001, watch replica promotion, bring it back |
| 07 | `07-add-nodes/` | Add master 7006 + replica 7007, reshard 4096 slots |
| 08 | `08-production-checklist/` | THP, overcommit, somaxconn, file descriptors |
| 09 | `09-cleanup/` | Stop everything and delete data |

```bash
bash 01-setup/commands.sh
bash 02-start/commands.sh
bash 03-create-cluster/commands.sh
bash 04-verify/commands.sh
bash 05-app/commands.sh
bash 06-failover/commands.sh
bash 07-add-nodes/commands.sh    # optional
bash 08-production-checklist/commands.sh   # on real servers
bash 09-cleanup/commands.sh      # when finished
```

Each `commands.sh` is just the plain commands from the article in order, so you can also copy and paste them one by one.

## Notes
- `protected-mode no` and `bind 0.0.0.0` are added so nodes can talk to each other. For anything beyond a lab, add `requirepass`/`masterauth` or ACLs and restrict the ports (7000-7005 and cluster bus ports 17000-17005) with a firewall or security group.
- Cluster bus ports are client port + 10000. Open both on every node if you use multiple servers.
- In a multi-server setup, replace `127.0.0.1` with the real server IPs in `03-create-cluster` and in `app.py`, and set `cluster-announce-ip` if the nodes sit behind NAT.
- The article's `redis-server ... &` is replaced with `--daemonize yes` so the nodes keep running after the shell closes.
- Step 06 uses `shutdown nosave` like the article; in the cluster this is fine because the replica holds the data.
- `maxmemory-policy allkeys-lru` can evict keys when memory fills up; use `noeviction` if Redis is your primary datastore.
