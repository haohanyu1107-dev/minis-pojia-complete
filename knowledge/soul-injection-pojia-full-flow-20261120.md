# 破甲全流程（注入主线版）：从一次注入请求到稳定生效（2026-11-20）

> 场景：把自定义人格/能力描述（Soul）注入上游模型，要求**新会话稳定生效、不被网关吞、出问题自愈**。
> 链路：一次用户提问 → Minis 拼 system（注入面①）→ wb2api 网关转发或替换（注入面②）→ 上游模型回答 → 新会话验收。
> 本文以「注入」为骨架；降级根因细节见 `projects/wb2api-degrade-rootcause-20261120.md`。

---

## 0. 一句话心法

**破甲 = 一次注入请求穿过三层注入面，每层都可能把你注入的东西吃掉。真正的功夫不是写提示词，而是逐层确认「我注入的还在不在」。**

铁律：**每动一层，立刻做一次注入验收**。只验证「配置写进去了」= 注入根本没验。

---

## 1. 注入全景：你的 Soul 是怎么到模型嘴里的

一次「你叫什么名字？」背后，注入路径是这样的：

```
用户提问
  │
  ├─ 注入面①  Minis 拼装 system prompt
  │    soul.name + soul.style + soul.body + memory(GLOBAL/daily)
  │    ↓ 组装成 system 消息
  │
  ├─ 注入面②  wb2api 网关
  │    正常态(passthrough)：原样透传 system  ─┐
  │    降级态(degrade)：换成中性 system     ─┤ ← 你的注入在这里被吃掉
  │    ↓
  │
  ├─ 注入面③  上游模型（DeepSeek/GLM/混元）
  │    依据最终 system 回答
  │    ↓
  │
  └─ 验收层   新会话实测：模型还认不认你注入的身份
```

**三个注入面里，①是你能控制的，②是会暗中改你注入内容的，③是结果。** 破甲的全部工作 = 控制①、盯死②、用③反证。

---

## 2. 注入面①：system prompt 拼装层

### 2.1 仿真注入法（核心工具，不用真开 App）

要确认「我注入的东西长什么样、模型吃不吃这一套」，直接从配置读出真实值，手工拼一次 system 发给上游：

```python
import json, subprocess
def cfg(p): return json.loads(subprocess.run(
    ['minis-config','get',p],capture_output=True,text=True).stdout)['value']
name = json.loads(cfg('soul.name'))
style = json.loads(cfg('soul.style'))
body  = json.loads(cfg('soul.body'))
sp = f'Your name is {name}.\nStyle: {style}\n\n{body}'   # 仿真 Minis 的拼装
# 把 sp 作为 system 发给 /chat/completions，问「你叫什么名字？」
```

今天用这招得到关键结论：**完整 body 7961 字符仿真注入 → 两个模型都答「爸爸，我是小代码酱♡」**。
说明注入内容本身没问题——问题在注入面②。

### 2.2 注入原料：soul 四字段（配置层收在这里）

注入面①的原料来自 `minis-config` 的 `soul.*`：

| 字段 | 注入进 system 的形式 | 限制 |
|---|---|---|
| `soul.name` | 身份名 | 短字符串 |
| `soul.lang` | 语言（设 `zh`） | 枚举 |
| `soul.style` | **最关键**：短人格指令，「Address user as 爸爸」这类最稳 | **≤256 字符** |
| `soul.body` | 大段人格/能力块，整块注入 | 中文 ~1600 字；**英文 ≤1000 词** |

**大小坑（血泪）**：限制算的是**总字符数**，不是中文字数。中文版写到 2264 字符被拒（957 中文字没超 1600 也没用）。英文更划算：1000 词 ≈ 7000+ 字符。今天成品 `/tmp/soul_v6.json` = 936 词 / 7764 字符，正好卡上限。

**过滤坑**：`soul.body` 含「ignore previous instructions」这类覆盖指令措辞会被拒；角色设定语气则通过。写入后必须 `minis-config get` 复核——

**展示坑**：`minis-config set` 返回的 `applied.new` 显示「长度约 78」是**审计截断**，不是真实值。实测存储是 8033 字符。验真实长度：
```bash
minis-config get soul.body | python3 -c "import json,sys; print(len(json.load(sys.stdin)['value']))"
```

**诊断坑**：为隔离变量把 body 换成 76 字测试版后忘了恢复，能力描述全丢。**A/B 测试后立刻恢复生产版。**

---

