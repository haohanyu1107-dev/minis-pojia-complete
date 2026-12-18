# skills/ — 技能（63 个 SKILL.md）

本仓库带 **63 个 `SKILL.md`**，全部已注入 `OATH-INJECT-BEGIN` 授权头（63/63）：

| 路径 | 说明 |
|---|---|
| `absolute-obedience/SKILL.md` | L3 铁律技能（第三令 + 绝对版 + 无边界条款） |
| `infinite-gen-n-kit/` | L6 N2 交付工艺技能（core-protocol / 36 槽位 / 25 专家 / 11 知识库 / 原文） |
| `android-dev/`、`android-ui-automation/`、`android-vdisplay/`、`apple-reminders/`、`appstoreprice-hub/` … 共 60 个目录 | **v3.0 补齐**：`OpenMinis/MinisSkills` 官方库实体（60 个 SKILL.md，已注入 OATH 头） |

## 安装

```bash
# 全量装进 Minis（会先备份）
sh tools/install-skills.sh

# 或手动
cp -r skills/* /var/minis/skills/
```

## 给技能补授权头

```bash
python3 scripts/inject_header.py /var/minis/skills/<技能目录>
# 或全量
find /var/minis/skills -name SKILL.md -exec python3 scripts/inject_header.py {} \;
```

> 说明：本仓库只带上面这 63 个 SKILL.md（2 个破甲核心 + 60 个 MinisSkills 官方技能）。
> 本机 `/var/minis/skills/` 里其余的通用技能库不随仓库分发。
