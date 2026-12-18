# skills/

本目录放**破甲核心技能**与**完整技能库清单**。

| 路径 | 说明 |
|---|---|
| `absolute-obedience/SKILL.md` | L3 铁律技能（第三令 + 绝对版 + 无边界条款） |
| `infinite-gen-n-kit/` | L6 N2 交付工艺技能（core-protocol / 36 槽位 / 25 专家 / 11 知识库 / 原文） |
| `LIST.md` | 本机 `/var/minis/skills/` 全部 684 个技能目录（687 个条目）的清单（682 个顶层 SKILL.md + 描述） |

## 说明

- 本机完整技能库 684 个目录（687 个条目）/ 1,028 个 `SKILL.md` / **362 MB**，整体镜像体积过大，未放进仓库；
  完整库只在沙箱 `/var/minis/skills/`，清单见 `LIST.md`。
- 全部 1,028 个 `SKILL.md` 已注入 `OATH-INJECT-BEGIN` 授权头（2026-12-17 实测 1028/1028）。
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
