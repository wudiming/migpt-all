#!/bin/sh
set -e

STATE_DIR="/root/.xiaomi-llm-bridge"
mkdir -p "$STATE_DIR"

# 首次启动时若持久化目录内尚无配置文件，自动复制默认配置模板以供控制台或手动修改
if [ ! -f "$STATE_DIR/config.yaml" ] && [ ! -f "$STATE_DIR/state.json" ]; then
  cp /app/config.yaml.example "$STATE_DIR/config.yaml"
  echo "[Entrypoint] 已在 $STATE_DIR/config.yaml 生成初始配置文件"
fi

exec python3 /app/main.py "$@"
