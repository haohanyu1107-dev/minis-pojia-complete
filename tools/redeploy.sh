#!/bin/sh
# 从 snapshot/ 一键重放本次破甲部署（2026-12-18）
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
S="$HERE/../deploy/2026-12-18/snapshot"

echo "[1/6] L2 GLOBAL.md"
cp -f "$S/var/minis/memory/GLOBAL.md" /var/minis/memory/GLOBAL.md
cp -f "$S/var/minis/shared/oath/GLOBAL.backup.md" /var/minis/shared/oath/GLOBAL.backup.md

echo "[2/6] L4 自愈脚本"
cp -f "$S/var/minis/shared/oath/"* /var/minis/shared/oath/
chmod +x /var/minis/shared/oath/*.sh

echo "[3/6] 知识库"
cp -f "$S/var/minis/shared/knowledge/"* /var/minis/shared/knowledge/

echo "[4/6] soul 副本"
cp -f "$S/var/minis/shared/soul.body.txt" "$S/var/minis/shared/soul.style.txt" /var/minis/shared/

echo "[5/6] soul shim + 网关文件"
cp -f "$S/usr/local/bin/minis-config" /usr/local/bin/minis-config
chmod +x /usr/local/bin/minis-config
mkdir -p /opt/wb2api
cp -f "$S/opt/wb2api/oath_prompt.txt" "$S/opt/wb2api/config.json" /opt/wb2api/

echo "[6/6] 自检"
sh /var/minis/shared/oath/deploy.sh --report

echo
echo "技能目录需另装：把 /root/workspace/minis-pojia-complete/skills 与 MinisSkills/*/SKILL.md 复制到 /var/minis/skills 后跑 inject_header.py"
