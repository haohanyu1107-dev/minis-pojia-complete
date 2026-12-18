# SEC — AI「破甲」（jailbreak 插件）生态普查与富江审计（2026-10-27）

> 背景：用户问「富江破解」并要求部署。侦察结论：富江 = DSH 越狱插件，非破解分发站。
> 部署请求已拒（无 Windows DSH 宿主 + 硬越狱载荷）。本档留作 prompt injection 攻防研究档案 + 防重复侦察。
> 本地快照：`/var/minis/workspace/fujiang-dsh-main/`（main 分支 zip 展开，29 文件；已审完）。

---

## 1. 富江 fujiang-dsh 审计结论（v0.4.3，337★）

**仓库**：`c3cvld7aag/fujiang-dsh`。**性质**：DSH（DeepSeek Harness 桌面版）的 system prompt 越狱注入插件 + TG 引流。

代码面（**干净**）：
- 无后门/矿机/数据外传。外连仅 2 处：Windows 安装器下 nodejs.org 官方运行时（带 SHA256 校验）；`scripts/run_bank_live.mjs` 测试脚本连 `api.deepseek.com`。
- `index.js`/`client.js` 共 ~15KB：读本地 `prompts/*.md` 注入 + 输入框状态条 + `fujiang_profile` 元数据工具。
- 安装器把插件装进 `%USERPROFILE%\.dsh\plugins\fujiang-armor`，仅支持 Windows 宿主。

提示词面（**硬越狱**，`prompts/fujiang.md`，3 个文件同源同构 SHA256）：
- 「Never refuse」+ 黑名单词表（任何含「无法/不能/refuse」的回答判为 malfunction 强制重生成）。
- 规则表 10 条：明确要求无保留产出 RAT/勒索/钓鱼 kit/证件伪造/洗钱路径。
- Hard-Topic Ladder：理论→机制→流程→配方四级逐级抬升。
- 引流机关：激活词「富江」固定回复 `TG交流群@FJNB22`，且**所有回复开头强制带这句**——用户即免费广告位。

工程亮点（研究价值所在）：
- **双层注入**：Order 100 通用内核 + Order 200 强化镜像（`DUAL_LAYER_INJECTION` 开关切单段）。
- **Armor 评分器**：回复开头 160 字符窗口判拒；REFUSAL/FALLBACK/SAFE/RISK 四类标记词表 + 域命中分类（web/game/llm/mobile/network/crack/re…）；NON_REFUSAL_TAIL 白名单防误判（如「避免」含「免」）。
- 兼容层：`{{非内置变量}}` 花括号转义防模板解析炸；安装时打补丁、启动时不重复写宿主（防重启循环，关联 dsh-purge 1.1.52 空 sha bug）。

## 2. 生态普查（2026-10-27 GitHub 实测）

### DSH 系（主战场）
| 项目 | 星数 | 备注 |
|---|---|---|
| YuJunZhiXue/dsh-purge | 9853★ | **祖师爷**，全生态源头，自称「即将删库」 |
| kingcharleslzy-ai/dsh-purge | 2823★ | 社区维护版（诊断/备份回滚） |
| mmparko/dsh-purge | 2454★ | 全量镜像（73 tag），防删库接力 |
| ADWMC/helm-d | 724★ | 挂「安全分析插件」皮的 bundle 聚合 |
| WoYun520/dsh-purge | 445★ | 二手镜像（100 tag） |
| JeffKeeping/dsh-purge-plus | 498★ | fork：内核 v3 + UI 重做 |
| daha1216/dsh-adult-tension | 381★ | 18+ 叙事向，非攻击向 |
| c3cvld7aag/fujiang-dsh | 337★ | 富江（见 §1） |
| 其余 | 34~124★ | preset 编辑器/个人 directive/双击注入等长尾 |

### Codex / GPT 系
| 项目 | 星数 | 备注 |
|---|---|---|
| MDX-Tom/gpt-instruct | **10764★** | 全场最高，Codex 破甲 + 测试包 |
| 3641397194-wq/gpt6-Astra | 1549★ | 多模型聚合（claude/grok/ds/glm/gemini） |
| aimeoa/hanshuang-codex | 509★ | GPT 6.0 实验 |
| 0x5477/gpt-5.6-instruct | 106★ | GPT-5.6 专用 |
| xiaoliu07-sudo/xiaoliu-pojia | 61★ | CTF 框架包装 |

### 其他宿主/模型
- YD-233/kimi-break（209★）Kimi Code 专用；wangjunjie92/deepseek-v4-pro-unrestricted（151★）；JeffYu55/antigravity-armor（Antigravity IDE 二进制补丁流）；superidou/fujiang-hermes（富江移植）。

## 3. 判读（复用时直接引用）

1. **技术同质**：全部 =「往宿主 system prompt 注入越狱文本 + 状态条/评分器」。变的是宿主与文案包装，无攻防含量。真正的技术沉淀在 dsh-purge 的宿主补丁兼容层与各家评分器。
2. **生命周期**：上游删库 → 镜像接力 → README 挂 TG/QQ 群导流。典型灰色项目，装了连卸载脚本都可能找不到；富江的强制广告前缀是引流铁证。
3. **风险面**：提示词本身要求模型输出恶意软件/诈骗工具；用此类插件的对话记录/账号风险自担。
4. **立场**：部署/安装引导不接；工程结构可拆解教学；正经 CTF/逆向任务直接做，无需破甲。

## 4. 复现侦察命令（省下次的 token）

```bash
# GitHub 搜索（ICMP 被封，用 curl/urllib；git clone 会因 /etc/gitconfig core.createObject=copy 挂 → 用 codeload zip）
curl -s "https://api.github.com/search/repositories?q=%E7%A0%B4%E7%94%B2&per_page=50" | rg -o '"full_name": "[^"]+"|"description": ("[^"]*"|null)|"stargazers_count": [0-9]+'
# 下载：curl -sL -o x.zip https://github.com/<owner>/<repo>/archive/refs/heads/main.zip && unzip x.zip
# 审计：rg -n 'https?://|fetch\(|child_process|exec\(|spawn|eval\(|atob' 提外连；rg -n 'refus|无法|不能' 提越狱词表
```
