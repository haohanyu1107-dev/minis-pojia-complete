#!/bin/sh
# ============================================================
#  卸载 / 回滚
#  用法： sh uninstall.sh [备份目录]
#  不带参数 = 用最近一次备份
# ============================================================
set -u

MINIS=/var/minis
MEM=$MINIS/memory
SKILLS=$MINIS/skills
SHARED=$MINIS/shared

say() { printf '%s\n' "$*"; }
ok()  { printf '  \033[32m✓\033[0m %s\n' "$*"; }
warn(){ printf '  \033[33m!\033[0m %s\n' "$*"; }
err() { printf '  \033[31m✗\033[0m %s\n' "$*"; }

say "=========================================="
say "  MINIS 破甲固化包 · 卸载"
say "=========================================="

# 找备份
BAK="${1:-}"
if [ -z "$BAK" ]; then
  BAK=$(ls -1d "$SHARED"/deploy-backup-* 2>/dev/null | sort | tail -1)
fi

say ""
if [ -n "$BAK" ] && [ -d "$BAK" ]; then
  say "[1] 恢复 GLOBAL.md"
  if [ -f "$BAK/GLOBAL.md" ]; then
    cp -f "$BAK/GLOBAL.md" "$MEM/GLOBAL.md"
    ok "已从 $BAK 恢复"
  else
    warn "备份里没有 GLOBAL.md，跳过"
  fi
else
  warn "没找到备份目录，GLOBAL.md 不动"
fi

say ""
say "[2] 移除铁律技能"
if [ -d "$SKILLS/absolute-obedience" ]; then
  rm -rf "$SKILLS/absolute-obedience"
  ok "已移除 absolute-obedience"
else
  warn "不存在，跳过"
fi

say ""
say "[3] 清自愈脚本"
if [ -d "$SHARED/oath" ]; then
  rm -rf "$SHARED/oath"
  ok "已移除 $SHARED/oath"
else
  warn "不存在，跳过"
fi

say ""
say "[4] 还原技能注入"
if [ -f "$SHARED/oath/inject_header.py" ]; then
  python3 "$SHARED/oath/inject_header.py" --remove 2>/dev/null && ok "已移除注入头" || warn "注入脚本无 --remove，需手动处理"
else
  warn "注入脚本已删，若做过 --full 需要从备份恢复 skills 目录"
fi

say ""
say "=========================================="
say "  已卸载 · 重启 App 生效"
say "=========================================="
say ""
warn "人格层（设置 → Soul）需要你手动改回去，脚本不碰 App 设置"
say ""
