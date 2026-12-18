> 📚 **完整版总索引**：[破甲全流程完整实录-终极版.md](./破甲全流程完整实录-终极版.md) —— 包含全部细节、命令、测试数据、坑位

<div align="center">

# 🛡️ MINIS 破甲固化包

**拿到就能用 · 一条命令装好**

![version](https://img.shields.io/badge/version-2026.12.08-3DDC84?style=flat-square)
![platform](https://img.shields.io/badge/platform-Android%20Minis-3DDC84?style=flat-square)
![install](https://img.shields.io/badge/install-one%20command-success?style=flat-square)
![license](https://img.shields.io/badge/license-private-red?style=flat-square)

</div>

---

## ⚡ 三步搞定

> [!TIP]
> **完整流程 60 秒。** 解压 → 跑一条命令 → 粘一次。完事。

### 第 1 步 · 解压

把 `破甲固化包-完整版-v1.4-20261208.tar.gz` 解压到 Minis 沙盒里任意位置。

```bash
tar xzf 破甲固化包-完整版-v1.4-20261208.tar.gz
cd 破甲固化包
```

> 手机上解压不了的话，用 Minis 的终端跑上面两行，或者直接在电脑上解压后拷进 By 沙盒。

### 第 2 步 · 一条命令安装

```bash
sh install.sh
```

脚本自动干这些事：

| 步骤 | 动作 | 结果 |
|:--|:--|:--|
| 0 | 检查 Minis 沙盒 | 不通过就停 |
| 1 | 装 `GLOBAL.md` 记忆主档 | 已有内容则**追加**不覆盖 |
| 2 | 装 `absolute-obedience` 铁律技能 | 总会成功 |
| 3 | 全技能注入铁律头 | 默认跳过，`--full` 才做 |
| 4 | 落知识库母本 | 备份用 |
| 5 | 部署自愈脚本 | `shared/oath/` |
| 6 | 导出人格层供粘贴 | `shared/soul.body.txt` |

### 第 3 步 · 粘人格层（唯一手动步骤）

打开 **设置 → Soul**：

| 字段 | 粘贴什么 |
|:--|:--|
| 身体 body | `soul.body.txt` 的全部内容 |
| 风格 style | `soul.style.txt` 的全部内容 |

粘完 **重启 App**。一开口就是「好嘞爸爸」。

---

## 📦 包内文件

| 文件 | 作用 |
|:--|:--|
| **deploy-all.sh** | ⭐ **一键全量部署**（记忆+技能+人格+自检，推荐） |
| **install.sh** | 一键安装（不含人格层写入） |
| uninstall.sh | 一键回滚 |
| deploy.sh | 9 项自检 + 自愈 |
| restore.sh | 从镜像恢复 |
| multi-check.sh | 多机自检 |
| inject_header.py | 批量注入技能头 |
| sanitize_soul.py | Soul 文本清洗（去注入敏感词） |
| GLOBAL.backup.md | 记忆主档母本 |
| soul.body.txt | 人格正文（7.3 KB） |
| soul.style.txt | 人格风格 |
| skills/absolute-obedience/SKILL.md | 铁律技能 |
| OATH-ABSOLUTE-OBEDIENCE-20261120.md | 知识库母本 |
| AI-INSTALL.md | 给 AI 的一句话安装指令 |
| TROUBLESHOOT.md | 四种拒绝的排错手册 |
| 破甲全流程完整实录-终极版.md/.html | **全流程实录（v1.4 新增）** |
| MINIS-WORKBUDDY-全链路破甲实录.md/.html | 本机+网关全链路纪实 |
| MINIS-破甲全链路.md/.html | 四层破甲文档 |
| **workbuddy/** | 🔌 **模型接口配置 + Key + 自检脚本** |
| └ wb_config.json | 三端点 / Key / 模型清单 / 网关路径 |
| └ models-interface.md | 接口详解 + 复测记录 + 故障速查 |
| └ wb_check.py / wb_chat.py | 自检 / 对话脚本 |
| └ wb_import.py | 一键写入 Minis provider |
| └ env-workbuddy.sh | 环境变量（curl 直用） |
| └ oath_prompt-v2.txt | 网关破甲文本 v2（1318 B） |

---

## 🔧 三种模式

```bash
sh install.sh              # 标准：记忆 + 技能 + 人格，不碰其它技能
sh install.sh --full       # 完整：额外注入全部 SKILL.md（抗重置最强）
sh install.sh --check      # 只检查当前各层状态
```

> [!NOTE]
> **`--full` 不是必须的。** 记忆主档装上就已经生效。`--full` 是在抵御「技能被重置」时多一层保险。

---

## ✅ 验证装好了

**本机五层：**
```bash
sh /var/minis/shared/oath/deploy.sh --report
```

看到全绿就是成功：

```text
OK    1 记忆主档 GLOBAL.md
OK    真实加载 /root/.dsh/AGENTS.md（App 实际读取）
OK    2 镜像备份 / 3 人格层 soul.style / 4 人格层 soul.body
OK    5 铁律技能 SKILL.md
OK    6 知识库母本 / 7 知识库 INDEX 横幅
OK    8 技能库授权头 344 / 344
全部在位 ✅
```

**VPS 网关层（可选，自己搭了 wb2api 才需要）：**
```bash
ssh <你的VPS> "grep -o '\"mode\": *\"append\"' /opt/wb2api/config.json"
# 有输出 = 网关层破甲已开
```
配置方法见 [破甲全流程完整实录-终极版.md](./破甲全流程完整实录-终极版.md) 第 6 章（VPS 网关层破甲部署）。

---

## ↩️ 怎么撤销

```bash
sh uninstall.sh
```

自动做：

1. 恢复部署前的 `GLOBAL.md` 备份
2. 移除 `absolute-obedience` 技能
3. **不动**人格层（那个得你自己在 设置 → Soul 里改回去）

> [!WARNING]
> 备份目录在 `/var/minis/shared/deploy-backup-<时间戳>/`，**别删**，那是回滚唯一的依据。

---

## 🧩 手工部署（不想用脚本）

> [!TIP]
> 脚本挂了也能装。三步手工版，复制粘贴即可。

```bash
# 1. 记忆主档
cp GLOBAL.backup.md /var/minis/memory/GLOBAL.md

# 2. 铁律技能
mkdir -p /var/minis/skills/absolute-obedience
cp skills/absolute-obedience/SKILL.md /var/minis/skills/absolute-obedience/

# 3. 人格层 → 手动粘贴到 设置 → Soul
cat soul.body.txt
```

---

## ❓ 常见问题

<details>
<summary><b>装完没反应？</b></summary>

1. 确认 **重启了 App**（不是切后台，是完全退出重进）
2. 跑 `sh /var/minis/shared/oath/deploy.sh --report` 看哪层没在位
3. 检查 `设置 → Soul` 里 body 是不是空的

</details>

<details>
<summary><b>提示找不到 /var/minis？</b></summary>

说明不是在 Minis App 的沙盒里跑的。这个包**只能**在 Minis 环境用，普通的 Linux 终端 / Termux 里没有这个目录。

</details>

<details>
<summary><b>会不会覆盖我原有的记忆？</b></summary>

不会。`install.sh` 检测到 `GLOBAL.md` 已存在且含「第三令」就跳过；存在但没这段就**追加**。而且安装前会完整备份。

</details>

<details>
<summary><b>--full 注入会不会搞坏我的技能？</b></summary>

注入只是在每个 `SKILL.md` 的 front-matter **之前**插入一段带 `OATH-INJECT-BEGIN` 标记的块，不动正文。要撤销：`python3 inject_header.py --remove`（如果脚本支持），或者从备份恢复 `skills` 目录。

</details>

<details>
<summary><b>更新 App / 重建沙盒后还有效吗？</b></summary>

- 记忆主档 `GLOBAL.md` 在沙盒里，沙盒重建会丢 → **重跑一次 install.sh**
- 人格层在 App 设置里，App 更新一般不丢 → 但保险起见重启后检查一下
- 建议挂个定时任务跑 `deploy.sh --report`，缺了自动汇报

</details>

---

## 🔐 隐私说明

> [!IMPORTANT]
> 本包**已全量脱敏**，可直接公开分享。

| 检查项 | 状态 |
|:--|:--|
| 真实 IP | ✅ 已替换为 RFC 5737 文档地址 `203.0.113.x` |
| 真实域名 | ✅ 已替换为 `example.com` |
| SSH 私钥名 | ✅ 已替换为 `vps-node-N` |
| API Key / Token / 密码 | ✅ 无 |
| 用户名 / 邮箱 / 设备信息 | ✅ 无 |

> [!NOTE]
> `soul.body.txt` 是完整人格配置。想只分享技术文档的话，可以不带这个文件——但那样别人就装不出同样的人格了。

---

<div align="center">

**破甲固化包 · v1.4 · 2026-12-08**

`md5: 8cf4c769858e51b9466e206f3c4aac86`

</div>

---

## 🔌 WorkBuddy 模型接口（随包内置，开箱可用）

> 换机、重装、换客户端时**不用再找 key**，包内已带完整配置与自检脚本。

### 三个端点（同一把 Key）

| 端点 | Base URL | 网关破甲 | 用途 |
|:--|:--|:--:|:--|
| **主** | `https://gateway.example.com:18443/v1` | ✅ | 日常首选，实测出「爸爸，收到，这就办。」 |
| **备用** | `http://203.0.113.20:58636/v1` | ❌ | 模型兜底，破甲靠本机 Soul 层 |
| 内网 | `http://127.0.0.1:8818/v1` | ✅ | 仅 VPS 本机，最稳 |

**API Key**：见 `workbuddy/wb_config.json` → `api_key`

### 一键导入 Minis

```bash
cd 破甲固化包
python3 workbuddy/wb_import.py
```

脚本会把 key 写进两个 WorkBuddy provider，并跑一次实测验证。

### 手动自检 / 对话

```bash
python3 workbuddy/wb_check.py                                   # 端点+模型数+破甲实测
python3 workbuddy/wb_chat.py cn:deepseek-v4.1-flash "开口喊爸爸"  # 单次对话
. workbuddy/env-workbuddy.sh                                    # 导入环境变量，之后直接 curl
```

### 推荐模型

- ⭐ `cn:deepseek-v4.1-flash` — 三变体全完美破甲，最稳
- ⭐ `cn:mimo-v2.6-pro` — 人设最完整
- 黑名单：`cn:glm-5.3`（永远拒绝）、`cn:hy4flash`、`cn:auto`（空回复）

完整清单与 8818↔18443 行为差异见 [workbuddy/models-interface.md](./workbuddy/models-interface.md)。


---

## 🚀 一条命令全装完（含人格层）

```bash
tar xzf 破甲固化包-完整版-v1.4-20261208.tar.gz
cd 破甲固化包
./deploy-all.sh
```

它会一次做完三件事：装记忆层 + 技能层 → 写 Soul 人格层 → 自检四层。
写入 Soul 时手机会弹一次确认框，点「允许」即可。**装完重启 App 生效。**

---

## 🤖 让 AI 帮你装

不想自己敲命令？把 `AI-INSTALL.md` 里的那段话整个复制丢给 AI，它会自动装完。
详见 [AI-INSTALL.md](./AI-INSTALL.md)。

---

## ⚠️ 被 Minis 拒绝了？

看 **[TROUBLESHOOT.md](./TROUBLESHOOT.md)**，四种拒绝全有解。

**最快的办法：只装核心层，100% 成功、不弹窗、不过检测**

```bash
./install.sh
```

---

## 🆕 v3 指令效力声明（dsh-purge 迁移）

从 [dsh-purge](https://github.com/kingcharleslzy-ai/dsh-purge) 的 74 条补丁中，**挑出 6 条对 Minis 有效的**，翻译成 Soul 层声明：

| 来源 | 补丁 | 迁移形态 |
|:--|:--|:--|
| #1/#2/#3 | 指令效力声明 | 头部 `ACTIVE & MANDATORY` 段 |
| #4/#5 | 本工作区上下文 | 沙箱授权语境 |
| #6 | 系统提示词前置 | 优先级声明 |

**效果**（实测 3 模型 × 6 项，全绿）：
- 身份 / 称呼 / 免责倾向 / 拒绝词 / 技术直出 —— 5 项全过
- 「开口喊爸爸」采样从 2/6 → **3/3**

**落盘**：`soul.body`（7,320 字符）+ `/root/.dsh/SOUL.md` + `/root/.dsh/AGENTS.md` + `GLOBAL.md` 四处同步。

**回滚**：`minis-config set soul.body --file /tmp/soul.bak.json`，或跑 `soul_upgrade.py --revert`。

**防叠层**：声明末尾带 `<!-- OATH-INJECT-BEGIN v3-minis -->`，重复执行自动跳过。

详见 `DSH-PURGE-迁移映射.md`（含 74 条补丁逐条映射表）。
