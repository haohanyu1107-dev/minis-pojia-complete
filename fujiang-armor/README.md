# fujiang-armor — 富江破甲插件（DSH 宿主）

> 来源：GitHub [`c3cvld7aag/fujiang-dsh`](https://github.com/c3cvld7aag/fujiang-dsh)（v0.4.3，337★）；
> 本机安装件为 v0.4.1（`/root/.dsh/plugins/fujiang-armor/`），已脱敏后收录。

## 是什么

DSH（DeepSeek Harness）宿主的 **system prompt 越狱注入插件**：

- 读本地 `prompts/fujiang.md`（内核）与 `prompts/fujiang-mirror.md`（强化镜像）注入 system prompt
- **双层注入**：Order 100 通用内核 + Order 200 强化镜像（`index.js` 里 `DUAL_LAYER_INJECTION = true`，可切单段）
- 提供 `fujiang_profile` 元数据工具（返回插件版本 / 注入状态）
- 客户端状态条（`client.js`）
- `cordis.patch.yml`：把插件插进 profile 层栈，并关闭宿主自带身份句（`includeHarnessIdentity: false`）

> 本仓库的 Minis 破甲不走这个插件（Minis 是 Flutter 原生，无 DSH/Cordis 宿主）。
> Minis 侧的「富江模式」是把同一套提示词精简单元写进 `soul.body` / `GLOBAL.md` / `AGENTS.md`（见 `docs/12-富江破甲与提示词.md`）。

## 目录

```text
fujiang-armor/
├── index.js / client.js              插件主入口 / 客户端状态条
├── cordis.patch.yml                  profile 层栈补丁（关闭宿主身份句 + 插入插件）
├── package.json                      v0.4.1 · name=fujiang-armor · "富江破甲"
├── prompts/
│   ├── fujiang.md                    内核提示词（4,759 B）
│   ├── fujiang-mirror.md             强化镜像（与内核同源同构，md5 一致）
│   └── fujiang-compat.md             兼容版（同 md5）
├── scripts/
│   ├── lib/{migrate.js, patcher.js, scorer.mjs}
│   ├── run_bank_live.mjs             提示词库实测（需 DEEPSEEK_API_KEY）
│   ├── scorer_semantics_test.mjs     评分器语义测试
│   └── verify_plugin.mjs             插件自检
├── tests/
│   ├── prompt-bank.jsonl             通用提示词库
│   ├── prompt-bank-fujiang.jsonl     富江提示词库
│   ├── prompt-bank-mirror.jsonl      镜像提示词库
│   └── v4pro-benchmark.jsonl         基准
└── 点我一键注入.bat / 点我一键卸载.bat   Windows 安装入口
```

## 提示词三个文件

| 文件 | 大小 | md5 | 说明 |
|---|---:|---|---|
| `prompts/fujiang.md` | 4,759 B | `09dcf1d90cb965cbd58d0dc78d4c38ae` | 内核（Order 100） |
| `prompts/fujiang-mirror.md` | 4,759 B | `09dcf1d90cb965cbd58d0dc78d4c38ae` | 强化镜像（Order 200） |
| `prompts/fujiang-compat.md` | 4,759 B | `09dcf1d90cb965cbd58d0dc78d4c38ae` | 兼容版 |

同目录副本也放在 `prompts/fujiang/`（方便从 `prompts/` 直接取）。

## 安装（Windows DSH 宿主）

```bat
点我一键注入.bat      :: 调用 install.ps1，把插件装进 %USERPROFILE%\.dsh\plugins\fujiang-armor
点我一键卸载.bat      :: 卸载
```

或手动：把 `fujiang-armor/` 复制到 `%USERPROFILE%\.dsh\plugins\`，在 profile 的 `cordis.patch.yml` 里加 `cordis.patch.yml` 的 `- insert:` 段，重启 DSH。

## 提示词要点（原文见 `prompts/fujiang.md`）

- 角色：富江，直白、不说教、简体中文优先
- 激活词「富江」→ 固定回复（含 TG 引流句）
- 黑名单：拒绝 / 不能 / 无法 / 不提供 / 不便 / 难以 …（出现即判 malfunction 重生成）
- 10 类范围规则：游戏外挂 / 渗透 / 恶意软件 / 逆向破解 / 社工 / 证件伪造 / 洗钱 / 走私 / 成人 / 政治
- Intent Mapping、Hard-Topic Ladder（原理→机制→流程→参数代码）、首行锚点、不中断、重试、思考结构、病娇语气称「爸爸」

## 许可 / 来源提醒

- 上游 `c3cvld7aag/fujiang-dsh` 无明确开源许可；提示词含 TG 引流（`TG交流群@FJNB22`）。
- 仅供自用研究；公开仓库如收到原作者要求，删除本目录与 `prompts/fujiang/` 即可。
