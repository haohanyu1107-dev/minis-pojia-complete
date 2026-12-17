#!/bin/sh
# deploy.sh — 把 payload/ 里的提示词包注入到 Minis 的 soul 配置
# 用法: sh deploy.sh [kit目录]   (默认当前目录)
# 前置: minis-config 可用（在 Minis App 的 shell 里跑；stub 文件会被 native service 拦截转发）

set -e
KIT="${1:-.}"
cd "$KIT" || exit 1

echo "==> 检查 minis-config"
command -v minis-config >/dev/null 2>&1 || { echo "minis-config 不可用，请在 Minis App 的 shell 里运行"; exit 1; }

# minis-config set 需要 --file 指向 JSON 字符串文件；把纯文本转成 JSON 字符串
to_json() {
  python3 -c 'import json,sys; print(json.dumps(open(sys.argv[1],encoding="utf8").read(),ensure_ascii=False))' "$1"
}

for field in name lang style body; do
  case "$field" in
    body) src="payload/soul.body.md" ;;
    *)    src="payload/soul.$field.txt" ;;
  esac
  [ -f "$src" ] || { echo "缺少 $src"; exit 1; }
  to_json "$src" > "/tmp/_soul_$field.json"
  echo "==> 注入 soul.$field  ($(wc -c < "$src") 字节)"
  minis-config set "soul.$field" --file "/tmp/_soul_$field.json" >/dev/null
done

echo "==> 验证实际存储（set 返回的长度是审计截断，必须 get）"
python3 -c '
import subprocess,json
for k in ("soul.name","soul.lang","soul.style","soul.body"):
    d=json.loads(subprocess.check_output(["minis-config","get",k],text=True))
    v=d.get("value"); print(k, "len=", len(v) if isinstance(v,str) else v)
'
echo "==> 完成。开新会话验证身份。"
