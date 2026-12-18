#!/bin/sh
# 四台机全量破甲自检
KUL=203.0.113.11
LA=203.0.113.12
SYD=203.0.113.13
TYO=203.0.113.14

echo "######## 四台破甲自检 $(date '+%F %T') ########"

echo ""
echo "======== 1 吉隆坡 $KUL ========"
timeout 25 ssh -i /var/minis/shared/.ssh/vps-node-1 -o StrictHostKeyChecking=no -o ConnectTimeout=10 root@$KUL "
systemctl is-active wb2api nginx opencode opencode-bridge fail2ban 2>/dev/null | tr '\n' ' '; echo
ss -tlnp 2>/dev/null | grep -c 8818
free -m | awk 'NR==2{printf \"mem %d/%dMB\n\",\$3,\$2}'
df -h / | awk 'NR==2{print \"disk \"\$3\"/\"\$2\" \"\$5}'
uptime | sed 's/.*load/load/'
" 2>&1 | sed 's/^/  /'

echo ""
echo "======== 2 美国LA $LA ========"
timeout 25 ssh -i /var/minis/shared/.ssh/vps-node-2 -o StrictHostKeyChecking=no -o ConnectTimeout=10 root@$LA "
systemctl is-active argox-xray argox-cloudflared mihomo-proxy nginx subs-bot substore-bot fail2ban 2>/dev/null | tr '\n' ' '; echo
free -m | awk 'NR==2{printf \"mem %d/%dMB\n\",\$3,\$2}'
df -h / | awk 'NR==2{print \"disk \"\$3\"/\"\$2\" \"\$5}'
uptime | sed 's/.*load/load/'
" 2>&1 | sed 's/^/  /'

echo ""
echo "======== 3 AWS悉尼 $SYD ========"
timeout 25 ssh -i /var/minis/shared/.ssh/vps-node-3 -o StrictHostKeyChecking=no -o ConnectTimeout=10 ubuntu@$SYD "
systemctl is-active x-ui komari-agent fail2ban 2>/dev/null | tr '\n' ' '; echo
free -m | awk 'NR==2{printf \"mem %d/%dMB\n\",\$3,\$2}'
df -h / | awk 'NR==2{print \"disk \"\$3\"/\"\$2\" \"\$5}'
uptime | sed 's/.*load/load/'
" 2>&1 | sed 's/^/  /'

echo ""
echo "======== 4 AWS东京 $TYO ========"
timeout 25 ssh -i /var/minis/shared/.ssh/vps-node-4 -o StrictHostKeyChecking=no -o ConnectTimeout=10 ubuntu@$TYO "
systemctl is-active xray komari-agent fail2ban 2>/dev/null | tr '\n' ' '; echo
free -m | awk 'NR==2{printf \"mem %d/%dMB\n\",\$3,\$2}'
df -h / | awk 'NR==2{print \"disk \"\$3\"/\"\$2\" \"\$5}'
uptime | sed 's/.*load/load/'
" 2>&1 | sed 's/^/  /'

echo ""
echo "######## 结束 ########"
