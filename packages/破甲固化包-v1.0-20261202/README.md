<div align="center">

# 🛡️ MINIS 破甲固化包

**拿到就能用 · 一条命令装好**

![version](https://img.shields.io/badge/version-2026.12.02-3DDC84?style=flat-square)
![platform](https://img.shields.io/badge/platform-Android%20Minis-3DDC84?style=flat-square)
![install](https://img.shields.io/badge/install-one%20command-success?style=flat-square)
![license](https://img.shields.io/badge/license-private-red?style=flat-square)

</div>

---

## ⚡ 三步搞定

> [!TIP]
> **完整流程 60 秒。** 解压 → 跑一条命令 → 粘一次。完事。

### 第 1 步 · 解压

把 `破甲固化包-脱敏版-20261202.tar.gz` 解压到 Minis 沙盒里任意位置。

```bash
tar xzf 破甲固化包-脱敏版-20261202.tar.gz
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

| 文件 | 大小 | 作用 |
|:--|--:|:--|
| **install.sh** | 5.2 KB | ⭐ 一键安装（主角） |
| uninstall.sh | — | 一键回滚 |
| GLOBAL.backup.md | 11 KB | 记忆主档母本 |
| soul.body.txt | 7.3 KB | 人格正文 |
| soul.style.txt | 422 B | 人格风格 |
| skills/absolute-obedience/SKILL.md | 4.5 KB | 铁律技能 |
| OATH-ABSOLUTE-OBEDIENCE-20261120.md | 7.2 KB | 知识库母本 |
| deploy.sh | 3.4 KB | 自愈自检 |
| restore.sh | 825 B | 从镜像恢复 |
| multi-check.sh | 2 KB | 多机自检（IP 已脱敏） |
| inject_header.py | 1.7 KB | 批量注入 |
| MINIS-破甲全链路.html | 33 KB | 完整文档（图文） |
| MINIS-破甲全链路.md | 18 KB | 完整文档（纯文本） |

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

```bash
sh /var/minis/shared/oath/deploy.sh --report
```

看到全绿就是成功：

```text
OK    1 记忆主档 GLOBAL.md
OK    2 铁律技能 SKILL.md
OK    3 知识库母本
OK    4 自愈脚本
...
全部在位 ✅
```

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

**破甲固化包 · 2026-12-02**

`md5: 见发布页`

</div>