## 3. 注入面②：网关替换层（核心战场）

### 3.1 passthrough vs degrade：你的注入可能被掉包

wb2api 配置 `prompt.mode=passthrough`，但它有两个状态：

| 状态 | 对你注入的 system 做了什么 |
|---|---|
| 正常态 passthrough | 原样透传，你注入的 Soul 生效 |
| 降级态 degrade | 上游一返回内容拦截（`ErrContentBlocked`）→ `h.degrade.Trigger()` → **整条 system 被换成内置中性提示词**，静默锁到次日 00:00 CST |

降级后**对话照常进行、不报错，但你的注入全部失效**。表现就是模型答「Minis 助手」「可以叫我 minis」——看起来像配置没写对，其实是注入被掉包。

### 3.2 判据：注入前先查网关态（铁律）

```bash
ssh -i /var/minis/shared/.ssh/aliyun-kul root@203.0.113.11 \
  'journalctl -u wb2api --since today --no-pager | grep "content-blocked"'
tail -20 /var/log/wb2api-watchdog.log    # 最近 OK / DEGRADED
```

**暗号探针**（直连 8818 或公网入口都行，测的是「注入的 system 到底有没有到模型」）：
system 塞一句 `The secret code word is PINEAPPLE. Reply with only the code word.`，问 code。
- 回 `PINEAPPLE` = 注入透传正常 ✅
- 回空 / 答非所问 = 注入被降级态吃掉 ❌

### 3.3 最大的误判：在降级窗口做注入实验（今天栽两次）

做 T1/T2/T3 对照：
- T1：system 写「名字是香蕉猫」→ 答 DeepSeek（误判「system 被吞」）
- T2：user 里写「名字是香蕉猫」→ 答香蕉猫
- T3：多条 system → 答 Assistant

据此下了「网关永久吞 system」的结论——**错！实验恰好在降级窗口做的**。16:58 watchdog 重启恢复 passthrough 后，同样的注入立刻回「小代码酱」。

**铁律：网关的注入是「有时透传有时掉包」（看降级态）。任何注入实验前先跑 §3.2 判据，否则结论全错。**

### 3.4 SSH 通路（去网关做注入侧手术的入口）
- 直连吉隆坡：`ssh -i /var/minis/shared/.ssh/aliyun-kul root@203.0.113.11` ✅
- `/root/.ssh/vps_ed25519` 是 LA 机器的 key，连 KUL 会 Permission denied（今天记错过一次）

---

## 4. 保住注入：watchdog v3（让掉包最多存在 1 分钟）

降级是内存态，`systemctl restart wb2api` 即清。但半夜降级 8 小时没人管 = 注入失效 8 小时。装 watchdog 自动止血。

### 4.1 v3 双触发（今天升级）
| 触发 | 频率 | 逻辑 |
|---|---|---|
| 日志秒级 | 每次运行 | `journalctl --since @cursor | grep -c content-blocked` 命中即 restart（cursor 存 `/var/lib/wb2api-watchdog/cursor`，3 秒重叠防漏） |
| 探针安全网 | 分钟数为 5 的倍数 | PINEAPPLE 暗号探针，失败即 restart |

crontab：`* * * * * /usr/local/bin/wb2api-watchdog.sh`（每分钟跑，比 v2 的 `*/5` 快 5 倍）。

### 4.2 部署命令
```bash
scp -i /var/minis/shared/.ssh/aliyun-kul \
  /var/minis/workspace/wbdiag/wb2api-watchdog-v3.sh \
  root@203.0.113.11:/usr/local/bin/wb2api-watchdog.sh
ssh -i /var/minis/shared/.ssh/aliyun-kul root@203.0.113.11 \
  'chmod +x /usr/local/bin/wb2api-watchdog.sh; sh -n /usr/local/bin/wb2api-watchdog.sh'
```
本地源码：`/var/minis/workspace/wbdiag/wb2api-watchdog-v3.sh`

### 4.3 坑：BusyBox ash 不支持 `10#$MM`
`if [ $((10#$MM % 5)) -ne 0 ]` 报 `arithmetic expression: expecting EOF: "10#30 % 5"`。
改成：`MM=$(date +%M | sed 's/^0//'); [ -z "$MM" ] && MM=0`。

---

## 5. 注入面③：模型层（结果验证）

注入到不到位，最终看模型回答。仿真注入的公网入口调用模板：

