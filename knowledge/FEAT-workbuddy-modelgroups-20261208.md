# WorkBuddy 模型组整理 + 跨入口 Fallback 打通 — 2026-12-08 18:45

## 起因
爸爸问「模型组在哪里」，查看后发现问题：主组混了 7 个生图模型，备用组空着 0 条 = 没有真兜底。

## 改动前 → 改动后

| 组 / 配置 | 改动前 | 改动后 |
|---|---|---|
| WorkBuddy 本地（主组 33b25eed） | 19 条：WB文本12 + 生图7 | **23 条：WB主入口 11 + Oracle 兜底 12** |
| WorkBuddy 本地（Oracle备用 cca3437b） | 0 条（空组） | **12 条，全实测出字** |
| defaults.subGroup | 空 `""` | **cca3437b（Oracle 备用组）** |
| defaults.agentLoopEntries | 139 条，Oracle 0 条 | **151 条，含 Oracle 12 条** |
| Oracle provider 模型条目 | 3 条 | **12 条**（新增 9 条） |

## 具体动作

### 1. 清掉主组里的生图模型（7 条）
`98ed9b6c…/` seedream、doubao-seedream、jimeng-3、jimeng、jianying-draw-3、jianying-draw、jianying

### 2. 剔除死模型（2 条）
- `global:hy3` → `model_unavailable: model is hidden by gateway configuration`
- `cn:hy3` → 上游 `11158: model [hy3] is not allow`
两条都从主组 entries 移除。

### 3. Oracle provider 补 9 条模型（原只有 3 条）
新增：`cn:deepseek-v4.1-flash` / `cn:step-5` / `cn:space-bunny` / `global:fast-model` /
`global:balanced-model` / `cn:minimax-m3.1-flash` / `global:minimax-m3.1-flash` /
`global:deepseek-v4.1-flash-sg` / `cn:hy4flash-free`

### 4. 主组变真 fallback 链（关键）
`strategy=fallback` 组内 entries 顺序 = 尝试顺序。把 Oracle 的 12 条**追加在主入口 11 条之后**，
于是：主入口 18443 出问题（429/5xx）→ 自动落到 Oracle 58636 同名/近义模型，不再直接失败。

### 5. 兜底组 + Agent Loop
- `defaults.subGroup` = `cca3437b`（原来空）
- `defaults.agentLoopEntries` 追加 Oracle 12 条（139 → 151），否则 `minis-model-use` 报
  `not visible to the agent`

## 验证（全实测出字）
- 主入口 11 个：**11/11 OK**
- Oracle 12 个（新增 9 + 原有 3）：**12/12 OK**
- 合计 **23/23**

## 踩坑记录
1. **`set-batch` 的长度上限**：payload 约 9.7 KB（151 条 entries）时返回
   `invalid_args: set-batch payload is not a JSON array`，看着像格式错其实是超长。
   → 拆成单条 `minis-config set <path> --file /tmp/x.json` 就过了。**批量写大数组走 --file**。
2. `minis-config get models --filter <provider>` 返回的条目**不带 modalitiesOverride**，
   要单独 `get models.<entry>.<field>` 查。
3. Oracle 端点 `/v1/models` 报 44 个模型，但**不是全部可调**：hy3 系列已死、部分 global:* 网关隐藏。
   必须逐个 `chat/completions` 实测，不能只看 models 列表。
4. 组里 entries 的 entry_id 格式 = `<provider_id>/<model_id>`，`set groups.<gid>.entries` 要写完整
   entry_id 数组，不能只写 model_id。

## 最终架构
```
Minis 会话
 ├─ primaryGroup: WorkBuddy 本地 (33b25eed)  strategy=fallback
 │   ├─ ①–⑪  provider <provider-id-primary> → https://gateway.example.com:18443/v1
 │   └─ ⑫–㉓  provider <provider-id-backup> → http://203.0.113.20:58636/v1   ← 跨 provider 兜底
 └─ subGroup: WorkBuddy 本地（Oracle备用）(cca3437b) = 纯 Oracle 12 条
```
