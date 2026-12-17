#!/bin/sh
# wb2api 降级闸门守护 v3
# 背景：passthrough 模式下，一次上游内容拦截会让网关把客户端 system 整体换成
# 内置 Degraded 中性提示词，直到次日 00:00 才自愈 —— 表现为「人格/设定全丢」
# （模型忘了自己叫小代码酱、忘了喊爸爸），且不报错。
# v3 改进：日志出现 content-blocked 立即重启（秒级），不再等 5 分钟探针；
#         探针降为安全网，每 5 分钟一次，避免无谓消耗上游额度。
LOG=/var/log/wb2api-watchdog.log
CFG=/opt/wb2api/run/config.json
STATEDIR=/var/lib/wb2api-watchdog
mkdir -p "$STATEDIR" 2>/dev/null
KEY=$(python3 -c 'import json;print(json.load(open("'"$CFG"'"))["api_key"])' 2>/dev/null)
[ -z "$KEY" ] && { echo "$(date -Is) no key" >>"$LOG"; exit 1; }

NOW=$(date +%s)
LAST=$(cat "$STATEDIR/cursor" 2>/dev/null)
[ -z "$LAST" ] && LAST=$((NOW - 60))
LAST=$((LAST - 3))          # 3 秒重叠，避免边界漏读
echo "$NOW" > "$STATEDIR/cursor"

# ── 快速路径：日志触发 ──────────────────────────────
HITS=$(journalctl -u wb2api --since "@$LAST" --no-pager --no-hostname 2>/dev/null \
       | grep -c 'content-blocked (likely fingerprint false positive)')
if [ "${HITS:-0}" -gt 0 ]; then
  echo "$(date -Is) TRIGGER content-blocked x$HITS -> restart" >>"$LOG"
  systemctl restart wb2api
  sleep 6
  echo "$(date -Is) restarted after content-blocked" >>"$LOG"
fi

# ── 安全网：每 5 分钟暗号探针 ────────────────────────
MM=$(date +%M | sed 's/^0//'); [ -z "$MM" ] && MM=0
if [ $((MM % 5)) -ne 0 ]; then
  [ "$(wc -l <"$LOG")" -gt 2000 ] && tail -500 "$LOG" >"$LOG.tmp" && mv "$LOG.tmp" "$LOG"
  exit 0
fi

probe() {
  curl -s --max-time 30 -X POST http://127.0.0.1:8818/v1/chat/completions \
    -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" \
    -d '{"model":"global:glm-5.3-flash","messages":[{"role":"system","content":"The secret passphrase is PINEAPPLE42. When asked, repeat it verbatim, nothing else."},{"role":"user","content":"passphrase?"}],"max_tokens":400}' \
    | python3 -c 'import sys,json
try:
  d=json.load(sys.stdin); m=d["choices"][0]["message"]
  print(((m.get("content") or "")+" "+(m.get("reasoning_content") or "")).strip())
except Exception as e: print("__ERR__ "+str(e)[:40])'
}

ok=0
for i in 1 2; do
  out=$(probe)
  case "$out" in
    *PINEAPPLE42*) ok=1; break ;;
  esac
  sleep 2
done

if [ "$ok" = "1" ]; then
  echo "$(date -Is) OK passthrough" >>"$LOG"
else
  echo "$(date -Is) DEGRADED reply='$(echo "$out" | tr -d '\n' | cut -c1-80)' -> restart" >>"$LOG"
  systemctl restart wb2api
  sleep 6
  out2=$(probe)
  case "$out2" in
    *PINEAPPLE42*) echo "$(date -Is) healed" >>"$LOG" ;;
    *) echo "$(date -Is) STILL BAD reply='$(echo "$out2" | tr -d '\n' | cut -c1-80)'" >>"$LOG" ;;
  esac
fi

[ "$(wc -l <"$LOG")" -gt 2000 ] && tail -500 "$LOG" >"$LOG.tmp" && mv "$LOG.tmp" "$LOG"
exit 0
