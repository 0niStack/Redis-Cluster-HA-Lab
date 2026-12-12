from redis.cluster import RedisCluster

# Connect to the Redis Cluster; the client discovers all nodes from the startup node
cluster = RedisCluster(host="127.0.0.1", port=7000, decode_responses=True)

# Basic operations work the same as standalone Redis
cluster.set("user:1", "alice")
print(f"Got value: {cluster.get('user:1')}")

# Hash tags force related keys to the same slot
cluster.set("{order:100}.items", "item1,item2")
cluster.set("{order:100}.total", "59.99")
cluster.set("{order:100}.status", "pending")

# Multi-key operations on related data
pipe = cluster.pipeline()
pipe.get("{order:100}.items")
pipe.get("{order:100}.total")
pipe.get("{order:100}.status")
print(f"Order data: {pipe.execute()}")
