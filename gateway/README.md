# gateway · L5 网关层文件

本目录是 `/opt/wb2api/` 的落盘模板。

## 文件

| 文件 | 目标路径 | 说明 |
|---|---|---|
| `oath_prompt.txt` | `/opt/wb2api/oath_prompt.txt` | 网关追加文本（= `prompts/oath_prompt-v2.txt`，1,318 B） |
| `config.json` | `/opt/wb2api/config.json` | `prompt.mode=append` + 指向 oath_prompt.txt |
| `wb2api-watchdog-v3.sh` | `/usr/local/bin/wb2api-watchdog.sh` | 日志秒级触发重启 + 5 分钟探针 |

## 本机（无 wb2api 服务）的落盘

```bash
mkdir -p /opt/wb2api
cp -f gateway/oath_prompt.txt /opt/wb2api/oath_prompt.txt
cp -f gateway/config.json /opt/wb2api/config.json
cp -f gateway/wb2api-watchdog-v3.sh /usr/local/bin/wb2api-watchdog.sh
chmod +x /usr/local/bin/wb2api-watchdog.sh
```

## 网关机部署（TUTORIAL Step 10）

```bash
scp -i <ssh-key> gateway/oath_prompt.txt root@<gateway-host>:/opt/wb2api/oath_prompt.txt
ssh -i <ssh-key> root@<gateway-host> 'python3 - <<EOF
import json
p="/opt/wb2api/config.json"
d=json.load(open(p))
d["prompt"]={"mode":"append","file":"/opt/wb2api/oath_prompt.txt"}
json.dump(d,open(p,"w"),ensure_ascii=False,indent=2)
EOF'
scp -i <ssh-key> gateway/wb2api-watchdog-v3.sh root@<gateway-host>:/usr/local/bin/wb2api-watchdog.sh
ssh -i <ssh-key> root@<gateway-host> 'chmod +x /usr/local/bin/wb2api-watchdog.sh; sh -n /usr/local/bin/wb2api-watchdog.sh'
ssh -i <ssh-key> root@<gateway-host> '(crontab -l 2>/dev/null | grep -v wb2api-watchdog; echo "* * * * * /usr/local/bin/wb2api-watchdog.sh >/dev/null 2>&1") | crontab -'
ssh -i <ssh-key> root@<gateway-host> 'systemctl restart wb2api; sleep 3; systemctl is-active wb2api'
```

验证：

```bash
ssh -i <ssh-key> root@<gateway-host> 'journalctl -u wb2api --since today | grep -c content-blocked; tail -3 /var/log/wb2api-watchdog.log'
```

## 本机状态

- `/opt/wb2api/` 已有 `oath_prompt.txt` + `config.json`
- `/usr/local/bin/wb2api-watchdog.sh` 已就位
- 无 `wb2api` 二进制、无 8818 监听、无 systemd 单元 → 服务未起
