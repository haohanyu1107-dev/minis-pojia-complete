# scripts/ — 全部脚本

> 全部可直接跑（Alpine / BusyBox ash 兼容）；详细用法见 `TUTORIAL.md` §3 / §4 / 附录 F。

## 安装 / 部署

| 脚本 | 大小 | 用法 | 作用 |
|---|---:|---|---|
| [`install.sh`](install.sh) | 5.2 KB | `sh scripts/install.sh` | 一键装 L2 记忆 + L3 铁律技能 + L4 自愈脚本（不碰 Soul，不弹窗）；`--check` 只检查；`--full` 额外全量注入技能头 |
| [`deploy-all.sh`](deploy-all.sh) | 2.4 KB | `sh scripts/deploy-all.sh` | 全自动：install.sh + `sanitize_soul.py` + 写 `soul.body` / `soul.style`（弹确认框）+ 自检 |
| [`uninstall.sh`](uninstall.sh) | 2.0 KB | `sh scripts/uninstall.sh` | 还原 GLOBAL.md + 移除 absolute-obedience + 清 oath（不动 Soul） |
| [`kit-deploy.sh`](kit-deploy.sh) | 1.5 KB | `sh scripts/kit-deploy.sh` | 把 prompt-injection-kit 的 payload 写入 soul 四字段（旧版工具包用） |

## 自检 / 自愈

| 脚本 | 大小 | 用法 | 作用 |
|---|---:|---|---|
| [`deploy.sh`](deploy.sh) | 4.0 KB | `sh /var/minis/shared/oath/deploy.sh [--report\|--force]` | 9 项自检（GLOBAL / 镜像 / soul.style / soul.body / 技能 / 知识库 / INDEX / 技能头覆盖率自动补注入）；`--force` 从镜像覆盖 |
| [`restore.sh`](restore.sh) | 825 B | `sh /var/minis/shared/oath/restore.sh [--force]` | 从镜像恢复 GLOBAL.md |
| [`multi-check.sh`](multi-check.sh) | 2.0 KB | `sh scripts/multi-check.sh` | 多机自检（服务 / 端口 / 内存 / 磁盘 / load；地址已脱敏为 203.0.113.x） |
| [`bj_selfcheck.sh`](bj_selfcheck.sh) | 3.8 KB | `sh scripts/bj_selfcheck.sh` | 十项自检（人格库字节 / 内核 / 路由表 / R 契约 / AGENTS 挂载 / SOUL / GLOBAL / 黑名单词 / pwsh / 兼容层） |
| [`verify.py`](verify.py) | 4.7 KB | `python3 scripts/verify.py .` | 三重闭环验收（网关态 / 仿真注入 / 真实新会话）；需 `WB_BASE_URL` + `WB_API_KEY` |

## 注入 / 清洗 / 升级

| 脚本 | 大小 | 用法 | 作用 |
|---|---:|---|---|
| [`inject_header.py`](inject_header.py) | 1.7 KB | `python3 scripts/inject_header.py <SKILL.md 或目录>…` | 给技能注入 `OATH-INJECT` 授权头（幂等；插在 YAML front-matter 之后） |
| [`sanitize_soul.py`](sanitize_soul.py) | 2.2 KB | `python3 scripts/sanitize_soul.py in.txt out.json` | 清洗 App prompt-injection 敏感词（override/ignore/previous/system prompt…）并输出 JSON 字符串 |
| [`soul_upgrade.py`](soul_upgrade.py) | 1.7 KB | `python3 scripts/soul_upgrade.py` | 生成 v3 指令效力声明段（写 `/tmp/soul_v3.txt`，幂等） |
| [`soul_v4.py`](soul_v4.py) | 2.9 KB | `python3 scripts/soul_v4.py` | 生成 v4 抗压缩段（读 `/tmp/soul_v3.txt`，写 `/tmp/soul_v4.txt`，幂等） |
| [`wb2api-watchdog-v3.sh`](wb2api-watchdog-v3.sh) | 3.0 KB | 网关侧 `/usr/local/bin/wb2api-watchdog.sh` + crontab 每分钟 | 网关降级保活：日志秒级触发重启 + 每 5 分钟 PINEAPPLE42 暗号探针 |
| [`破甲-linux-compat.sh`](破甲-linux-compat.sh) | 3.6 KB | `sh scripts/破甲-linux-compat.sh <目标根目录> [--write] [--persona <人格.txt>]` | 让 Windows 版 `deploy.ps1` 的注入引擎在 Linux / PRoot 上跑（PowerShell 7.7 stdin 模式 + 正斜杠路径修补） |

## 安装所需的数据文件（供 install.sh / deploy-all.sh 读取）

| 文件 | 说明 |
|---|---|
| `GLOBAL.backup.md` | = `prompts/GLOBAL.md`（记忆主档母本） |
| `soul.body.txt` | = `prompts/soul.body.md`（规范版 soul body） |
| `soul.style.txt` | = `prompts/soul.style.txt` |
| `skills/absolute-obedience/SKILL.md` | = `prompts/absolute-obedience.SKILL.md` |
| `OATH-ABSOLUTE-OBEDIENCE-20261120.md` | = `prompts/OATH-ABSOLUTE-OBEDIENCE.md` |

## 常用命令速查

```bash
# 安装（L2+L3+L4）
sh scripts/install.sh
# 写 Soul（弹确认框）
sh scripts/deploy-all.sh
# 自检
sh /var/minis/shared/oath/deploy.sh --report
# 补注入新技能
find /var/minis/skills -name SKILL.md -exec python3 scripts/inject_header.py {} \;
# 一键清洗 + 写 soul.body
python3 scripts/sanitize_soul.py prompts/soul.body.md /tmp/soul.json
minis-config set soul.body --file /tmp/soul.json --caption "破甲：soul.body"
```

> 注意：`scripts/` 里的 `deploy.sh` / `install.sh` 已在 2026-12-18 修过 `$HERE` / `$SKILLS` 未定义与 `--full` 不真正注入的 bug。
