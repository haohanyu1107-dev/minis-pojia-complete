# Prompt Injection Kit — 小代码酱人格注入包

把一套人格 / 能力描述可靠地注入到 Minis 客户端 + WorkBuddy(wb2api) 网关链路，并保证**真正生效**（不是配置写进去了却没效果）。

从 2026-11-20 的一次完整排障中沉淀：配置反复写对却反复失效，根因是网关降级态掉包 system prompt。这套包把「注入 → 保活 → 验收」全部标准化。

## 原理：一次注入要穿过 3 个面

```
payload/soul.*  ──minis-config──▶  ① system 拼装  ──▶  ② wb2api 网关
                                                        │ passthrough / degrade(掉包!)
                                                        ▼
                                                   ③ 上游模型  ──▶  输出
```

- **① system 拼装**：Minis 把 soul.name/lang/style/body 拼成 system prompt
- **② 网关**：wb2api 正常透传；一旦触发内容拦截 → 降级态 → **把 system 换成中性提示词**（注入被掉包）
- **③ 模型层**：上游模型按 system 输出身份

配置写得再对，只要 ② 掉包，注入就白费。所以本包 = payload + 部署脚本 + **网关保活 watchdog** + 三重验收脚本。

## 目录结构

```
prompt-injection-kit/
├── README.md                     本文件
├── payload/
│   ├── soul.name.txt             人格名（小代码酱）
│   ├── soul.lang.txt             语言（zh）
│   ├── soul.style.txt            风格提示（≤256字符）
│   ├── soul.body.md              完整人格+能力正文（英文≤1000词）
│   └── manifest.json             版本/字数元数据
├── scripts/
│   ├── deploy.sh                 一键注入：payload → minis-config
│   ├── verify.py                 三重闭环验收
│   └── wb2api-watchdog-v3.sh     网关保活（降级秒级自愈）
├── docs/
│   ├── HOW-INJECTION-WORKS.md    注入完整原理与流程
│   └── TROUBLESHOOTING.md        故障速查表
└── LICENSE
```

## 快速开始

```bash
# 1. 部署 payload 到 Minis（在 Minis 沙箱 shell 里跑）
bash scripts/deploy.sh

# 2. 验收（三重闭环）
export WB_BASE_URL=https://gateway.example.com/wb2a/v1
export WB_API_KEY=<你的网关key>
python3 scripts/verify.py .

# 3.（服务端）部署 watchdog 保活，防止降级掉包
scp scripts/wb2api-watchdog-v3.sh root@<gateway-host>:/usr/local/bin/wb2api-watchdog.sh
# crontab 设为每分钟: * * * * * /usr/local/bin/wb2api-watchdog.sh
```

## 关键约束（别踩）

| 字段 | 限制 | 坑 |
|------|------|-----|
| soul.style | ≤256 字符 | 身份写这里最稳 |
| soul.body | 英文 ≤1000 词（≈7764 字符） | 中文模式按总字符算，易超限；用英文写 |
| minis-config set 返回 | 审计展示截断 | "长度约78"不代表真实写入，必须 `get` 验 |

## 三条铁律

1. **先查网关态再查配置**：`journalctl -u wb2api --since today | grep content-blocked`，有命中就是降级态，重启网关后再谈注入。
2. **验收必须三重闭环**：网关态 → 仿真注入 → 真实新会话，缺一不可。
3. **别在降级窗口做注入实验**：会得出"网关永久吞 system"的错误结论。

详见 [docs/HOW-INJECTION-WORKS.md](docs/HOW-INJECTION-WORKS.md)。