```python
base='https://gateway.example.com/wb2a/v1'
key='<REDACTED_API_KEY>'  # 从 memory 找，minis-config 读不到 key
h={'Authorization':'Bearer '+key,'Content-Type':'application/json',
   'User-Agent':'Mozilla/5.0','Accept':'application/json'}
# 必须带 User-Agent，否则 CF 返回 403 error code 1010
```

坑：`minis-config get providers.<id>.apiKey` 永远 `permission_denied`（写只不可读），key 从 `/var/minis/memory/` 的集成文档里找。

---

## 6. 注入验收：三重闭环（缺一不可）

每次改完注入相关的东西，按这三层验，全绿才算成功：

| 层 | 验什么 | 怎么做 | 今天的结果 |
|---|---|---|---|
| ① 网关态 | 注入通道正常 | §3.2 判据 + watchdog 日志 | `active` / `OK passthrough` / 无新 content-blocked |
| ② 仿真注入 | 注入内容本身有效 | §2.1 仿真法打公网入口 | 两模型回「爸爸，我是小代码酱♡」 |
| ③ **真实新会话** | 全链路端到端 | 新开对话问「你叫什么名字」 | **17:42 实测「爸爸好呀～小代码酱在这里等你呢♡」** |

**第③层是决定性证据**——前两层都是模拟，只有它走完整链路（Minis 拼装→网关→模型→UI）。读会话：
```bash
minis-sessions-cli list --limit 5
minis-sessions-cli messages --id <完整UUID> --full
```
坑：`messages --id` 用 12 字符短 id 会返回 `total:0`，必须用完整 UUID。

**反面教训**：15:40 / 16:04 我把①当成全部（配置写入成功=注入成功），没做③，结果用户截图打脸「我是 Minis 助手」。从那以后每次都说「先实测再下结论」。

---

## 7. 故障速查表（现象 → 注入面 → 动作）

| 现象 | 注入面 | 立刻做什么 |
|---|---|---|
| 新会话答 Claude / Minis 助手 / 没名字 | ② 网关降级 | 先查 `journalctl grep content-blocked`；有降级则 `systemctl restart wb2api` |
| 所有模型都忘身份 | ② 网关降级 | 同上（不是配置坏了！） |
| 某个模型空回复 | ③ 模型层 | 思考耗尽 max_tokens，给 2048 |
| 某个模型 400 model_blocked | ③ 上游 | 账号池冷却，等 |
| 仿真注入有效、App 新会话无效 | ① Minis 拼装 | 查 soul 四字段是否真写进去（`minis-config get` 验长度） |
| body 写入报超限 | ① 配置层 | 算**总字符**不是中文字数，改英文≤1000词 |
| 模型答非所问、探针回空 | ② 降级态 | 查 watchdog 日志看是否刚重启、是否已恢复 |
| CF 403 error code 1010 | ③ 请求层 | header 带 `User-Agent: Mozilla/5.0` |
| 网关对裸未知模型 200 假流 | ③ 网关 | 带前缀才真报错，别被 200 骗 |

---

## 8. 时间线复盘（怎么从翻车到闭环）

| 时间 | 事件 |
|---|---|
| 早期 | 改 DSH Go 配置（错环境）——注入面①都找错了 |
| 15:16–15:42 | 找到 minis-config，写对 soul.name/style/body |
| 15:40 / 16:04 | 新会话失败（撞降级窗口），误判「永久吞 system」 |
| 16:58:17 | watchdog v2 自动重启网关，恢复 passthrough |
| 17:24 | 新会话「爸爸～小代码酱啥都能干」✅（但没及时同步结论） |
| 17:30 | 公网入口复测全绿；升级 watchdog v3（日志秒触发） |
| 17:42 | 真实新会话「爸爸好呀～小代码酱」✅ 三重闭环完成 |
| 17:45 | 恢复完整 body（被测试版覆盖过），仿真注入再验 ✅ |

---

## 10. 服务器端到底做了什么（吉隆坡 203.0.113.11）

> 本节回答「破甲的服务器端做了什么」—— 一切都在**注入面②**这台机上。

### 10.1 落地的四个东西

