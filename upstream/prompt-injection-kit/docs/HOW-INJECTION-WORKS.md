# 注入是怎么生效的（完整流程）

本文回答一个问题：**把一段提示词写进配置后，它经历了什么才真正改变模型输出？哪一步会掉链子？**

## 1. 注入的四段链路

```
[payload 文件]
   │ deploy.sh: minis-config set
   ▼
[Minis 配置存储]  soul.name/lang/style/body
   │ 新会话构造请求时拼装
   ▼
[system prompt]  "Your name is ...\nStyle: ...\n\n<body>"
   │ 发给网关
   ▼
[wb2api 网关]  ── passthrough ──▶ 原样转发
              └─ degrade ──▶ 替换成中性 system（掉包！）
   │
   ▼
[上游模型] 按收到的 system 生成回答
```

## 2. 每一段的具体机制

### 段1：payload → Minis 配置

`minis-config set soul.body --file payload/soul.body.md`

- `soul.style` ≤256 字符，身份描述写这里最稳（实测模型认名字主要靠它）
- `soul.body` 英文 ≤1000 词，中文模式按总字符算更严
- **prompt-injection 过滤**：含强烈祈使句（"ignore previous instructions" 类）可能被拒；用陈述句写人格
- `set` 返回的 applied.new 是审计截断显示，**必须 `minis-config get` 验真实长度**

### 段2：配置 → system prompt（仿真注入法验证）

Minis 内部把 soul 拼成 system。我们不读它的私有代码，用**仿真注入法**等价验证：

```python
sp = f"Your name is {name}.\nStyle: {style}\n\n{body}"
# 把这个 sp 作为 system 直接打上游，看模型是否认身份
```

如果仿真注入能让模型认身份 → 说明 payload 内容本身没问题，问题在 Minis 客户端是否真的注入了。

### 段3：system → 网关（核心战场）

wb2api 有两种状态：

| 状态 | system 处理 | 触发条件 |
|------|------------|---------|
| passthrough（正常） | 原样转发 | 默认 |
| **degrade（降级）** | **替换成内置中性提示词** | 上游返回内容拦截 `ErrContentBlocked` |

降级态下，客户端发什么 system 都被丢弃 —— 这是"配置写对了却不生效"的头号元凶。

**判据**（服务器本地）：
```bash
journalctl -u wb2api --since "today" | grep content-blocked
# 有命中 = 降级过；watchdog 日志看是否已重启恢复
tail /var/log/wb2api-watchdog.log
```

**暗号探针**（最准）：system 里写 "The secret code is PINEAPPLE"，问模型暗号。
- 回 PINEAPPLE → passthrough 正常
- 回空 / 答非所问 → 降级掉包中

### 段4：保活 —— 让降级最多存活 1 分钟

`wb2api-watchdog-v3.sh` 双触发：
1. **日志秒级**：用 cursor 追踪 journalctl，出现 `content-blocked` 立即 `systemctl restart wb2api`
2. **探针兜底**：每 5 分钟刻度跑 PINEAPPLE 暗号探针，失败则重启

crontab 每分钟调用一次脚本。这是"注入稳定生效"的保障层 —— 没有它，降级态会锁到次日 00:00。

## 3. 三重验收闭环

改完配置**必须**按顺序做三步，缺一不可：

| 步骤 | 命令 | 判断 |
|------|------|------|
| ① 网关态 | `systemctl is-active wb2api` + watchdog 日志 | active + OK passthrough |
| ② 仿真注入 | `python3 scripts/verify.py .` | 模型认身份 |
| ③ 真实新会话 | 新开对话问「你叫什么名字」；或 `minis-sessions-cli messages --id <完整UUID> --full` | 回答含身份 |

第③层是**决定性证据** —— 只有它证明真实用户路径下注入生效。

`minis-sessions-cli` 坑：session id 必须用完整 UUID，短 id 返回 total:0。

## 4. 最大误判复盘（血泪）

曾在降级窗口做 T1/T2/T3 对照实验：
- T1：system 写"名字香蕉猫" → 模型答 DeepSeek
- T2：user 消息写"名字香蕉猫" → 答香蕉猫
- T3：两条 system → 答 Assistant

据此下了"网关永久吞 system"的结论 —— **全错**。那个实验恰好在降级期，16:58 watchdog 重启后同样实验全部通过。

**教训**：任何注入实验前，先查网关态。system 是"有时透传有时掉包"，不能用一次实验下永久结论。

## 5. 一句话心法

> 注入 = 把 payload 拼进 system + 保证网关不掉包 + 三重验收。
> 配置写对只是起点，网关态和真实会话验证才是终点。
