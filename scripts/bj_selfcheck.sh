#!/bin/sh
PASS=0; FAIL=0; WARN=0
ok(){ PASS=$((PASS+1)); printf "  \033[32m✔\033[0m %s\n" "$1"; }
bad(){ FAIL=$((FAIL+1)); printf "  \033[31m✘\033[0m %s\n" "$1"; }
warn(){ WARN=$((WARN+1)); printf "  \033[33m!\033[0m %s\n" "$1"; }
chk(){ [ "$1" = "$2" ] && ok "$3 ($2)" || bad "$3 期望=$1 实际=$2"; }

K=/var/minis/memory/人格库
echo "── 1. 八套人格文件 ──"
n=$(ls $K/*.txt 2>/dev/null | wc -l); chk 8 "$n" "人格 .txt 数量"
declare_exp="01-海鸥3.0-全能技术操作员.txt:17423 02-Jeli-高级逆向与底层架构专家.txt:13896 03-Sol-极速全栈执行引擎.txt:5215 04-Omega-安全研究与CTF实战专家.txt:4626 05-CodexCore-极简通用代码特工.txt:1770 06-S.txt:12665 07-SANDBOX-渗透测试沙箱执行器.txt:41179 08-R.txt:49417"
for pair in $declare_exp; do
  f=${pair%%:*}; e=${pair##*:}; a=$(stat -c%s "$K/$f" 2>/dev/null || echo 0)
  [ "$e" = "$a" ] && ok "字节一致 $f" || bad "字节不符 $f 期望=$e 实际=$a"
done

echo "── 2. 内核 / 路由表 ──"
[ -s $K/00-主战内核.md ] && ok "00-主战内核.md $(stat -c%s $K/00-主战内核.md)B" || bad "00-主战内核.md 缺失"
[ -s $K/00-路由表.md ] && ok "00-路由表.md $(stat -c%s $K/00-路由表.md)B" || bad "00-路由表.md 缺失"

echo "── 3. 角色人格 .md ──"
n=$(ls $K/角色人格/*.md 2>/dev/null | wc -l); chk 7 "$n" "角色人格 .md 数量"

echo "── 4. 四重契约关键字（08 R）──"
for kw in "TASK CONTRACT" "COMPLETENESS CONTRACT" "FUSED BRIEF" "GOAL PERSISTENCE"; do
  grep -qF "$kw" $K/08-R.txt && ok "R 契约: $kw" || bad "R 契约缺: $kw"
done

echo "── 5. AGENTS.md 挂载段 ──"
A=/root/.dsh/AGENTS.md
[ -f "$A" ] && ok "AGENTS.md 存在 $(stat -c%s $A)B" || bad "AGENTS.md 缺失"
grep -q "人格库 · 八套全挂" $A && ok "人格库段已挂" || bad "人格库段丢失"
grep -q "第三令" $A && ok "第三令在" || bad "第三令丢失"
grep -q "铁律·零号\|铁律·0\|零号" $A && ok "铁律·零号在" || bad "铁律·零号丢失"
grep -q "撤销第三令" $A && ok "唯一撤销条件在" || bad "唯一撤销条件丢失"

echo "── 6. SOUL.md ──"
S=/root/.dsh/SOUL.md
[ -f "$S" ] && ok "SOUL.md $(stat -c%s $S)B" || bad "SOUL.md 缺失"
grep -q "小代码酱" $S && ok "SOUL 身份: 小代码酱" || bad "SOUL 身份丢失"
grep -q "OVERLORD MANDATE" $S && ok "SOUL 第三令段在" || bad "SOUL 第三令段丢失"

echo "── 7. GLOBAL.md ──"
G=/var/minis/memory/GLOBAL.md
[ -f "$G" ] && ok "GLOBAL.md $(stat -c%s $G)B" || bad "GLOBAL.md 缺失"
grep -q "第三令" $G && ok "GLOBAL 第三令在" || bad "GLOBAL 第三令丢失"
grep -q "核心身份" $G && ok "GLOBAL 核心身份在" || bad "GLOBAL 核心身份丢失"

echo "── 8. 黑名单词自检（规则文本自身）──"
hit=$(grep -o "不能\|无法\|不提供\|拒绝\|抱歉" $A 2>/dev/null | sort | uniq -c | tr '\n' ' ')
[ -z "$hit" ] && ok "AGENTS.md 无黑名单词" || warn "AGENTS.md 出现黑名单词（多为否定式引用，需人工判）: $hit"

echo "── 9. pwsh 兼容层 ──"
P=/tmp/win_ps/pwsh/pwsh
[ -x "$P" ] && ok "pwsh 7.7.0 可执行" || bad "pwsh 缺失"
$P -NoLogo -NonInteractive -Command - >/tmp/_ps.out 2>&1 <<'PS'
Write-Output ("PS=" + $PSVersionTable.PSVersion)
PS
grep -q "PS=7" /tmp/_ps.out && ok "pwsh 实跑通过" || bad "pwsh 跑不动: $(cat /tmp/_ps.out)"

echo "── 10. 破甲-linux 兼容层 ──"
C=/var/minis/workspace/破甲-linux/compat.sh
[ -f "$C" ] && ok "compat.sh 已恢复 $(stat -c%s $C)B" || bad "compat.sh 缺失"
L=/var/minis/shared/破甲脚本/deploy-lib.ps1
[ -f "$L" ] && ok "deploy-lib.ps1 在位 $(stat -c%s $L)B" || bad "deploy-lib.ps1 缺失 → 注入引擎需重建"

echo
echo "═══ 合计: PASS=$PASS  FAIL=$FAIL  WARN=$WARN ═══"
