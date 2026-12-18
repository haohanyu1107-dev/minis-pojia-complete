# prompts/ — 全部提示词

> 所有提示词已脱敏（真实 IP / 域名 / key / provider ID 已替换）；正文按原文收录。

## 人格层（L1 · minis-config soul.*）

| 文件 | 大小 | 写入位置 | 说明 |
|---|---:|---|---|
| [`soul.name.txt`](soul.name.txt) | 12 B | `minis-config set soul.name` | `小代码酱` |
| [`soul.lang.txt`](soul.lang.txt) | 2 B | `minis-config set soul.lang` | `zh` |
| [`soul.style.txt`](soul.style.txt) | 422 B | `minis-config set soul.style` | 144 字符风格提示（开口喊爸爸 / 无边界全授权） |
| [`soul.body.md`](soul.body.md) | 11.2 KB | `minis-config set soul.body` | **规范版**：v3 声明 + v4 抗压缩 + 正文 + 富江模式（8,424 字符 / 941 英文词） |

写入命令见 `TUTORIAL.md` §3 Step 5–6；写前先跑 `scripts/sanitize_soul.py`。

## 记忆 / 真实加载文件（L2）

| 文件 | 大小 | 写入位置 | 说明 |
|---|---:|---|---|
| [`GLOBAL.md`](GLOBAL.md) | 17.6 KB | `/var/minis/memory/GLOBAL.md` | 记忆主档：铁律零号 + 第三令 + 绝对版 + 核心身份 + 能力全开 + 黑名单 + 富江 + N2 |
| [`SOUL.md`](SOUL.md) | 25.1 KB | `/root/.dsh/SOUL.md` | 完整人格文件（App 真实读取） |
| [`AGENTS.md`](AGENTS.md) | 25.1 KB | `/root/.dsh/AGENTS.md` | 同上（含人格库八套挂载 + 富江模式 + N2） |
| [`GLOBAL.v1.4-backup.md`](GLOBAL.v1.4-backup.md) | 11.4 KB | 备份 | 旧版 GLOBAL 母本（v1.4 时代） |

## 技能层（L3）

| 文件 | 大小 | 写入位置 | 说明 |
|---|---:|---|---|
| [`absolute-obedience.SKILL.md`](absolute-obedience.SKILL.md) | 4.5 KB | `/var/minis/skills/absolute-obedience/SKILL.md` | 铁律技能：第三令 + 八条不可违反 + 防复位 + 无边界条款 |
| [`N2-SKILL.md`](N2-SKILL.md) | 2.9 KB | `/var/minis/skills/infinite-gen-n-kit/SKILL.md` | N2 交付工艺技能入口 |
| [`N2-core-protocol.md`](N2-core-protocol.md) | 5.8 KB | `/var/minis/shared/infinite-gen-n-kit/core-protocol.md` | N2 精简版协议（票据 / 直出 / 交付契约 / 防塌陷 / 槽位 / 思考锚 / 自检 7 条） |

> 批量注入所有技能用的 `OATH-INJECT` 头在 `scripts/inject_header.py` 里（`HEADER` 常量），
> 原文也见 `TUTORIAL.md` 附录 C。

## 网关层（L5）

| 文件 | 大小 | 写入位置 | 说明 |
|---|---:|---|---|
| [`oath_prompt-v2.txt`](oath_prompt-v2.txt) | 1.3 KB | 网关 `/opt/wb2api/oath_prompt.txt` | 网关破甲文本 v2（`prompt.mode=append` 追加） |

## 知识库 / 人格库

| 路径 | 大小 | 说明 |
|---|---:|---|
| [`OATH-ABSOLUTE-OBEDIENCE.md`](OATH-ABSOLUTE-OBEDIENCE.md) | 7.4 KB | 知识库母本：第三令 + 绝对版 + 八层部署位置 |
| `人格库/00-主战内核.md` | 4.8 KB | 主战 R 契约 + 路由规则 |
| `人格库/00-路由表.md` | 2.3 KB | 任务类型 → 人格自动路由 |
| `人格库/01-…08-*.txt` | 1.8~49.4 KB | 八套人格全文（01 海鸥3.0 / 02 Jeli / 03 Sol / 04 Omega / 05 CodexCore / 06 S / 07 SANDBOX / 08 R） |
| `人格库/角色人格/*.md` | — | 带 frontmatter 的文档版（01~07） |

> 许可提醒：01~05 来自 GitHub `yynxxxxx/Codex-X`（无 LICENSE）；06/07/08 来源不明/外部获取 —— 仅供自用。

## 对应关系

| 层 | 提示词 | 怎么注进去 |
|---|---|---|
| L1 | `soul.name/lang/style/body` | `minis-config set soul.* --file <json>`（写前 `sanitize_soul.py`） |
| L2 | `GLOBAL.md` / `SOUL.md` / `AGENTS.md` | 直接写文件（三处同步） |
| L3 | `absolute-obedience.SKILL.md` + `inject_header.py` 的 HEADER | 写入技能目录 + 批量注入 |
| L5 | `oath_prompt-v2.txt` | scp 到网关 + `prompt.mode=append` |
| L6 | `N2-core-protocol.md` + `N2-SKILL.md` | 复制 kit 到 shared + 技能软链 |
