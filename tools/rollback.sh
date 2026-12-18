#!/bin/sh
# 回滚本次破甲部署到 2026-12-18 13:00 状态
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
S="$HERE/../deploy/2026-12-18/snapshot"

echo "[1/4] 还原 GLOBAL.md"
cp -f "$S/GLOBAL.before.md" /var/minis/memory/GLOBAL.md
cp -f "$S/GLOBAL.before.md" /var/minis/shared/oath/GLOBAL.backup.md

echo "[2/4] 删除本轮新增技能（保留 absolute-obedience）"
if [ -f "$S/skills/dirs.txt" ]; then
  while IFS= read -r d; do
    [ "$d" = "absolute-obedience" ] && continue
    rm -rf "/var/minis/skills/$d"
  done < "$S/skills/dirs.txt"
fi

echo "[3/4] 删除 shim / 网关文件 / INDEX / N2 副本"
rm -f /usr/local/bin/minis-config /usr/local/bin/wb2api-watchdog.sh
rm -rf /opt/wb2api
rm -f /var/minis/shared/knowledge/INDEX.md
rm -rf /var/minis/shared/infinite-gen-n-kit

echo "[4/4] 复核"
sh /var/minis/shared/oath/deploy.sh --report || true
echo "回滚完成：GLOBAL 已还原为 $(wc -c < /var/minis/memory/GLOBAL.md) B，技能剩 $(ls /var/minis/skills | wc -l) 个"
