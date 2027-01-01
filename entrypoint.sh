#!/bin/sh
# 启动时自动更新 Sub2API 到 GitHub 最新 release（失败则用镜像内版本，不阻塞启动）
(
  set -e
  TAG=$(wget -qO- -T 10 https://api.github.com/repos/Wei-Shaw/sub2api/releases/latest | grep -m1 '"tag_name"' | cut -d'"' -f4)
  [ -n "$TAG" ] || exit 0
  VER=${TAG#v}
  CUR=$(cat /app/.sub2api-version 2>/dev/null || echo none)
  [ "$CUR" = "$VER" ] && exit 0
  echo "[auto-update] $CUR -> $VER"
  cd /tmp
  wget -q -T 60 "https://github.com/Wei-Shaw/sub2api/releases/download/$TAG/sub2api_${VER}_linux_amd64.tar.gz" -O sub2api.tar.gz
  tar xzf sub2api.tar.gz
  BIN=$(find . -maxdepth 2 -name sub2api -type f | head -1)
  [ -n "$BIN" ] || exit 0
  chmod +x "$BIN"
  cp "$BIN" /app/sub2api.new && mv /app/sub2api.new /app/sub2api
  echo "$VER" > /app/.sub2api-version
  echo "[auto-update] updated to $VER"
) || echo "[auto-update] check failed, using bundled version"

redis-server --daemonize yes --port 6379 --save '' --appendonly no --maxmemory 64mb --maxmemory-policy allkeys-lru --protected-mode no
exec /app/docker-entrypoint.sh /app/sub2api
