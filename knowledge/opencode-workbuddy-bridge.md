# 2026-10-29 OpenCode 桥接接入 WorkBuddy

## 结论
1. OpenCode Console 免费层已按客户端身份封禁，换账号无效。serve 直发也返回 `Free usage limit reached`，只有 CLI 本体放行。
2. 上付费 WorkBuddy provider 后，上游额度同样部分耗尽：只放行部分 `global:*` 模型。
3. 桥接 `/opt/opencode-bridge/server.py` 已改造：支持 `workbuddy/<model_id>` 前缀，按 provider 分流创建会话。

## 关键参数
- 桥接鉴权 key：`/opt/opencode-bridge/api-key`
- serve 密码：`/root/.local/state/opencode/service.json` 的 password 字段
- serve 端口 4096（Basic `opencode:<password>`），桥接端口 8788

## 可用模型（上游实测）
- `workbuddy/global:deepseek-v4.1-flash` 200
- `workbuddy/global:kimi-k2.6` 200
- `workbuddy/global:hy3` 200
- `workbuddy/global:balanced-model` 200
- 不可用（`Model unavailable`）：minimax-m3.1-flash、glm-5.3、glm-5.2、fast-model、kimi-k3、step-5-preview、auto-chat、gpt-6.1-sol

## 数据流
Minis 模型组 `OpenCode VPS`（`1f2a5c33-3278-4702-b49f-48c69df338bd`）→ 4 条 WorkBuddy 模型条目 → provider `<provider-id-primary>-c4dd-44ec-9fee-649b468226ad`

## 修改记录
- 备份 `/opt/opencode-bridge/server.py.bak-20261029`、`/tmp/server.py.orig`
- 部署脚本：`/var/minis/workspace/build_bridge.py`、`build_bridge2.py`、`build_bridge3.py`（在 /tmp 重建 /tmp/server.py.final 后拷入）
- 一次事故：`__pycache__/server.cpython-311.pyc` 时间戳比源码旧，进程加载旧字节码导致改动不生效；部署时必须 `rm -f /opt/opencode-bridge/__pycache__/server.cpython-311.pyc`
- 第二次事故：`removeprefix('opencode/')` 顺序错误，`workbuddy/global:xxx` 被判为未知模型；改为先判前缀再分流，并用 `LOOKUP` 集合比较 `(provider, model)`
