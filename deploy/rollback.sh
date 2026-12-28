#!/usr/bin/env bash
# LSCAN — gỡ đúng những gì vps_setup.sh đã thêm. Không đụng site khác.
# Dùng: sudo bash deploy/rollback.sh <subdomain>
set -euo pipefail

SUB="${1:?usage: rollback.sh <subdomain>}"
SITE="lscan-${SUB}"

rm -f "/etc/nginx/sites-enabled/${SITE}" "/etc/nginx/sites-available/${SITE}" "/etc/nginx/conf.d/${SITE}.conf"
certbot delete --non-interactive --cert-name "${SUB}" || true
nginx -t && systemctl reload nginx
docker rm -f anisette-v3 || true
docker volume rm anisette-v3_data || true
rm -rf /var/www/lscan
echo "Đã gỡ LSCAN cho ${SUB}"
