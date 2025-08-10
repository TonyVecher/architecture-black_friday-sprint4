#!/bin/bash
set -e

wait_for_mongo() {
  local host=$1
  local port=$2
  echo "Waiting for MongoDB at $host:$port..."
  until mongosh --host $host --port $port --eval 'db.runCommand({ ping: 1 })' | grep 1 > /dev/null; do
    sleep 2
  done
}

echo "Starting cluster initialization..."

wait_for_mongo configSrv-primary 27017
wait_for_mongo configSrv-secondary1 27017
wait_for_mongo configSrv-secondary2 27017

wait_for_mongo shard1-primary 27018
wait_for_mongo shard1-secondary1 27018
wait_for_mongo shard1-secondary2 27018

wait_for_mongo shard2-primary 27019
wait_for_mongo shard2-secondary1 27019
wait_for_mongo shard2-secondary2 27019

# Check if configSrv is already initiated
if ! mongosh --host  configSrv-primary --port 27017 --quiet --eval 'rs.status().ok' | grep 1 > /dev/null; then
  echo "Initiating config server..."
  mongosh --host  configSrv-primary --port 27017 /scripts/init-configserver.js
else
  echo "Config server already initialized"
fi

# Shard 1
if ! mongosh --host shard1-primary --port 27018 --quiet --eval 'rs.status().ok' | grep 1 > /dev/null; then
  echo "Initiating shard1..."
  mongosh --host shard1-primary --port 27018 /scripts/init-shard1.js
else
  echo "Shard1 already initialized"
fi

# Shard 2
if ! mongosh --host shard2-primary --port 27019 --quiet --eval 'rs.status().ok' | grep 1 > /dev/null; then
  echo "Initiating shard2..."
  mongosh --host shard2-primary --port 27019 /scripts/init-shard2.js
else
  echo "Shard2 already initialized"
fi

wait_for_mongo mongos_router 27020

# Add shards only if not already present
if ! mongosh --host mongos_router --port 27020 --quiet --eval 'sh.status()' | grep shard2 > /dev/null; then
  echo "Adding shards to mongos..."
  mongosh --host mongos_router --port 27020 /scripts/init-router.js
else
  echo "Shards already added to mongos"
fi

echo "Initialization complete!"
