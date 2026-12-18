# WorkBuddy 本地又用不了 → oath_prompt.txt 权限踩死 — 2026-12-08 15:35

## 症状
爸爸报「workbuddy 本地模型用不了」。Minis 侧随便发消息无响应/报错。

## 真根因（一个，非三个）
`/opt/wb2api/oath_prompt.txt` 归属 **root:root 600**，而 `wb2api.service` 的 drop-in
`10-hardening.conf` 里写死 `User=wb2api / Group=wb2api`。

→ 服务启动时 `load config: prompt file /opt/wb2api/oath_prompt.txt: permission denied`
→ 进程 82ms 退出 → `Restart=always` 每 5s 重启一次 → **重启计数器飙到 3174 次**
→ nginx 18443 `proxy_pass 127.0.0.1:8818` 后端全挂 → 前台一律 **502**

**怎么埋的雷**：今天 15:19 加 oath 提示词时用 root 创建/编辑了 `oath_prompt.txt`，
`ProtectSystem=strict` + `User=wb2api` 组合下，root 新建文件的默认 600 归属直接把服务打死。
配置里 `"oath_prompt"` 字段（config.json 15:19 那版新增）才是触发点——之前没这文件，服务不读它自然不报错。

## 修复
```sh
# 1) 归还归属
chown wb2api:wb2api /opt/wb2api/oath_prompt.txt
chmod 600 /opt/wb2api/oath_prompt.txt

# 2) 防复发：加 drop-in，每次启动前强制纠偏（root 编辑过也能自愈）
# /etc/systemd/system/wb2api.service.d/20-oath-perm.conf
[Service]
ExecStartPre=+/bin/chown wb2api:wb2api /opt/wb2api/oath_prompt.txt
ExecStartPre=+/bin/chmod 600 /opt/wb2api/oath_prompt.txt
RestartSec=3

systemctl reset-failed wb2api
systemctl daemon-reload
systemctl restart wb2api
```
`+` 前缀 = 以 root 权限跑 ExecStartPre（drop-in 里 User= 生效后仍能 chown）。

## 验证（全真跑）
| 项 | 结果 |
|---|---|
| `systemctl is-active` | **active**，NRestarts=0 |
| `127.0.0.1:8818/v1/models` 带 key | 200，44 个模型 |
| `https://gateway.example.com:18443/v1/models` 无 key | 401（=服务活着，鉴权正常） |
| 公网 18443 带 key | 200，44 模型 |
| 公网流式 SSE | `: heartbeat` + chunk 正常出字 |
| **Minis 侧 minis-model-use 实调 14 模型** | **14/14 OK 出字** |
| Oracle 备用 `203.0.113.20:58636` | 带 key 200 |
| 故障注入测试：把文件改回 root:root 再 restart | ExecStartPre 自动救回，服务 active |
| `systemctl is-enabled` | enabled（开机自启在） |

## 判据（下次照这个查，按顺序）
1. `curl -o /dev/null -w "%{http_code}" https://gateway.example.com:18443/v1/models` → **502 = 后端死了**，不是网络/证书/key 问题
2. `ssh vps 'systemctl status wb2api'` → 看 `activating (auto-restart)` + `NRestarts` 很大 = 启动即崩溃循环
3. `tail /var/log/wb2api.log` → 找第一行错误。**`permission denied` 类优先查文件归属**，因为 drop-in 有 `User=` + `ProtectSystem=strict`
4. `ps aux | grep wb2api` 空 + `journalctl` 只有 systemd 的行（没有应用日志）= 应用在打日志前就死了 → 一定是配置加载阶段（config.json / oath_prompt / auths 目录权限）
5. 手动 `cd /opt/wb2api && ./wb2api` 用 **root** 跑能起来 = 100% 是权限/归属问题（root 能读，wb2api 不能）

## 入口现状（2026-12-08 15:35）
| 入口 | 状态 |
|---|---|
| `https://gateway.example.com:18443/v1` | ✅ **主力**，LE 证书有效，DNS 指向 203.0.113.12 |
| `http://203.0.113.20:58636/v1` | ✅ 备用（Oracle 中转），Minis 里是「WorkBuddy 本地（备用·Oracle）」 |
| `http://203.0.113.12:8818/v1` | ❌ 已废。config.json 从 12-05 起 `listen` 改成 `127.0.0.1:8818`（只内网），公网直连不通。Minis 主渠道已改走 18443 域名 |

## 顺手记的坑
- `minis-config get providers.$P.apiKey` 永远返回 `permission_denied`（设计如此，key 不回读）。要验证 key 对不对只能靠实调或 curl。
- `minis-config get models --filter $P` 返回的条目**不含 `modalitiesOverride` 字段**，要逐个 `minis-config get "models.$P/<model_id>.modalitiesOverride"` 查。现网 42 条模型里 `modalitiesOverride` 大多为 null（继承默认），实际 modalities 由模型名推断 —— 这次没坏。
- 真凶不是 modalities（12-05 那次是），这次纯权限。**别一上来就改 modalities，先看 502 还是 404**：502=后端死，404+「image model」=modalities 缺 text_output。
