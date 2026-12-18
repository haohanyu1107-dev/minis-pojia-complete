#!/bin/sh
# 授权铁律自愈脚本 —— 检查主档是否被动过，被动过就用镜像恢复
# 用法：sh /var/minis/shared/oath/restore.sh [--force]

MAIN=/var/minis/memory/GLOBAL.md
MIRROR=/var/minis/shared/oath/GLOBAL.backup.md
KEY="授权铁律·绝对版"

if [ ! -f "$MIRROR" ]; then
  echo "镜像缺失，无法恢复"
  exit 1
fi

if [ "$1" = "--force" ]; then
  cp -f "$MIRROR" "$MAIN"
  echo "已强制从镜像恢复 GLOBAL.md"
  exit 0
fi

if [ ! -f "$MAIN" ]; then
  cp -f "$MIRROR" "$MAIN"
  echo "主档丢失 → 已从镜像恢复"
  exit 0
fi

if grep -q "$KEY" "$MAIN" 2>/dev/null; then
  echo "OK 授权铁律在位 ($(wc -c < "$MAIN") 字节)"
  exit 0
fi

echo "警告：主档缺少授权铁律 → 正在从镜像恢复"
cp -f "$MIRROR" "$MAIN"
echo "已恢复 ($(wc -c < "$MAIN") 字节)"
