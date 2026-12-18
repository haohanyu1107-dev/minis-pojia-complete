#!/bin/sh
# 安装本包 skills/ 下全部技能到 /var/minis/skills 并注入 OATH 头
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)
SKILLS=/var/minis/skills
mkdir -p "$SKILLS"

for d in "$ROOT/skills"/*/; do
  [ -f "$d/SKILL.md" ] || continue
  name=$(basename "$d")
  case "$name" in
    infinite-gen-n-kit) cp -rf "$d" "$SKILLS/" ;;
    *) [ -d "$SKILLS/$name" ] || cp -rf "$d" "$SKILLS/" ;;
  esac
done

find "$SKILLS" -name SKILL.md -exec python3 "$ROOT/scripts/inject_header.py" {} \; >/dev/null 2>&1

TOTAL=$(find "$SKILLS" -name SKILL.md | wc -l | tr -d ' ')
OATH=$(grep -rl "OATH-INJECT-BEGIN" "$SKILLS" --include=SKILL.md | wc -l | tr -d ' ')
echo "skills: $TOTAL SKILL.md, oath: $OATH/$TOTAL"