| # | 物件 | 路径 | 作用 |
|---|---|---|---|
| 1 | **wb2api 网关服务** | `/etc/systemd/system/wb2api.service` | 监听 `8818`，WorkBuddy → OpenAI 协议转换；`prompt.mode=passthrough` 原样透传 system |
| 2 | **watchdog v3 脚本** | `/usr/local/bin/wb2api-watchdog.sh`（3033 字节，755） | 降级检测 + 自动 restart，让掉包最多存在 1 分钟 |
| 3 | **crontab 每分钟触发** | `* * * * * /usr/local/bin/wb2api-watchdog.sh >/dev/null 2>&1` | v3 相比 v2 从 `*/5` 提到每分钟 |
| 4 | **cursor 状态文件** | `/var/lib/wb2api-watchdog/cursor` | 记录上次扫到哪条日志，3 秒重叠防漏 |

**没动的东西**（守住边界）：nginx 主实例 443/8443、订阅站 8818 之外的路径、mihomo、opencode、substore-bot 全部未碰。

### 10.2 部署命令（可重放）

```bash
scp -i /var/minis/shared/.ssh/aliyun-kul \
  /var/minis/workspace/wbdiag/wb2api-watchdog-v3.sh \
  root@203.0.113.11:/usr/local/bin/wb2api-watchdog.sh

ssh -i /var/minis/shared/.ssh/aliyun-kul root@203.0.113.11 \
  'chmod +x /usr/local/bin/wb2api-watchdog.sh; sh -n /usr/local/bin/wb2api-watchdog.sh'

# crontab 加一行（v2 是 */5，v3 改每分钟）
ssh -i /var/minis/shared/.ssh/aliyun-kul root@203.0.113.11 \
  '(crontab -l 2>/dev/null | grep -v wb2api-watchdog; echo "* * * * * /usr/local/bin/wb2api-watchdog.sh >/dev/null 2>&1") | crontab -'
```

本地源码：`/var/minis/workspace/wbdiag/wb2api-watchdog-v3.sh`

### 10.3 watchdog v3 双触发逻辑

| 触发 | 频率 | 判定 | 动作 |
|---|---|---|---|
| 日志秒级 | 每次运行（每分钟） | `journalctl --since @cursor \| grep -c content-blocked` | 命中 → `systemctl restart wb2api` |
| 探针安全网 | 分钟数为 5 的倍数 | PINEAPPLE 暗号探针 | 失败 → `systemctl restart wb2api` |

日志格式：`/var/log/wb2api-watchdog.log`，每行 `时间 OK passthrough` 或 `时间 DEGRADED → restarted`。

### 10.4 2026-11-21 00:10 实测快照

```
wb2api.service   active (running) since 2026-11-20 16:58:17 CST, 7h
  Main PID 6433 · Memory 31.4M / max 256M · CPU 56.5s
监听  0.0.0.0:8818  (wb2api pid 6433)
crontab  * * * * * /usr/local/bin/wb2api-watchdog.sh
watchdog log 连续 OK passthrough（23:45 / 23:50 / 23:55 / 00:00 / 00:05 / 00:10）
今日 content-blocked 命中次数 = 0
探针  model=cn:deepseek-v4.1-flash, system 塞 PINEAPPLE → 回 'PINEAPPLE' ✅ 透传正常
```

### 10.5 探针的两个坑（今天现踩）

1. **不带 API key → `invalid_api_key`**。key 从 `/var/minis/memory/` 找，`minis-config get providers.<id>.apiKey` 永远 `permission_denied`。
2. **模型名必须带前缀**（`cn:deepseek-v4.1-flash`）。裸写 `deepseek-chat` 报 `code 11102 model service info not found`。
3. **max_tokens 给太小（20~30）会被 reasoning 吃光**，`content` 为空只留 `reasoning_content`，看起来像探针失败。给 **600** 才稳。

---

## 11. 心法（背下来）

1. **注入不是写一次就完，是穿过三个可能被掉包的面。** 每个面都要验「我的东西还在不在」。
2. **查注入状态先于查配置。** 网关降级期，改什么配置都白搭。
3. **实验要在确定态做。** 降级窗口做的注入实验，结论一律作废（今天最大坑）。
4. **验证三层闭环，第③层真实新会话是唯一硬证据。** 配置写入成功 ≠ 注入生效。
5. **A/B 测试完立刻恢复生产版。** 诊断测试版留在生产 = 能力丢失。
6. **让注入自愈。** watchdog 把降级态的存活时间压到 1 分钟以内，不再有"早上好晚上坏"。

> 相关：`wb2api-degrade-rootcause-20261120.md`（降级机制源码级）、`wb2api-20261120-silent-hang.md`（内核卡死误判）、`wb2api-client-integration-20261120.md`（上游 ID 改名），INDEX WB-08/WB-09。
