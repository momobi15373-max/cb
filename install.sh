#!/bin/bash
set -e

GOST_VERSION="3.0.0-rc10"
GOST_URL="https://github.com/go-gost/gost/releases/download/v${GOST_VERSION}/gost_${GOST_VERSION}_linux_amd64.tar.gz"
GOST_BIN="/usr/local/bin/gost"
GOST_USER="wdxy6688"
GOST_PASS="wdxy6688"
GOST_PORT="443"

if [[ $EUID -ne 0 ]]; then
   echo "需要 root 权限"
   exit 1
fi

echo "下载 GOST..."
cd /tmp && wget -q "$GOST_URL"

echo "解压..."
tar -xzf gost_${GOST_VERSION}_linux_amd64.tar.gz

echo "安装..."
mv gost "$GOST_BIN" && chmod +x "$GOST_BIN"

echo "验证..."
$GOST_BIN -V

echo "配置防火墙..."
iptables -I INPUT -p tcp --dport "$GOST_PORT" -j ACCEPT 2>/dev/null || true

echo "创建服务..."
cat > /etc/systemd/system/gost.service << EOF
[Unit]
Description=gost proxy
After=network.target

[Service]
Type=simple
ExecStart=$GOST_BIN -L "socks5+tls://${GOST_USER}:${GOST_PASS}@:${GOST_PORT}"
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable gost
systemctl start gost

echo "完成！"
systemctl status gost
