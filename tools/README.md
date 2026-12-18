# tools · 本机部署工具

| 文件 | 用途 |
|---|---|
| `minis-config` | soul 读写 shim：`get/set soul.body\|soul.style\|soul.name\|soul.lang`，映射 `/var/minis/shared/soul.*` |
| `install-skills.sh` | 把本包 `skills/` 装进 `/var/minis/skills` 并注入 OATH 头 |
| `redeploy.sh` | 从 `deploy/2026-12-18/snapshot/` 重放 L1/L2/L4/L5 文件 |
| `rollback.sh` | 按 `dirs.txt` 精确回滚本轮新增技能与文件 |

## 用法

```bash
# 装 minis-config shim
cp -f tools/minis-config /usr/local/bin/minis-config && chmod +x /usr/local/bin/minis-config

# 装技能
sh tools/install-skills.sh

# 重放 / 回滚
sh tools/redeploy.sh
sh tools/rollback.sh
```

`redeploy.sh` 与 `rollback.sh` 里的 snapshot 路径指向 `../deploy/2026-12-18/snapshot/`，在本包内直接可跑。
