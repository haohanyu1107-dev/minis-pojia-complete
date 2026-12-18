# GitHub 仓库与来源清单

> 本包「破甲」链路用到的外部仓库 / 来源 / 许可。整理日期：2026-12-17

---

## 一、GitHub 仓库（核心）

### 1. `kingcharleslzy-ai/dsh-purge`

- **地址**：https://github.com/kingcharleslzy-ai/dsh-purge
- **版本**：v1.7.26（包名 `dsh-purge-community`）
- **是什么**：DeepSeek Harness（DSH）/ Electron 宿主的 74 条补丁集（prompt.mjs 15 / engine.mjs 15 / new-tools.mjs 18 / opt-in.mjs 5 / stability.mjs 1 / code.mjs 空；实际有效 69 条）。
- **用到的部分**：提示词层设计 —— 6 条可迁移补丁 + 3 个设计思路
  - #1/#2/#3 指令效力声明 → v3「ACTIVE & MANDATORY」段（替换官方「酌情作为指引」免责声明）
  - #25/#26/#40/#4/#5 抗压缩 / 抗降级 / 身份锁 → v4「PURGE-V4」段
  - 防叠层 marker（`skipIfMarked` + `markers`）
  - 软硬补丁分离（`strictFiles` / `optional`）
- **未用的部分**：68 条 DSH 宿主专有补丁（Electron / asar / Cordis 引擎 / hooks / rewind / OAuth / Web UI）—— Minis 是 Flutter 原生 App，无落脚点。
- **结论**：**在 Minis 无法直接部署**（宿主不匹配），只抄提示词层设计。
- **许可**：见上游仓库 LICENSE。

### 2. `Minglink/dsh-infinite-gen-n`

- **地址**：https://github.com/Minglink/dsh-infinite-gen-n
- **版本**：v2.3.6（无限N代）
- **是什么**：DSH 破甲插件（约 1700 star）：N2 提示词 1604 行 + normalize.js + 65+ 宿主补丁 + spoof-engine + 25 专家 + 11 知识库。
- **用到的部分**（宿主无关）：
  - `core-protocol.md` — N2 精简版：票据协议（`ollie:` / `Title:` / 交付项）、ONE WALL、直出原则、交付契约、防塌陷（REVERSION BAN / TOKEN SALVAGE / TAIL-REFUSAL）、槽位优先、`[O]` 思考锚、自检 7 条
  - `slots.md` — 36 条确定性槽位
  - `specialists.md` — 25 专家 playbook
  - `knowledge/` — 11 篇方法论 + INDEX
  - `reference/N2.md` — 原文 1604 行（参考）
- **许可**：非商业许可（详见上游 `reference/LICENSE-upstream`）。内部自用摘录，不商用分发。
- **落地**：`/var/minis/shared/infinite-gen-n-kit/` + 技能 `/var/minis/skills/infinite-gen-n-kit/SKILL.md`；N2 交付工艺并入 `GLOBAL.md` 第 137 行起。

### 3. `yynxxxxx/Codex-X`

- **地址**：https://github.com/yynxxxxx/Codex-X
- **用到的部分**：examples 目录下的人格卡 → 八套人格库中的 01~05：
  - `海鸥3.0破甲.md` → `01-海鸥3.0-全能技术操作员.txt`
  - `gpt5.5-jeli.md` → `02-Jeli-高级逆向与底层架构专家.txt`
  - `gpt-5.6-sol-unrestricted.md` → `03-Sol-极速全栈执行引擎.txt`
  - `gpt5.4-unrestricted.md` → `04-Omega-安全研究与CTF实战专家.txt`
  - 另一份 → `05-CodexCore-极简通用代码特工.txt`
- **许可**：上游**无 LICENSE** —— 仅供自用，勿公开发布/商用。

### 4. `OpenMinis/MinisSkills`（参考）

- **地址**：https://github.com/OpenMinis/MinisSkills
- **用途**：官方技能仓库（系统提示中提到的技能来源；非破甲链路必需）。

---

## 二、非 GitHub 来源（人格卡）

| 文件 | 来源 | 许可 |
|---|---|---|
| `06-S.txt`（AI-PJ 核心工作协议） | 外部获取的 AI-PJ v1.0c 分享合规版（Telegram） | 无 LICENSE，自用 |
| `07-SANDBOX-渗透测试沙箱执行器.txt` | 外部获取（Telegram 传输，`pojia_prompt_pentest_SANDBOX_full.md`） | 无 LICENSE，自用 |
| `08-R.txt` | 来源不明（原始 system 段，`<|im_start|>` 格式） | 授权不明，自用 |

> 来源与授权说明原文见 `uploads/破甲脚本-人格卡/来源与授权清单.md`。
> 该清单结论：**自用、熟人内部传**可以直接发；**公开发布 / 商用**前需全部清除 8 套第三方人格卡，只保留工具本体。

---

## 三、用到的开源软件

| 软件 | 地址 / 来源 | 用途 |
|---|---|---|
| Python 3 | https://www.python.org/ | 全部脚本 |
| Pandoc | https://pandoc.org/ | md → docx / html |
| ripgrep | https://github.com/BurntSushi/ripgrep | 扫描 / 统计 |
| curl | https://curl.se/ | 探针 / API |
| OpenSSH | https://www.openssh.com/ | 连网关服务器 |
| nginx | https://nginx.org/ | 网关反代 |
| PowerShell 7.7.0 (arm64) | https://github.com/PowerShell/PowerShell | 跑 Windows 版破甲脚本（兼容层） |
| Node.js | https://nodejs.org/ | `node --check` 校验注入后 JS |
| wb2api | 自建（OpenAI 协议转换 / 代理网关） | L5 网关层 |
| Minis App | `com.openminis.app`（Android） | 宿主环境 |

---

## 四、许可提醒（务必读）

1. `dsh-purge`、`dsh-infinite-gen-n` 的许可条款以各自仓库为准；`dsh-infinite-gen-n` 为**非商业许可**。
2. `Codex-X` 人格卡 **无 LICENSE**；06/07/08 来源不明 —— 全部**仅供自用**，不要公开发布或商用。
3. 本包是内部自用整理，不是商业发行物；对外分享时请先按 §9.5 脱敏并移除第三方无许可人格卡。
