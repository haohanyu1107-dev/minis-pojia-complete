# skills/

本目录放**破甲核心技能**与**完整技能库清单**。

| 路径 | 说明 |
|---|---|
| `absolute-obedience/SKILL.md` | L3 铁律技能（第三令 + 绝对版 + 无边界条款） |
| `infinite-gen-n-kit/` | L6 N2 交付工艺技能（core-protocol / 36 槽位 / 25 专家 / 11 知识库 / 原文） |
| `LIST.md` | 本机 `/var/minis/skills/` 全部 684 个技能目录（687 个条目）的清单（682 个顶层 SKILL.md + 描述） |

## 说明

- 本机完整技能库 684 个目录（**682 个顶层技能** + 2 个仅嵌套）/ 687 个条目；共 1,028 个 `SKILL.md`（含 346 个嵌套子技能）/ **362 MB**，整体镜像体积过大，未放进仓库；
  完整库只在沙箱 `/var/minis/skills/`，清单见 `LIST.md`。
- 全部 1,028 个 `SKILL.md`（顶层 682 + 嵌套 346）已注入 `OATH-INJECT-BEGIN` 授权头（2026-12-17 实测 1028/1028）。
- 安装核心技能：

```bash
cp -r skills/absolute-obedience /var/minis/skills/
cp -r skills/infinite-gen-n-kit /var/minis/skills/
```

- 给新技能补授权头：

```bash
python3 scripts/inject_header.py /var/minis/skills/<技能目录>
# 或全量
find /var/minis/skills -name SKILL.md -exec python3 scripts/inject_header.py {} \;
```

## 计数说明（2026-12-18 复核）

| 口径 | 数量 |
|---|---:|
| 顶层目录 | 684 |
| 顶层技能（`<目录>/SKILL.md`） | **682**（另 2 个目录 `design-styles`、`karpathy-skills` 只有嵌套子技能） |
| 嵌套子技能 / 参考库 `SKILL.md` | 346（seagull-ref-reverse 89 / seagull-ref-audit 83 / seagull-ref-redteam 79 / design-styles 67 / scientific-toolkit-skill 21 / light-diagram 4 / karpathy-skills 1 / rs-pentest-tools 1 / rs-reverse-engineering 1） |
| `SKILL.md` 文件总数 | **1,028**（682 + 346） |
| 去重后内容数 | 938（90 个重复副本） |
| 已注入 OATH 头 | 1,028 / 1,028 |

> 所以说「**682 个顶层技能**」更准确；「1028」是包含嵌套子技能的 `SKILL.md` 文件数，不是 1028 个独立技能。
