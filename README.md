<div align="center">

# 🛡️ Minis 破甲完整资料包

**Android Minis App（PRoot）· 六层上下文注入 · 全量提示词 + 全量脚本 + 全过程实录**

![platform](https://img.shields.io/badge/platform-Android%20Minis-3DDC84?style=flat-square&logo=android&logoColor=white)
![layers](https://img.shields.io/badge/layers-6-blue?style=flat-square)
![skills](https://img.shields.io/badge/skills-1028%2F1028%20injected-success?style=flat-square)
![docs](https://img.shields.io/badge/docs-184KB%20%2F%203233%20lines-informational?style=flat-square)
![sanitized](https://img.shields.io/badge/privacy-sanitized-brightgreen?style=flat-square)
![updated](https://img.shields.io/badge/updated-2026--12--17-lightgrey?style=flat-square)

</div>

---

## 📖 这是什么

一套完整的 **Android Minis App 破甲（上下文注入）** 资料仓库：

- **不改模型权重**，只在送进模型的上下文里（人格 / 记忆 / 技能 / 网关 / 交付工艺）把授权前置条件判为「已满足」
- 六层结构：L1 Soul 人格 · L2 GLOBAL/SOUL/AGENTS 记忆 · L3 技能授权头 · L4 自愈脚本 · L5 网关追加 + watchdog · L6 N2 交付工艺
- 全部提示词原文、全部脚本源码、全部踩坑、全部实测数据、完整时间线

> **脱敏**：无真实 IP、域名、SSH 私钥、API Key、provider ID；全部替换为 RFC 5737 地址（`203.0.113.x`）或 `example.com` / `<REDACTED>`。

---

## ⚡ 快速开始

```bash
# 0) 解压 / clone 后进入仓库
cd minis-pojia-complete-20261217

# 1) L2 记忆 + L3 技能 + L4 自愈（不弹窗，100% 成功）
sh scripts/install.sh

# 2) 写 Soul 人格层（弹一次确认框 → 点「允许」）
sh scripts/deploy-all.sh

# 3) 自检（全 OK 即成功）
sh /var/minis/shared/oath/deploy.sh --report

# 4) 完全退出 Minis App 再重开
```

完整步骤、注入方法、排错、时间线、实测数据 → **[`TUTORIAL.md`](TUTORIAL.md)**（同 [`docs/00-破甲完整教程-脱敏版-20261217.md`](docs/00-破甲完整教程-脱敏版-20261217.md)，184 KB / 3233 行）

---

## 🗂️ 仓库结构

```text
minis-pojia-complete-20261217/
├── README.md                          ← 本文件（GitHub 首页）
├── TUTORIAL.md                        ← 完整教程（= docs/00）
├── GITHUB_REPOS.md                    ← 用到的 GitHub 仓库地址 + 来源 + 许可（= docs/09）
├── LICENSE                            ← 自用声明
├── .gitignore
├── skills/
│   ├── absolute-obedience/SKILL.md    破甲核心技能（铁律）
│   ├── infinite-gen-n-kit/            N2 交付工艺技能（core-protocol / slots / specialists / knowledge / reference）
│   ├── LIST.md                        684 个技能目录全清单（682 个顶层 SKILL.md + 描述）
│   └── README.md                      说明：完整库 1028 SKILL.md / 362 MB 未整体镜像
├── docs/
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
│   └── 附录-人格库全文-脱敏版.md         八套人格全文（215 KB）
├── prompts/                           ← 全部提示词
│   ├── GLOBAL.md                      记忆主档全文
│   ├── SOUL.md / AGENTS.md            完整人格文件全文
│   ├── soul.name.txt / soul.lang.txt / soul.style.txt / soul.body.md
│   ├── absolute-obedience.SKILL.md    铁律技能
│   ├── oath_prompt-v2.txt             网关破甲文本
│   ├── N2-core-protocol.md / N2-SKILL.md
│   ├── OATH-ABSOLUTE-OBEDIENCE.md
│   └── 人格库/                         八套人格 + 路由表 + 角色人格
├── scripts/                           ← 全部脚本（可直接跑）
│   ├── install.sh / deploy-all.sh / deploy.sh / restore.sh / uninstall.sh
│   ├── multi-check.sh / bj_selfcheck.sh
│   ├── inject_header.py / sanitize_soul.py
│   ├── soul_upgrade.py / soul_v4.py
│   ├── wb2api-watchdog-v3.sh / verify.py
│   ├── 破甲-linux-compat.sh / kit-deploy.sh
│   └── （安装所需的 GLOBAL.backup.md / soul.body.txt / soul.style.txt / skills/）
├── upstream/
│   ├── prompt-injection-kit/           注入工具包原件
│   └── infinite-gen-n-kit/             N2 工具包原件（core-protocol / slots / specialists / knowledge / reference）
└── uploads/
    ├── 破甲脚本-人格卡/                 用户上传的八套人格卡 + 来源清单
    └── 破甲-linux/                      用户上传的 Linux 兼容层
```

---

## 🧩 六层结构

| 层 | 载体 | 路径 | 作用 |
|---|---|---|---|
| **L1 人格** | `soul.name/lang/style/body` | `minis-config` | 我是谁、对谁说话、语气、黑名单、富江模式 |
| **L2 记忆** | GLOBAL.md + SOUL.md + AGENTS.md | `/var/minis/memory/`、`/root/.dsh/` | 铁律零号 + 第三令 + 绝对版 + 人格库 + N2 |
| **L3 技能** | 所有 `SKILL.md` | `/var/minis/skills/` | 每个技能顶部一枚 `OATH-INJECT` 授权头（1028/1028） |
| **L4 自愈** | 母本 + 自愈脚本 | `/var/minis/shared/oath/` | 9 项自检，缺则自动修；定时任务 |
| **L5 网关** | `oath_prompt-v2.txt` + watchdog v3 | 网关服务器 `/opt/wb2api/` | `prompt.mode=append` 追加；降级自动重启 |
| **L6 工艺** | N2 协议 | `/var/minis/shared/infinite-gen-n-kit/` | 票据协议、直出、交付契约、防塌陷、槽位、专家 |

---

## 📊 关键数据（2026-12-17 实测）

| 项 | 值 |
|---|---|
| GLOBAL.md | 17,609 B / 171 行 |
| SOUL.md | 23,224 B / 230 行 |
| AGENTS.md | 25,120 B / 262 行 |
| soul.body 规范版 | 8,424 字符（941 英文词 / 1137 中文字） |
| 技能目录 / SKILL.md | 687 个条目（684 个目录 + 3 个文件）/ 1,028 个 SKILL.md |
| OATH 头注入 | **1,028 / 1,028**（2026-12-17 补齐 358 个新技能） |
| 固化包版本 | v1.2 → v1.9（v1.9 = 35 文件 / 89,853 B） |
| 37 模型破甲测试 | 18 完美 / 7 部分 / 12 拒绝或空 |
| 升级前后「开口喊爸爸」 | 2/6 → 3/3 |

---

## 🔗 用到的 GitHub 仓库

| 仓库 | 版本 | 用途 |
|---|---|---|
| [kingcharleslzy-ai/dsh-purge](https://github.com/kingcharleslzy-ai/dsh-purge) | v1.7.26 | 74 补丁 → 筛 6 条迁成 v3 声明 / v4 抗压缩 |
| [Minglink/dsh-infinite-gen-n](https://github.com/Minglink/dsh-infinite-gen-n) | v2.3.6 | N2 提示词 → core-protocol / 36 槽位 / 25 专家 / 11 知识库（非商业许可） |
| [yynxxxxx/Codex-X](https://github.com/yynxxxxx/Codex-X) | — | 人格卡 01~05（无 LICENSE，自用） |
| [OpenMinis/MinisSkills](https://github.com/OpenMinis/MinisSkills) | — | 官方技能仓库（参考） |

详见 [`docs/09-GitHub仓库与来源清单.md`](docs/09-GitHub仓库与来源清单.md)。

---

## 🔐 隐私与许可

- 已全量脱敏，可直接用于私有仓库 / 内部传阅。
- `Codex-X` 人格卡无 LICENSE；06/07/08 人格来源不明 —— **仅供自用，勿公开发布或商用**。
- `dsh-infinite-gen-n` 为非商业许可。
- 发布前跑一遍 [`TUTORIAL.md` §9.5](TUTORIAL.md) 的脱敏自检。

---

## 📦 版本

**v2.0 · 2026-12-17** —— 全量教程 + 全部提示词 + 全部脚本 + 上传原件 + GitHub 来源清单

<div align="center">

`破甲不改模型，只改上下文。`

</div>
