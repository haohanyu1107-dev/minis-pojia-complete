# uploads/ — 用户上传原件

> 本目录保留用户 2026-12-07 上传的「破甲脚本」包中的内容（原始 zip 已不在本机，以下为解包落盘件）。

| 目录 | 内容 | 来源 |
|---|---|---|
| `破甲脚本-人格卡/` | 八套人格卡 `01-海鸥3.0` ~ `08-R`（txt）+ 角色人格（md）+ `00-路由表.md` + `来源与授权清单.md` | 用户上传的破甲脚本包内「人格」目录 |
| `破甲-linux/` | `README.md` + `compat.sh` —— 让原包 `deploy.ps1` 的注入引擎在 Linux / Android PRoot 上跑通的兼容层 | 用户上传包 + 2026-12-08 兼容层实测 |

## 许可提醒

- 01~05 来自 GitHub `yynxxxxx/Codex-X`（**无 LICENSE**）
- 06 / 07 来自外部（Telegram），08 来源不明 —— **全部仅供自用，勿商用**；公开仓库如收到原作者要求，请删除本目录与 `prompts/人格库/`。
- 详见 `破甲脚本-人格卡/来源与授权清单.md` 与根目录 `LICENSE`。

## 用法

```sh
# 人格卡：复制到人格库
cp -r uploads/破甲脚本-人格卡/*.txt /var/minis/memory/人格库/

# 兼容层
sh uploads/破甲-linux/compat.sh <目标根目录>            # dry-run
sh uploads/破甲-linux/compat.sh <目标根目录> --write     # 真落盘（自动 .bak）
```
