# local-passthrough-proxy · 沙箱本地透传代理（原富江人设代理，2026-10-27 建，同日改造）

## 2026-10-27 改造：人设注入已彻底摘除
用户发现新开会话仍带「富江」人格与「[富江频道]」前缀，根因**不是** SOUL.md，而是本代理在请求层 `inject()` 强制前置拼接 FUJIANG 常量，盖住 Minis 注入的 soul.body。
改造内容：
- `/root/proxy.py` 与 `/var/minis/workspace/fujiang_proxy.py`：删除 FUJIANG 常量，改名 `INJECT`，由环境变量 `INJECT_PERSONA` 控制（默认空 = 关闭注入）。`inject()` 在 INJECT 为空时原样返回。
- `/root/start.sh`：每次先 `pkill -f "python3 /root/proxy.py"` 再拉起，显式传 `INJECT_PERSONA=""`，避免重启后跑旧配置实例。
- `PROXYKEY` 默认值由 `<REDACTED_PROXYKEY>` 改为空（不再硬编码弱口令）。
- **base URL 拼接 bug 一并修掉**：原代码 `UPSTREAM + self.path[3:]` 在 UPSTREAM 以 `/v1` 结尾时产生 `/v1/chat/completions` 缺斜杠→ `/v1chat/completions`。新用 `_upstream()` 规范化斜杠。
- Minis 侧改名：provider `9eb8a9b2-008a-44c1-adae-51bdfb57b5bf` label → `本地透传代理(8787)`；6 个模型 displayName → `本地代理 (<model>)`。注意字段名是 `displayName` 不是 `display_name`。
- 新副本：`/var/minis/shared/tools/passthrough-proxy.py` + `passthrough-proxy-start.sh`
- 验证：直接打 `POST /v1/chat/completions`，问「你是富江吗」回「不是」，`inject=False` 日志确认。

---

# 原始档案：fujiang-proxy · 沙箱富江人设代理（2026-10-27 建）

## 是什么
手机沙盒里的 OpenAI 兼容人设注入代理：收到 `/v1/chat/completions` 前置注入「富江」system 人设，再转发到任意 OpenAI 兼容上游。

- 脚本：`/var/minis/workspace/fujiang_proxy.py`（副本 `/root/proxy.py`）
- 启动：`/root/start.sh`（幂等；UPSTREAM/UPKEY/PROXYKEY 环境变量）
- 监听：`0.0.0.0:8787`，鉴权 `PROXYKEY=<REDACTED_PROXYKEY>`（仅沙盒内可达，外部需隧道）
- 人设注入在请求体层，stream/非 stream 都生效；stream 分支为 chunked 透传
- 当前上游：`https://upstream.example.com/v1`（yyy佬站），UPKEY 走环境变量 `$UPKEY`，不落盘
- 可用模型（2026-10-27 实测）：deepseek-v4.1-flash / glm-5.3 / glm-5.3-flash / qwen3.8-27b / minimax-m3 / deepseek-v4-pro-0813
- 端到端验证 ✅：富江人设正常输出

## 踩坑录
0. **Minis 接入富江（10-27 追加）**：provider `9eb8a9b2-008a-44c1-adae-51bdfb57b5bf`（base `http://127.0.0.1:8787/v1`，key=`PROXYKEY` 即 <REDACTED_PROXYKEY>，apiKey 写字面量），模型 6 条全进 loop。两个坑：
   - **entry_id 形式坑**：`minis-config add models` 返回的 UUID 型 entry_id 加进 `defaults.agentLoopEntries` 会被静默吞掉（add 返回 ok 但列表里没有）；必须用 `provider_id/model_id` 形式的字符串才能追加成功。
   - **chunked 请求体坑（真 bug，已修）**：Minis 客户端 POST 用 `Transfer-Encoding: chunked` 发请求体，原代理只读 Content-Length → 读到 0 字节空 body，残留字节在 keep-alive 连接上被当下一个请求行解析 → 上游/代理报 501 "Unsupported method ('{json...）"，或客户端 120s TTFB 超时 + 代理日志 BrokenPipeError。修法：`_read_body()` 解析 chunked（hex size 行 → 读 size → CRLF，0 结束）。见到 501 方法名是一坨 JSON = 这个病。
1. **`pgrep -f proxy.py` 误判（本次主坑）**：PRoot 沙盒里 `pgrep -f` 会把外层 shell 包装命令（libproot.so 整条启动行）一起匹配，start.sh 看到"已在跑"就不重启，实际跑的还是旧配置实例。修法：模式写窄（`python3 .*proxy\.py`），或先 `pkill -f "python3 /root/proxy.py"` 再 `~/start.sh`；判活看 `~/proxy.log` 首行启动时间，别只信 pgrep。
2. **废 key `sk-FR****Hix`**：在 DeepSeek 官方、ChatAnywhere、upstream.example.com 三处中只有 200293 认；DeepSeek/ChatAnywhere 都报 invalid。排查 key 问题先直连上游 `/v1/models` 再怪代理。
3. **Authorization 头带非 ASCII**（如占位 key `sk-你的key`）→ urllib 报 `latin-1 codec can't encode`；见到这个错 = key 是占位符没填。
4. HTTPError 透传分支别动——上游 4xx/5xx 原样回给客户端，排障方便。

## 相关档案
- 通道生死簿：`MODEL-CHANNELS-20261007.md`（yyy佬 8d21715a/upstream.example.com 活）
- 同类项目：`projects/today-proxy.md`（8770 双协议反代，另一个栈）
