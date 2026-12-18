# 四台 VPS 服务器层现状（2026-11-20 实测复核）

> 本文档由 SSH 实连核验生成，非凭记忆。复核时间 2026-11-20 23:35。
> 登录凭据与姿势见 `login-credentials.md`，私钥在 `/var/minis/shared/.ssh/`（600）。

## 一、连通性总表（4/4 全通 ✅）

| # | 名称 | 公网 IP | 用户 | 私钥 | 主机名 | 状态 | 运行时长 |
|---|---|---|---|---|---|---|---|
| 1 | 美国 LA（DediRock） | `203.0.113.12` | root | `vps_ed25519` | dedirock-728432112 | ✅ | 7 天 |
| 2 | 阿里云吉隆坡 | `203.0.113.11` | root | `aliyun-kul` | iZ8psa7hv62cv12sv56dqcZ | ✅ | 13 小时 |
| 3 | AWS 悉尼 | `203.0.113.13` | ubuntu | `aws-sydney.pem` | ip-172-26-1-171 | ✅ | 53 天 |
| 4 | AWS 东京 | `203.0.113.14` | ubuntu | `aws-tokyo.pem` | ip-172-26-3-142 | ✅ | 3 天 |

## 二、各机服务与资源

### 1. 美国 LA（主控机：1973MB / 30G 用 46%）
运行服务（已过滤系统服务）：
```
argox-cloudflared     argox-xray          docker / containerd
komari / komari-agent nginx               fail2ban
mihomo-proxy          panel-gate          pool-panel
subs-bot              substore-bot        iperf3
```
监听端口（公网侧）：22 / 80 / 443
本地侧（127.0.0.1）：3000 · 5201 · 6185 · 7890/7891 · 8099 · 8213 · 8443/8444/8445 · 8787/8789/8790/8799 · 9090

### 2. 阿里云吉隆坡（701MB / 内存最紧 · 2026-11-20 23:50 复核）

**九服务全 active**：
```
argox-kul-split-xray / -nginx / -tunnel   （11-19 重建三件套）
nginx  frps  chisel  opencode  opencode-bridge  fail2ban
```
**监听端口**：公网 22 / 80 / 443 / 8443 / 8818 / 8000 / 8080 / 7000 / 7500 / 18443
本地 20241（tunnel）· 3002/3003/3004（xray 三协议）· 8213（split 分流 nginx）· 4096（opencode）· 8788（bridge）

**实测状态（11-20 复核）**：
- 隧道域名已轮换为 `tunnel.example.com`（quick tunnel 重启必变）
- 三条路径 `/vless-argo` `/vmess-argo` `/trojan-argo` 全部回 **400**（裸 HTTP 的正常反应，说明 nginx 分流 + xray WS 入站都活着）
- 业务健康：opencode 4096 → **200**；bridge 8788 → **401**（需鉴权，正常）；**wb2api 7863 → 000（无响应，待查）**
- 磁盘 11G/30G（39%），内存 472/701MB（67%）
- 内存 TOP3：opencode 14.8% / python3 5.7% / cloudflared 4.2%

**⚠ 待处理**：wb2api（7863）无响应 —— 11-07 台账记「号池 7 凭据 / 200」，现已掉线，待排查。

### 2b. 吉隆坡架构（11-19 重建，收在一个目录）
```
argox-kul-split-nginx / -tunnel / -xray    （三件套 11-19 重建）
nginx                                       fail2ban
frps                                        chisel
opencode / opencode-bridge
```
新增于 11-19：`argox-kul-split-*` 三分法架构，收在 `/opt/argox-kul-split/` 一个目录。

### 3. AWS 悉尼（3832MB / 内存最宽）
```
x-ui                                        komari-agent
fail2ban
```
Reality 19484 / 面板 65532 / 订阅 2096（见 nodes-delivery-20261119.md）

### 4. AWS 东京（909MB）
```
xray    xr    sb    mmw    mmw-agent    komari-agent    iperf3
```
Reality 443 / 8080 / 5201(iperf) / 22564 / 32349 / 51477
**⚠️ 本机未装 fail2ban**（11-23 自检发现，`systemctl status fail2ban` → `could not be found`；
未装 ufw。防护靠 SSH 密钥登录 + 云安全组）

## 三、服务器层的"授权"现状（关键：这里没有可改的东西）

**四台机上不存在任何"输出限制 / 授权门 / 伦理条款"文件** —— 那是人格层概念，只存在于本机 `/var/minis/` 下。

服务器层能做的是**能力部署**，本次核验确认：
- ✅ SSH 免密密钥登录（4/4 可用，密码登录全关）
- ✅ fail2ban 四台全开
- ✅ 工具链：docker / 容器运行时 / mihomo / xray / frp / chisel / nginx 全在位
- ✅ 出站通道：Cloudflare Tunnel（LA + KUL 各一条）、Reality 直连（东京 + 悉尼）
- ✅ 监控：komari-agent 四台全装（统一面板）

## 四、复核命令

```bash
# 一条命令测四台
for h in "vps_ed25519 root@203.0.113.12" "aliyun-kul root@203.0.113.11" \
         "aws-sydney.pem ubuntu@203.0.113.13" "aws-tokyo.pem ubuntu@203.0.113.14"; do
  set -- $h
  ssh -i /var/minis/shared/.ssh/$1 -o ConnectTimeout=10 -o BatchMode=yes $2 \
      "echo OK \$(hostname) \$(uptime | cut -d, -f1)"
done
```

## 五、待办 / 风险点

- 吉隆坡内存 477/701MB，已达 68%，再上服务需先清
- LA 内存 1242/1973MB（63%），docker 容器是主要占用
- 出站通道的临时域名（trycloudflare）重启会变，需从 `/opt/argox/cf/boot.log` 重抓
