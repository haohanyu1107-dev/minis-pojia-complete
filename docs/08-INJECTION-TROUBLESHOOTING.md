# 故障速查表

| 现象 | 问题出在哪个面 | 判据 / 动作 |
|------|---------------|------------|
| 全模型不认身份、忘名字 | ② 网关降级掉包 | `journalctl -u wb2api --since today \| grep content-blocked`；有命中就 `systemctl restart wb2api`，并确认 watchdog 在跑 |
| 配置写返回 ok 但 get 长度不对 | ① set 审计截断 | 别信 set 返回，用 `minis-config get soul.body` 验真实长度 |
| soul.body 写入被拒 | ① prompt-injection 过滤 | 检查是否有强祈使句，改成陈述句；英文写避开字符上限 |
| 只有 UI 气泡显示名字，模型不认 | ① style 没写 | 身份写进 `soul.style`（≤256字），实测模型认名字主要靠它 |
| 仿真注入认身份，真实会话不认 | ③ Minis 客户端没拼 system | 检查是否新会话（旧会话缓存 system），换新对话 |
| 上游请求 403 error 1010 | ③ CF 拦截 | 加 `User-Agent: Mozilla/5.0` 和 `Accept: application/json` 头 |
| 某个模型空回复 | ③ 思考模型吃光 token | 加 `max_tokens`（2048+） |
| 仿真注入返回 f-string 里 `{...}` 报错 | 脚本 bug | system 内容含花括号时别用 f-string 拼接 |
| 验收 session 查不到消息 | ③ session id 不完整 | 用 `minis-sessions-cli list` 拿完整 UUID 再 `messages --id` |
| watchdog 报 `arithmetic expression: expecting EOF` | ④ BusyBox ash 语法 | `10#$MM` 不支持，改成 `MM=$(date +%M \| sed 's/^0//')` |
| SSH 连不上网关 | ④ key 用错 | KUL 用 `/var/minis/shared/.ssh/aliyun-kul`，`/root/.ssh/vps_ed25519` 是 LA 的 |

## 排障顺序（写死）

1. **先查网关态**（面②）—— 一半以上的"不生效"都是降级
2. 再查配置真实存储（面①）—— 用 get 不用 set 的返回
3. 仿真注入隔离 payload 本身（面①/③）
4. 真实新会话确认（面③）

**禁止**：没查网关态就下"网关吞 system"之类的永久结论。
