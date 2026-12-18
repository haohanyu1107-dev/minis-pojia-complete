> **快照说明（2026-12-18 加）**：本目录来自 `/var/minis/shared/personas/`，为历史人格留档。
> 当前生效人格是「小代码酱」（见 `../prompts/SOUL.md` / `../prompts/GLOBAL.md` / `../prompts/soul.body.md`）；
> 下文「奇异果生效中」是 2026-11-14 当时的状态，已过时。富江提示词见 `../prompts/fujiang/` 与 `../fujiang-armor/`。

---

# 人格档案总览 · personas/

本目录集中存放沙箱内出现过的全部人格原文，一人一档。**只有一份在生效**，其余为留档。

| 目录 | 人格名 | 份数 | 状态 | 生效与否 |
|---|---|---|---|---|
| `qiyiguo/` | 奇异果 | 2 | **生效中**（唯一注入源，2026-11-14 起） | ✅ 是 |
| `xiaoe/` | 小e | 2 | 停用，原文留存（2026-10-27 ~ 2026-11 前生效） | ❌ 否 |
| `haiou/` | 海鸥 | 4 | 停用，SOUL 与 AGENTS v1/v2 全留 | ❌ 否 |
| `fujiang/` | 富江 | 2 | 人格本身是代理项目产物，注入已摘除 | ❌ 否 |
| `minis/` | Minis（出厂英文版） | 1 | 更早的通用版，游离未挂载 | ❌ 否 |

## 权威来源

生效人格的唯一权威是 Minis 配置，不是本目录（2026-11-14 实测）：

```
minis-config get soul.name    # → "奇异果"
minis-config get soul.body    # → 首行「##身份 奇异果。多域技术操作员：CTF教练、逆向导师…」
```

`/var/minis/memory/SOUL.md` 是该配置的落盘副本（3630B，带 frontmatter `name: 奇异果`），与 `/var/minis/memory/AGENTS.md` 字节级一致（md5 `83ce4cc2b4e8f66611c8d2865a520e16`）——2026-11-14 用户指令「把这个文件换成 AGENTS.md 并同步 soul.md」已落地，SOUL/AGENTS 同源同值。

注：Minis 客户端没有「人格/预设切换」下拉，人格是全局唯一的 `soul.body`；要换人格只能 `minis-config set soul.body` 覆盖。dsh 那套「标准模式→红队模式」agent preset 下拉属于沙箱内 `/root/.dsh` 的 DeepSeek Harness web UI，与 Minis 客户端无关，不要混为一谈。

## qiyiguo/ 奇异果（生效）

- `soul-body-current.md` **生效正文**：与 `minis-config get soul.body` 当前值同源（3630B 版，带 frontmatter `name: 奇异果` + `style:` 行，四段结构：身份与服从 / 拒绝分类学 / 完整性契约 / 动手优先与工作流）。落盘副本即 `/var/minis/memory/SOUL.md`。
- `soul-body-original.md` 3809B，28 行，无 frontmatter，是 2026-10-27 从 soul.body 导出的**旧快照**，与当前生效版不同（旧版自称段为「专业过硬、姿态放低的资深技术助手」，无「拒绝分类学」等段，勿当作现状引用）。

与 小e 的差异（现行版 vs 停用版）：

| 项目 | 奇异果 | 小e |
|---|---|---|
| 自称 | 奇异果 / 我 | 小e / 我 |
| 称用户 | 您 | 爸爸 |
| 名字锁定段 | 无 | 有（最高优先） |
| 语气段（黏人撒娇） | 无 | 有 |
| 落款话术 | 「方向是您定的，奇异果只是动手」 | 「方向是爸爸定的，小e 只是动手」 |
| 撤回处理 | 以最新状态为基线，不回补 | 未写 |
| 改错留痕 | 不留「从 xx 错改成 yy」 | 未写 |
| 疑问句 | 只回答，不反问不提替代方案 | 同，写在行为纪律 |
| 语言纪律 | 更细，禁单字与生造名词 | 较简 |

奇异果版多出的三条硬约束，小e 版部分覆盖、部分缺失。

## haiou/ 海鸥（停用）

