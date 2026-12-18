## 2026-11-10 dsh-Go 客户端接入 WorkBuddy 本地桥（配置类，全绿）

**目标**：把 Minis 的「WorkBuddy 本地」渠道（阿里云 wb2api 桥）配置到手机上的 dsh-Go 客户端（`ccch1mneyyy/dsh-Go`，包名 `io.github.ccch1mneyyy.dsh_app`，DSH 0.2.2-rc.1）。

**落地坐标（写死）**：
- 入口：`https://gateway.example.com/wb2a/v1`（WB-04 回源口，443 走老 VPS；`/wb2a/` ≠ `/wb2/`，后者是另一套服务另一套凭据）
- 协议：`openai-completions`（**WB-03 老坑**：`Responses` / `/v1/responses` 在 wb2api 是 404，禁用）
- Base URL 填到 `/v1` 为止：源码 `app/lib/state/providers_state.dart::normalizeBaseUrl` 只去尾斜杠，OpenAI 协议保留路径；客户端自行接 `/models` 与 `/chat/completions`
- 模型：`GET /v1/models` 实拉 32 个，剔除 2 个 image/video 后落 30 个文本模型（`cn:deepseek-v4-flash`、`cn:hy3`、`global:hy3` …）
- Key：从 `/opt/wb2api/run/config.json` 的 `api_key` 取（47 字符）；不带 key / 错误 key 都是 401，属正常鉴权

**做法（可复用）**：生成 dsh-Go 的 Profile 分享码一键导入渠道定义，再在 UI 里补 Key。
1. 源码取自 `https://codeload.github.com/ccch1mneyyy/dsh-Go/zip/refs/heads/main`（356MB，含 vendor runtime）。
2. 分享码格式（`app/lib/share_code/share_codec.dart`）：`dshgo://share/profile?p=<code>`；`<code> = base64url(raw-deflate(json)).rstrip('=') + '.' + base64url(sha256(json)[:6]).rstrip('=')`；`zlib.compressobj(level=9, wbits=-15)`；JSON 精简分隔符。
3. Profile JSON（`app/lib/share_code/share_models.dart`）：`{"v":1,"kind":"profile","name":"WorkBuddy 本地","settings":{"llm-pi-ai":{"providers":{"custom-workbuddy":{"displayName":"WorkBuddy 本地","api":"openai-completions","baseURL":"https://gateway.example.com/wb2a/v1","apiKeyEnv":"CUSTOM_WORKBUDDY_API_KEY","models":[{"id":...,"name":...,"contextWindow":...,"maxTokens":...}]}}}}}`。
4. **分享码按设计不含密钥**（`settings_sanitizer.dart` 的 `isSecretFieldName` 剥 `apiKey`；`apiKeyEnv` 只留变量名），导入后渠道显示「缺少 API Key」属预期，必须进 UI 补。
5. 生成脚本与分享码文件：`/var/minis/workspace/gen_dshgo_share.py`、`/var/minis/workspace/dshgo-workbuddy-share.txt`（880 字符 code）。生成后必须做解码回环自测（checksum / JSON / 字段 / 模型数）。
6. 手机侧流程：`android-open "dshgo://share/profile?p=..."` → 导入面板勾「设置」→「导入 1 项」→「完成」→ 侧栏「设置」→「模型」→ 点「WorkBuddy 本地」→「编辑」→ API Key 字段点「粘贴」（`android-clipboard set` 先写 Key）→「保存」→「测试连接」。
7. **深链 `dshgo://open/models` 无效**（`app/lib/links/page_links.dart` 的 `open/` host 只对 App 内部 guide 链接生效），从侧栏「设置 → 模型」进渠道页。

**验证（端到端全绿）**：
- 渠道页：`5 个渠道` 新增「WorkBuddy 本地」，保存 Key 后状态 `可用 · gateway.example.com`
- 详情：`模型 30` / `协议 OpenAI` / `API Key 已保存` / `测试连接 → 连接正常 · 列出 32 个模型`
- 服务端侧：`/wb2a/v1/models` 带 key 200、无 key 401、`/v1/chat/completions` 非流 200 出字、流式 SSE 正常、`/v1/responses` 404（再次确认 WB-03）

**踩坑**：
- 协议选错会全程 404；`baseURL` 漏 `/v1` 客户端会请求到 `/models` 而服务端只挂 `/wb2a/v1/models`。
- 手机前台在 Minis 时 `android-clipboard get` 受 Android 10+ 限制；用 `set` 写入即可，`get` 不必读。
- `android-a11y-cli input key` 只认 `BACK/HOME/RECENTS/NOTIFICATIONS` 这类名字，不认 `KEYCODE_HOME`。
- 分享码导入后按钮文字从「导入」变「导入 1 项」才点得动；先勾设置项再点。
