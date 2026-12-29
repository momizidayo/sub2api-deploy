#!/bin/sh
redis-server --daemonize yes --port 6379 --save '' --appendonly no --maxmemory 64mb --maxmemory-policy allkeys-lru --protected-mode no
exec /app/docker-entrypoint.sh /app/sub2api