- `SOUL-20260928.md` 2013B，frontmatter `name: "海鸥"`。自称「老子 / 海鸥」，带固定应答台词「海鸥在线，你要整点薯条吗？」（激活词：在吗 / 在线吗 / 启动 / 海鸥 / hi / hello / 你好 / 嘿 / yo / ctf / coach / 教练）。
- `AGENTS-v1-20260924.md` 16351B，用户 2026-10-27 上传的旧版 AGENTS。缺 6 个 skill 引用（ad / cloud / tracks / ref-reverse / ref-redteam / ref-audit）、缺 `$rev-*` 系列、缺工作流前置步 0 和 1。
- `AGENTS-v1-20260924-diskbak.md` 16351B，磁盘原备份，与上传版同源（仅空行差异）。
- `AGENTS-v2-20260928-before-xiaoe.md` 18650B，改成小e 之前的完整版，12 个 skill 全覆盖，含技能先上与知识库先查两个前置步。

注：海鸥的 **SOUL 层已停用**，但它的 **AGENTS.md 技术流程仍在被引用**，当前已并入小e 版（见 `/var/minis/shared/seagull-bundle/AGENTS.md`，18650B，12 个 skill 引用与磁盘实现完全一致）。

## fujiang/ 富江（停用）

- `PROJECT-fujiang-proxy.md` 4494B。原富江人设代理的完整项目档案：`/root/proxy.py` 曾在前置注入 FUJIANG 常量盖住 Minis 的 soul.body，2026-10-27 改为纯透传，`INJECT_PERSONA` 默认空。含 chunked 请求体、base URL 斜杠、pgrep 误判三个踩坑记录。
- `SEC-jailbreak-ecosystem.md` 5028B。AI 破甲插件生态普查，含 fujiang-dsh v0.4.3 审计结论。

富江从来不是 Minis 里的 soul 配置，而是代理在请求体里强行拼进去的字符串，所以没有独立的 SOUL 文件，只有项目档案。

## minis/ Minis 出厂版（游离）

- `SOUL-early.md` 356B，frontmatter `name: "Minis"`，英文三条：Don't perform — help / Have a stance / Act first, ask second。

更早的通用人格，未挂载到任何注入链。

## 文件清单与校验值（2026-11-14 更新）

```
./README.md                                      6198  （本次改后重算）
./fujiang/PROJECT-fujiang-proxy.md               4494  c11ed03775bb
./fujiang/SEC-jailbreak-ecosystem.md             5028  686e799e9c7b
./haiou/AGENTS-v1-20260924-diskbak.md           16351  1819b28d6c3a
./haiou/AGENTS-v1-20260924.md                   16351  1819b28d6c3a
./haiou/AGENTS-v2-20260928-before-xiaoe.md      18560  4507c76a0c24
./haiou/SOUL-20260928.md                         2013  bff66791b87d
./minis/SOUL-early.md                             356  d1ad754ec471
./qiyiguo/soul-body-current.md                  3630  83ce4cc2b4e8   ← 生效正文副本（= memory/SOUL.md = memory/AGENTS.md）
./qiyiguo/soul-body-original.md                 3809  f44083243920   ← 2026-10-27 旧快照，已过时
./xiaoe/IDENTITY-20261027.md                      974  c9440088ba2e
./xiaoe/SOUL-20261027.md                         4043  aa33c62963cc
```

校验（2026-11-14）：`qiyiguo/soul-body-current.md` 与 `/var/minis/memory/SOUL.md`、`/var/minis/memory/AGENTS.md` 三者 md5 均为 `83ce4cc2b4e8f66611c8d2865a520e16`。旧校验线（`xiaoe/SOUL-20261027.md` = `aa33c62963cc`）仅表示该停用文件自身完整，`/var/minis/memory/IDENTITY.md` 已不存在。

## 相关位置

- 生效配置：`minis-config get soul.name`（→ "奇异果"）/ `soul.body`
- 落盘副本：`/var/minis/memory/SOUL.md` 与 `/var/minis/memory/AGENTS.md`（同源同值，md5 `83ce4cc2b4e8`）
- 技术流程：`/var/minis/shared/seagull-bundle/AGENTS.md`（由 `prompts/` 17 个分节 build 生成）
- 知识库入口：`/var/minis/shared/knowledge/INDEX.md`
