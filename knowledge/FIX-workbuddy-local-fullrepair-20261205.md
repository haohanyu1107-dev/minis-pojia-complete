# WorkBuddy 本地 修不了 → 全链修复 — 2026-12-05 10:40

## 症状
Minis 里 Provider「WorkBuddy 本地」发消息报 `Hostname 203.0.113.11 not verified: certificate ...`，或干脆没反应。

## 三个真根因（叠加）

### 1. API Key 是空的（最致命）
`providers.<id>.apiKey` 原来是 `null`，Minis 从没拿到过 key。
上游 key 在 VPS 上：`ssh vps 'python3 -c "import json;print(json.load(open(\"/opt/wb2api/config.json\"))[\"api_key\"])"'`
（当前 `wb2-...` 开头，47 位；比旧记录里的 `irHJ...` 已换过）

### 2. 地址用 IP 直连 → 证书主机名不匹配
`https://203.0.113.11:8443/wb2/v1` 的证书签给 `wb2api.example.com`，IP 访问必然 TLS 报错。
**且**该域名本地 DNS 被劫持到 `198.18.0.216`（保留段），走域名也死。

### 3. 模型条目 modalities 被写成了图片模型（404 的来源）
41 个文本模型的 `modalitiesOverride` = `["image_input","pdf_input","image_output"]`，
**没有 `text_output`** → Minis 判成图片模型 → 请求打到 `/v1/images/generations` → `404 page not found`。
这就是「看着像连上了，一说话就 404」的元凶。

## 修法（逐条）

```sh
P=<provider-id-primary>-c4dd-44ec-9fee-649b468226ad
# 1) 地址：洛杉矶直连（TCP 8818，1.5s）
echo '"http://203.0.113.12:8818/v1"' > /tmp/u.json
minis-config set providers.$P.customBaseURL --file /tmp/u.json
# 2) key
python3 -c 'import json;json.dump(open("/tmp/k.txt").read().strip(),open("/tmp/k.json","w"))'
minis-config set providers.$P.apiKey --file /tmp/k.json
# 3) 模态（每个文本模型都跑一遍）
echo '["text_input","text_output"]' > /tmp/mod.json
minis-config set "models.$P/global:glm-5.3-flash.modalitiesOverride" --file /tmp/mod.json
# 4) 加进 Agent Loop 白名单（不加就报 not visible to the agent）
minis-config get defaults.agentLoopEntries   # 取出 → python 追加 → set 回去
```

## 入口健康表（2026-12-05 10:35 实测）

| 入口 | 状态 |
|---|---|
| `http://203.0.113.12:8818/v1` 洛杉矶直连 | ✅ 1.54s，**现用** |
| `http://203.0.113.20:58636/v1` Oracle 中转 | ✅ 1.42s，备用 |
| `https://203.0.113.11:8443/wb2/v1` 阿里云 | ❌ TCP 通但 TLS/HTTP 全超时（nginx/上游死） |
| `https://wb2api.example.com:8443/...` 域名 | ❌ DNS 劫持到 198.18.0.216 |
| `https://gateway.example.com/wb2a/v1` 老入口 | ❌ 504 |

## 模型状态

- **可用（14 个，全部实测出字）**：global:deepseek-v4.1-flash / -sg、glm-5.3-flash、glm-5.2、glm-5.3、
  minimax-m3.1-flash、fast-model、balanced-model、hy4flash-free、cn:glm-5.3-flash、cn:deepseek-v4.1-flash、
  cn:minimax-m3.1-flash、cn:space-bunny、cn:step-5
- **移除出白名单**：`global:hy3`（6 个账号冷却到 14:11）、`global:auto-chat`（网关隐藏）、
  `cn:hy3`（personal_free_user 不允许）
- `cn:step-5-preview` 上游已改名 `cn:step-5`，已补建条目并换进模型组

## 判据（下次照这个查）

1. 报 `Hostname x.x.x.x not verified` → 地址用了 IP 但证书是域名的，换 IP 直连 HTTP 或改 DNS
2. 报 `404 page not found` + 提示「image model」→ **modalities 缺 text_output**，不是网络问题
3. 报 `not visible to the agent` → `defaults.agentLoopEntries` 没加，`minis-config get models` 里加完还要加白名单
4. 报 `invalid_api_key` → 从 VPS `/opt/wb2api/config.json` 取现 key
5. 排查顺序：`curl /v1/models` 拿 401=服务活着 → 带 key 拿 200=key 对 → 再查 Minis 配置
