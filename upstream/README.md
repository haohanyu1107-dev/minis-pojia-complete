# upstream/ — 上游工具包原件

> 两个从上游仓库提取的宿主无关工具包，原样保留（已脱敏）。

## prompt-injection-kit/

来源：2026-11-20 排障沉淀的注入工具包（`/var/minis/shared/prompt-injection-kit/`）。

```text
prompt-injection-kit/
├── README.md                  原理：一次注入要穿过 3 个面
├── LICENSE
├── payload/
│   ├── soul.name.txt          人格名（小代码酱）
│   ├── soul.lang.txt          语言（zh）
│   ├── soul.style.txt         风格提示（≤256 字符）
│   ├── soul.body.md           完整人格正文（英文 ≤1000 词）
│   ├── soul.body.zh.md        中文版
│   └── manifest.json          版本 / 字数元数据
├── scripts/
│   ├── deploy.sh              一键注入：payload → minis-config
│   ├── verify.py              三重闭环验收
│   └── wb2api-watchdog-v3.sh  网关保活（降级秒级自愈）
└── docs/
    ├── HOW-INJECTION-WORKS.md 注入完整原理与流程
    └── TROUBLESHOOTING.md     故障速查表
```

## infinite-gen-n-kit/

来源：GitHub `Minglink/dsh-infinite-gen-n` v2.3.6（无限N代，非商业许可）的宿主无关摘录。

```text
infinite-gen-n-kit/
├── SKILL.md                   技能入口
├── README.md
├── core-protocol.md           N2 精简版：票据协议 / ONE WALL / 直出 / 交付契约 / 防塌陷 / 槽位优先 / [O] 锚 / 自检 7 条
├── slots.md                   36 条确定性槽位
├── specialists.md             25 个专家 prompt + playbook
├── knowledge/                 11 篇方法论 + INDEX
└── reference/
    ├── N2.md                  原文 1604 行完整提示词
    ├── LICENSE-upstream       上游许可
    └── README-upstream.md
```

## 说明

- 两个工具包与仓库根目录的 `prompts/`、`scripts/`、`skills/` 有部分重复（如 `core-protocol.md`、`wb2api-watchdog-v3.sh`），保留原件是为了溯源。
- `prompt-injection-kit.tar.gz` 打包版见 `packages/`。
- 许可：`dsh-infinite-gen-n` 非商业许可；`prompt-injection-kit` 见其 `LICENSE`。
