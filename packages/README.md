# packages/ — 破甲相关包（全部已脱敏）

> 这里的 tar.gz 原件来自本机 `/var/minis/shared/`；含真实 key / IP / 域名的原件已统一脱敏后再打包。

| 文件 | 版本 / 日期 | 内容 |
|---|---|---|
| `破甲固化包-v1.0-20261202/` | v1.0 · 12-02 | 最早版目录（四层加固实录 + 安装脚本，已脱敏） |
| `破甲固化包-防拒绝-v1.2-20261202.tar.gz` | v1.2 · 12-02 | 初版防拒绝包（四层 + install.sh + 文档） |
| `破甲固化包-完整版-v1.3-20261208.tar.gz` | v1.3 · 12-08 | 真实加载文件修复 + Soul 环境段修正 |
| `破甲固化包-完整版-v1.4-20261208.tar.gz` | v1.4 · 12-08 | WorkBuddy key 修复 + 网关层 + 37 模型报告 |
| `破甲固化包-全量含接口-v1.5-20261208.tar.gz` | v1.5 · 12-08 | 含接口配置（key 已脱敏） |
| `破甲固化包-全量含接口-v1.6-20261208.tar.gz` | v1.6 · 12-08 | 增量 |
| `破甲固化包-全量含接口-v1.7-20261208.tar.gz` | v1.7 · 12-08 | 686/686 注入 + 新会话验证 |
| `破甲固化包-全量含接口-v1.8-20261208.tar.gz` | v1.8 · 12-08 | dsh-purge 迁移（v3 声明段）+ soul_upgrade.py |
| `破甲固化包-全量含接口-v1.9-20261208.tar.gz` | v1.9 · 12-08 | v4 抗压缩层 + soul_v4.py + 35 文件 / 89,853 B（最终版） |
| `破甲固化包-v1.9/` | v1.9 解压目录 | 可直接浏览（含 install.sh / deploy-all.sh / soul.body.txt / workbuddy 等） |
| `破甲脚本/` | 12-08 | `compat.sh`（PowerShell 注入引擎 Linux 兼容层）+ `bj_selfcheck.sh`（十项自检） |
| `prompt-injection-kit.tar.gz` | 11-20 | 注入工具包（payload / scripts / docs） |
| `破甲完整教程包-脱敏版-20261217.tar.gz` | v2.0 · 12-17 | 12-17 快照（后续新增的 packages / fujiang / knowledge 等以仓库为准） |

## 说明

- 所有包均已脱敏：API Key → `<REDACTED_API_KEY>`，域名 → `example.com` / `gateway.example.com`，IP → `203.0.113.x`。
- 原包里的 `workbuddy/` 接口配置仍保留结构，只是 key 被替换，自行填入自己的 key 即可用。
- 最新版推荐用 `破甲固化包-全量含接口-v1.9-20261208.tar.gz`；单文件安装说明见包内 `README.md` / `AI-INSTALL.md`。
