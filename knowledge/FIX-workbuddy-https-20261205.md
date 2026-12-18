# FIX-workbuddy-https-20261205 — 给 wb2api 上 HTTPS

**目标**：把 Minis 的「WorkBuddy 本地」从明文 HTTP 换成 HTTPS，不再裸奔 API Key。

## 最终配置

- 地址：`https://gateway.example.com:18443/v1`
- 上游：洛杉矶 VPS `203.0.113.12:8818`（wb2api，HostPapa / AS36352）
- 证书：Let's Encrypt（acme.sh dns_cf），2027-02 到期，每 60 天自动续 + `systemctl reload nginx`
- 备用（明文，仅应急）：`http://203.0.113.12:8818/v1`

## 一路上踩的五个坑（按出现顺序）

### 1. 域名 DNS 指着已经死掉的阿里云
`wb2api.example.com` 的 A 记录还是 `203.0.113.11`（阿里云，8443 被 xray 占成 127.0.0.1，公网没人接）。
手机 `--resolve` 到它握手拿到的是别的机器的自签证书（`kul.example.com`）。
→ 改 A 记录指向 `203.0.113.12`。

### 2. 443 端口被运营商/链路明文切断
TCP 能连，TLS 握手直接 RST（`unexpected eof while reading`）。
→ 换成 `18443`（VPS 上本来就给 mmwx-panel 用着，说明这条路能走）。

### 3. 本地 DNS 被劫持
手机 `/etc/resolv.conf` 指向 `198.18.0.2`，把 `wb2api.example.com` 解析成 `198.18.0.216`（保留段）。
→ `/etc/hosts` 钉死 `203.0.113.12`。

### 4. **机场按 SNI 域名拦截（最坑的一条）**
走代理访问 `wb2api.example.com:18443` 必挂，但：
- `--resolve` 直连同一个 IP 同一个端口 → 200
- SNI 换成 `www.baidu.com` / `random.example.com` 打同 IP → 404（nginx 正常响应，说明 TLS 通了）
- `203.0.113.12` 裸 IP 走代理 → 404

**结论：机场的规则里 `wb2api.example.com` 这个 SNI 被 RST 了。**
→ 新建 `gateway.example.com`（A → 203.0.113.12，CF DNS only），单独签证书。
`wb2.*` 走代理实测 200 / 1.0s，证书 `Verify return code: 0`。

### 5. `global:auto-chat` 上游已隐藏
`model is hidden by gateway configuration`，上游关的，客户端改不了。
→ 已从 Agent Loop 白名单移除。

## VPS 上的落点

```
/etc/nginx/conf.d/wb2api-https.conf
  listen 18443 ssl (default_server)
  server_name gateway.example.com wb2api.example.com
  location / → proxy_pass http://127.0.0.1:8818
  proxy_buffering off; proxy_read_timeout 600s;   # 流式必需
/etc/nginx/certs/gateway.example.com.{pem,key}
```

## 判据（下次再坏直接照这个查）

| 症状 | 真因 |
|---|---|
| `unexpected eof while reading` + TCP 通 | 端口被切（443）**或** SNI 被机场拦 |
| 换 SNI 打同 IP 能通 | 一定是 SNI 拦截，换域名 |
| 握手拿到别家自签证书 | DNS 指错机器 |
| `Verify return code: 18` | 自签证书，不是 LE |
| `connection closed`（Minis 侧） | 同上，先看是不是 SNI 拦截 |
| `model is hidden by gateway` | 上游关的，移除即可 |

## 实测结果

14 个模型 HTTPS 全部出字；延迟 0.9~1.4s；流式 `data:` 分块正常。
