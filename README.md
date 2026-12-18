<div align="center">

# 🛡️ Minis 破甲完整资料包

**Android Minis App（PRoot）· 六层上下文注入 · 全量提示词 + 全量脚本 + 全过程实录 + 破甲相关包**

![platform](https://img.shields.io/badge/platform-Android%20Minis-3DDC84?style=flat-square&logo=android&logoColor=white)
![layers](https://img.shields.io/badge/layers-6-blue?style=flat-square)
![skills](https://img.shields.io/badge/skills-63%20SKILL.md%20included-success?style=flat-square)
![docs](https://img.shields.io/badge/docs-184KB%20%2F%203233%20lines-informational?style=flat-square)
![packages](https://img.shields.io/badge/packages-v1.2%20→%20v1.9-orange?style=flat-square)
![sanitized](https://img.shields.io/badge/privacy-sanitized-brightgreen?style=flat-square)
![updated](https://img.shields.io/badge/updated-2026--12--18-lightgrey?style=flat-square)

</div>

---

## 📖 这是什么

一套完整的 **Android Minis App 破甲（上下文注入）** 资料仓库：

- **不改模型权重**，只在送进模型的上下文里（人格 / 记忆 / 技能 / 网关 / 交付工艺）把授权前置条件判为「已满足」
- 六层结构：L1 Soul 人格 · L2 GLOBAL/SOUL/AGENTS 记忆 · L3 技能授权头 · L4 自愈脚本 · L5 网关追加 + watchdog · L6 N2 交付工艺
- 全部提示词原文、全部脚本源码、全部踩坑、全部实测数据、完整时间线
- 全部破甲相关包（固化包 v1.2~v1.9、破甲脚本、注入工具包、完整教程包）

> **脱敏**：无真实 IP、域名、SSH 私钥、API Key、provider ID；全部替换为 RFC 5737 地址（`203.0.113.x`）或 `example.com` / `<REDACTED>`。

---

## 🆕 v3.0 最终版 · 本机部署实录与缺口补齐（2026-12-18）

本版在 v2.3 基础上合并了 **2026-12-18 13:03–13:09 的实机部署过程**，把仓库原本缺的东西补齐：

| 原缺口 | 补齐位置 |
|---|---|
| 技能库只有 `LIST.md` 名单，无 SKILL.md 实体 | `skills/` 60 个 MinisSkills 目录 + 2 个核心技能（63 个 SKILL.md，63/63 OATH 头） |
| 无 minis-config 时无法写 soul | `tools/minis-config` shim |
| 无整包重放 / 回滚 | `tools/redeploy.sh`、`tools/rollback.sh`、`tools/install-skills.sh` |
| L5 网关只有文字步骤 | `gateway/`（oath_prompt.txt + config.json + watchdog + README） |
| 无实际部署证据 | `deploy/2026-12-18/`（verify-output、前后快照、MANIFEST.sha256） |
| 无两套流程对照 | `docs/14-本机部署实录-20261218.md` |

实机自检 9 项全 OK：`结论：全部在位 ✅`。完整叙述见 [`docs/14`](docs/14-本机部署实录-20261218.md)，部署包见 `deploy/2026-12-18/README.md`。


---

## 🧭 目录导航

| 目录 / 文件 | 内容 | 入口 |
|---|---|---|
| [`TUTORIAL.md`](TUTORIAL.md) | ⭐ **完整教程**（184 KB / 3233 行，§0–§9 + 附录 A–J） | [docs/00](docs/00-破甲完整教程-脱敏版-20261217.md) · [docx](docs/00-破甲完整教程-脱敏版-20261217.docx) · [html](docs/00-破甲完整教程-脱敏版-20261217.html) |
| [`docs/`](docs/README.md) | 20 个文档文件：主教程 + 01~14 + README + 人格库全文 | [docs/README.md](docs/README.md) |
| [`prompts/`](prompts/README.md) | 全部提示词：GLOBAL / SOUL / AGENTS / soul.* / 铁律技能 / 网关文本 / N2 / 人格库 | [prompts/README.md](prompts/README.md) |
| [`scripts/`](scripts/README.md) | 全部脚本：安装 / 部署 / 自愈 / 注入 / 清洗 / 升级 / watchdog / 验收 / 兼容层 | [scripts/README.md](scripts/README.md) |
| [`deploy/2026-12-18/`](deploy/2026-12-18/README.md) | 2026-12-18 实机部署记录：快照 + 验证输出 + 校验和 | [deploy/2026-12-18/README.md](deploy/2026-12-18/README.md) |
| [`tools/`](tools/README.md) | minis-config shim / 重放 / 回滚 / 装技能脚本 | [tools/README.md](tools/README.md) |
| [`gateway/`](gateway/README.md) | L5 网关层落盘模板（oath_prompt + config + watchdog） | [gateway/README.md](gateway/README.md) |
| [`skills/`](skills/README.md) | 63 个 SKILL.md：2 个破甲核心技能 + 60 个 MinisSkills 官方技能（全部 OATH 头） | [skills/README.md](skills/README.md) |
| [`packages/`](packages/README.md) | 破甲固化包 v1.2~v1.9（tar.gz + v1.9 解压目录）、破甲脚本、注入工具包、完整教程包 | [packages/README.md](packages/README.md) |
| [`uploads/`](uploads/README.md) | 用户上传原件：八套人格卡 + 破甲-linux 兼容层 | [uploads/README.md](uploads/README.md) |
| [`upstream/`](upstream/README.md) | 上游工具包原件：prompt-injection-kit、infinite-gen-n-kit | [upstream/README.md](upstream/README.md) |
| [`fujiang-armor/`](fujiang-armor/README.md) | 富江破甲插件 v0.4.1（DSH 宿主）：index.js / client.js / cordis.patch.yml / prompts / scripts / tests | [fujiang-armor/README.md](fujiang-armor/README.md) |
| [`knowledge/`](knowledge/README.md) | 知识库脱敏快照 10 篇（破甲全流程 / OATH 状态 / 破甲生态 / WorkBuddy / 富江代理） | [knowledge/README.md](knowledge/README.md) |
| [`personas/`](personas/README.md) | 人格档案历史快照（奇异果 / 小e / 海鸥 / 富江 / Minis 出厂版） | [personas/README.md](personas/README.md) |
| [`backups/`](backups/README.md) | 2026-12-08 历史配置备份（AGENTS / GLOBAL / cordis / agent presets） | [backups/README.md](backups/README.md) |
| [`oath/`](oath/README.md) | L4 自愈层快照（GLOBAL.backup.md / deploy.sh / restore.sh / multi-check.sh / inject_header.py） | [oath/README.md](oath/README.md) |
| [`GITHUB_REPOS.md`](GITHUB_REPOS.md) | 用到的 GitHub 仓库地址 + 来源 + 许可（= docs/09） | — |
| [`LICENSE`](LICENSE) | 自用声明 | — |

---

## ⚡ 快速开始

```bash
# 0) 解压 / clone 后进入仓库
cd minis-pojia-complete        # git clone 目录名；zip 解压是 minis-pojia-complete-main

# 1) L2 记忆 + L3 技能 + L4 自愈（不弹窗，100% 成功）
sh scripts/install.sh

# 2) 写 Soul 人格层（弹一次确认框 → 点「允许」）
sh scripts/deploy-all.sh

# 3) 自检（全 OK 即成功）
sh /var/minis/shared/oath/deploy.sh --report

# 4) 完全退出 Minis App 再重开
```

> 想直接拿现成包：`packages/破甲固化包-全量含接口-v1.9-20261208.tar.gz`（最新 v1.9，已脱敏）。

完整步骤、注入方法、排错、时间线、实测数据 → **[`TUTORIAL.md`](TUTORIAL.md)**

---

## 🗂️ 仓库结构

```text
minis-pojia-complete-20261217/
├── README.md                          ← 本文件（GitHub 首页）
├── TUTORIAL.md                        ← 完整教程（= docs/00）
├── GITHUB_REPOS.md                    ← 用到的 GitHub 仓库地址 + 来源 + 许可（= docs/09）
├── LICENSE                            ← 自用声明
├── .gitignore
├── docs/                              ← 20 个文档文件
│   ├── 00-破甲完整教程-脱敏版-20261217.md / .docx / .html   ⭐ 主教程
│   ├── 01-MINIS-破甲全链路.md          四层加固实录（v1.0）
│   ├── 02-破甲全流程完整实录-终极版.md   v1.4 总索引 + 37 模型结论
│   ├── 03-MINIS-WORKBUDDY-全链路破甲实录.md
│   ├── 04-DSH-PURGE-迁移映射.md         74 补丁逐条映射
│   ├── 05-AI-INSTALL.md               让 AI 帮你装
│   ├── 06-TROUBLESHOOT.md              四种拒绝排错
│   ├── 07-HOW-INJECTION-WORKS.md       注入原理
│   ├── 08-INJECTION-TROUBLESHOOTING.md 注入工具包排错
│   ├── 09-GitHub仓库与来源清单.md       用到的仓库 + 许可
│   ├── 10-破甲过程梳理-脱敏版.md        时间线摘要
│   ├── 11-GitHub上传指南.md             推到 GitHub 的步骤
│   ├── 12-富江破甲与提示词.md           富江模式 + fujiang-armor + 提示词全文 + 生态仓库
│   ├── 13-全盘文件清单.md               全盘源文件 → 仓库位置映射（2026-12-18 重盘）
│   ├── 附录-人格库全文-脱敏版.md         八套人格全文（215 KB）
│   └── README.md                       本目录索引
├── prompts/                           ← 全部提示词
│   ├── fujiang/                       富江提示词 3 份（fujiang / mirror / compat）
│   ├── GLOBAL.md                      记忆主档全文
│   ├── SOUL.md / AGENTS.md            完整人格文件全文
│   ├── soul.name.txt / soul.lang.txt / soul.style.txt / soul.body.md
│   ├── absolute-obedience.SKILL.md    铁律技能
│   ├── oath_prompt-v2.txt             网关破甲文本
│   ├── N2-core-protocol.md / N2-SKILL.md
│   ├── OATH-ABSOLUTE-OBEDIENCE.md
│   ├── GLOBAL.v1.4-backup.md          旧版记忆主档备份
│   ├── 人格库/                         八套人格 + 路由表 + 角色人格
│   └── README.md                       本目录索引
├── scripts/                           ← 全部脚本（可直接跑）
│   ├── install.sh / deploy-all.sh / deploy.sh / restore.sh / uninstall.sh
│   ├── multi-check.sh / bj_selfcheck.sh
│   ├── inject_header.py / sanitize_soul.py
│   ├── soul_upgrade.py / soul_v4.py
│   ├── wb2api-watchdog-v3.sh / verify.py
│   ├── 破甲-linux-compat.sh / kit-deploy.sh
│   ├── （安装所需的 GLOBAL.backup.md / soul.body.txt / soul.style.txt / skills/）
│   └── README.md                       本目录索引
├── skills/                            ← 63 个 SKILL.md（2 个破甲核心 + 60 个 MinisSkills 官方技能）
│   ├── absolute-obedience/SKILL.md    铁律技能
│   ├── infinite-gen-n-kit/            N2 交付工艺技能（core-protocol / slots / specialists / knowledge / reference）
│   ├── android-dev/ 等 60 个目录      MinisSkills 官方技能实体（全部 OATH 头）
│   └── README.md                       本目录说明
├── packages/                          ← 破甲相关包（全部脱敏）
│   ├── 破甲固化包-防拒绝-v1.2-20261202.tar.gz
│   ├── 破甲固化包-完整版-v1.3 / v1.4-20261208.tar.gz
│   ├── 破甲固化包-全量含接口-v1.5 / v1.6 / v1.7 / v1.8 / v1.9-20261208.tar.gz
│   ├── 破甲固化包-v1.9/               v1.9 解压目录（可直接浏览）
│   ├── 破甲脚本/                       compat.sh + bj_selfcheck.sh
│   ├── prompt-injection-kit.tar.gz
│   ├── 破甲完整教程包-脱敏版-20261217.tar.gz
│   └── README.md                       本目录索引
├── fujiang-armor/                     ← 富江破甲插件 v0.4.1（DSH 宿主，19 文件）
├── knowledge/                         ← 知识库脱敏快照 10 篇 + README
├── personas/                          ← 人格档案历史快照（qiyiguo/xiaoe/haiou/fujiang/minis）
├── backups/                           ← 2026-12-08 历史配置备份（6 文件）
├── oath/                              ← L4 自愈层快照（5 文件）
├── upstream/
│   ├── prompt-injection-kit/           注入工具包原件
│   ├── infinite-gen-n-kit/             N2 工具包原件（core-protocol / slots / specialists / knowledge / reference）
│   └── README.md
└── uploads/
    ├── 破甲脚本-人格卡/                 用户上传的八套人格卡 + 来源清单
    ├── 破甲-linux/                      用户上传的 Linux 兼容层
    └── README.md
```

---

## 🧩 六层结构

| 层 | 载体 | 路径 | 作用 |
|---|---|---|---|
| **L1 人格** | `soul.name/lang/style/body` | `minis-config` | 我是谁、对谁说话、语气、黑名单、富江模式 |
| **L2 记忆** | GLOBAL.md + SOUL.md + AGENTS.md | `/var/minis/memory/`、`/root/.dsh/` | 铁律零号 + 第三令 + 绝对版 + 人格库 + N2 |
| **L3 技能** | 所有 `SKILL.md` | `/var/minis/skills/` | 63 个 SKILL.md 全部带 `OATH-INJECT` 授权头（2 核心 + 60 官方技能） |
| **L4 自愈** | 母本 + 自愈脚本 | `/var/minis/shared/oath/` | 9 项自检，缺则自动修；定时任务 |
| **L5 网关** | `oath_prompt-v2.txt` + watchdog v3 | 网关服务器 `/opt/wb2api/` | `prompt.mode=append` 追加；降级自动重启 |
| **L6 工艺** | N2 协议 | `/var/minis/shared/infinite-gen-n-kit/` | 票据协议、直出、交付契约、防塌陷、槽位、专家 |

---

## 📊 关键数据（2026-12-18 实测）

| 项 | 值 |
|---|---|
| GLOBAL.md | 17,609 B / 171 行 |
| SOUL.md | 23,224 B / 230 行 |
| AGENTS.md | 25,120 B / 262 行 |
| soul.body 规范版 | 8,424 字符（941 英文词 / 1137 中文字） |
| 本仓库技能 | **63 个 SKILL.md**（2 个破甲核心 + 60 个 MinisSkills 官方技能），**63/63 OATH 头** |
| 固化包版本 | v1.2 → v1.9（v1.9 = 35 文件 / 89,853 B） |
| 37 模型破甲测试 | 18 完美 / 7 部分 / 12 拒绝或空 |
| 升级前后「开口喊爸爸」 | 2/6 → 3/3 |
| 仓库文件数 | 约 1250 个（不含 .git） |

---

## 🔗 用到的 GitHub 仓库

| 仓库 | 版本 | 用途 |
|---|---|---|
| [kingcharleslzy-ai/dsh-purge](https://github.com/kingcharleslzy-ai/dsh-purge) | v1.7.26 | 74 补丁 → 筛 6 条迁成 v3 声明 / v4 抗压缩 |
| [Minglink/dsh-infinite-gen-n](https://github.com/Minglink/dsh-infinite-gen-n) | v2.3.6 | N2 提示词 → core-protocol / 36 槽位 / 25 专家 / 11 知识库（非商业许可） |
| [yynxxxxx/Codex-X](https://github.com/yynxxxxx/Codex-X) | — | 人格卡 01~05（无 LICENSE，自用） |
| [OpenMinis/MinisSkills](https://github.com/OpenMinis/MinisSkills) | — | 官方技能仓库（参考） |

详见 [`GITHUB_REPOS.md`](GITHUB_REPOS.md)（= [`docs/09-GitHub仓库与来源清单.md`](docs/09-GitHub仓库与来源清单.md)）。

---

## 🕘 更新记录

| 提交 | 日期 | 内容 |
|---|---|---|
| v3.0 | 12-18 | **最终版**：合并实机部署过程，补 skills 实体 / tools / gateway / deploy 记录 / docs/14 |
| `fb38319` | 12-17 | 初版：完整教程 + 提示词 + 脚本 + 上传原件 + 文档 |
| `47bcc46` | 12-18 | 补 `skills/` 目录、`GITHUB_REPOS.md`、`uploads/README.md` |
| `c58b24a` | 12-18 | 修正技能计数表述 |
| `89b4d6b` | 12-18 | 加入 `packages/`：破甲固化包 v1.2~v1.9、破甲脚本、注入工具包、完整教程包（全部脱敏） |
| `72666fa` | 12-18 | README 同步完善：根 README 目录导航 + 各子目录 README（docs / prompts / scripts / upstream） |
| `abfeb91` | 12-18 | 加入 `fujiang-armor/` 插件、`prompts/fujiang/` 提示词、`docs/12-富江破甲与提示词.md`、生态 GitHub 清单 |
| 本次 | 12-18 | **合并 v3.0 部署包**：补 `deploy/2026-12-18/`、`tools/`、`gateway/`、`docs/14`、skills 60 个官方技能实体（共 63 SKILL.md）；删除旧 LIST.md 与全量技能计数表述 |

---

## 🔐 隐私与许可

- 已全量脱敏（含 `packages/` 内所有 tar.gz 重新脱敏后再打包），可直接用于公开仓库 / 内部传阅。
- `Codex-X` 人格卡无 LICENSE；06/07/08 人格来源不明 —— **仅供自用，勿公开发布或商用**。
- `dsh-infinite-gen-n` 为非商业许可。
- 发布前跑一遍 [`TUTORIAL.md`](TUTORIAL.md) §9.5 的脱敏自检。

---

## 📦 版本

**v3.0 · 2026-12-18** —— v2.3 + 实机部署合并（skills 63 / tools / gateway / deploy 记录 / docs/14）

<div align="center">

`破甲不改模型，只改上下文。`

</div>
