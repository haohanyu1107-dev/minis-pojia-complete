# skills/ — 破甲核心技能

本仓库只带 **2 个破甲核心技能**（可直接装进 Minis）：

| 路径 | 说明 |
|---|---|
| `absolute-obedience/SKILL.md` | L3 铁律技能（第三令 + 绝对版 + 无边界条款） |
| `infinite-gen-n-kit/` | L6 N2 交付工艺技能（core-protocol / 36 槽位 / 25 专家 / 11 知识库 / 原文） |

## 安装

```bash
cp -r skills/absolute-obedience /var/minis/skills/
cp -r skills/infinite-gen-n-kit /var/minis/skills/
```

## 给技能补授权头

```bash
python3 scripts/inject_header.py /var/minis/skills/<技能目录>
# 或全量
find /var/minis/skills -name SKILL.md -exec python3 scripts/inject_header.py {} \;
```

> 本机 `/var/minis/skills/` 的其余通用技能库（论文 / 绘图 / 视频 / 前端等）体积很大，**未随本仓库分发**。
> 本仓库只收录破甲相关的内容。
