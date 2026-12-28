#!/usr/bin/env bash
# LSCAN — cài đặt một lần trên VPS Linux đang có sẵn nginx.
# CHỈ THÊM MỚI, KHÔNG SỬA site/container/file nào đang có (kể cả keno.id.vn).
# Thêm: container anisette-v3 (127.0.0.1:6969) + file nginx mới cho subdomain mới
#       + cert Let's Encrypt riêng + thư mục tĩnh /var/www/lscan/scan.
#
# Dùng: sudo bash deploy/vps_setup.sh <subdomain> <email>
set -euo pipefail

SUB="${1:?usage: vps_setup.sh <subdomain> <email>}"
EMAIL="${2:?usage: vps_setup.sh <subdomain> <email>}"
SITE="lscan-${SUB}"
WWW="/var/www/lscan"
NGINX_AVAIL="/etc/nginx/sites-available/${SITE}"
NGINX_ENABLED="/etc/nginx/sites-enabled/${SITE}"

command -v docker >/dev/null || { echo "docker chưa cài"; exit 1; }
command -v nginx >/dev/null || { echo "nginx chưa cài"; exit 1; }

if [ -e "${NGINX_AVAIL}" ] || [ -e "/etc/nginx/conf.d/${SITE}.conf" ]; then
  echo "Đã có cấu hình cho ${SUB} — dừng để tránh ghi đè."
  exit 1
fi

# 1) Anisette v3 server: chỉ nghe loopback, volume riêng
docker volume inspect anisette-v3_data >/dev/null 2>&1 || docker volume create anisette-v3_data
if ! docker ps -a --format '{{.Names}}' | grep -qx anisette-v3; then
  docker run -d --restart always --name anisette-v3 \
    -p 127.0.0.1:6969:6969 \
    -v anisette-v3_data:/home/Alcoholic/.config/anisette-v3/lib/ \
    dadoum/anisette-v3-server
fi

# 2) Thư mục tĩnh
mkdir -p "${WWW}/scan"
cat > "${WWW}/scan/servers.json" <<EOF
{"servers":[{"name":"lscan","address":"https://${SUB}"}]}
EOF

# 3) File nginx MỚI (không đụng file cũ)
cat > "${NGINX_AVAIL}" <<EOF
# LSCAN — site thêm mới, cô lập. Không sửa các vhost khác.
server {
    listen 80;
    listen [::]:80;
    server_name ${SUB};

    location /scan/ {
        alias ${WWW}/scan/;
        add_header Cache-Control "no-cache";
    }

    location / {
        proxy_pass http://127.0.0.1:6969;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_read_timeout 300s;
    }
}
EOF
ln -sf "${NGINX_AVAIL}" "${NGINX_ENABLED}"
nginx -t
systemctl reload nginx

# 4) Cert riêng cho subdomain (certbot tự thêm khối 443 vào file mới này)
certbot --nginx -d "${SUB}" --non-interactive --agree-tos -m "${EMAIL}" --redirect

echo "Xong:"
echo "  Anisette: https://${SUB}/"
echo "  Danh sách anisette cho SideStore: https://${SUB}/scan/servers.json"
echo "  Source SideStore: https://${SUB}/scan/source.json"
