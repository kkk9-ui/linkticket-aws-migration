#!/bin/bash
set -euo pipefail

# LINKTICKET WEB-2 Bootstrap
# Amazon Linux 2023

exec > >(tee /var/log/linkticket-web2-bootstrap.log) 2>&1

echo "[1/6] Installing packages"
dnf install -y nginx amazon-efs-utils

echo "[2/6] Creating directories"
mkdir -p /nfs-storage
mkdir -p /var/www/linkticket

echo "[3/6] Configuring EFS"

EFS_ID="fs-0de5074069e0c7a8c"
ACCESS_POINT="fsap-0f6a860eae4a421ab"

FSTAB_ENTRY="${EFS_ID}:/ /nfs-storage efs _netdev,noresvport,tls,accesspoint=${ACCESS_POINT},nofail 0 0"

if ! grep -Fq "${EFS_ID}:/ /nfs-storage efs " /etc/fstab; then
    echo "$FSTAB_ENTRY" >> /etc/fstab
fi

mountpoint -q /nfs-storage || mount /nfs-storage

echo "[4/6] Checking EFS"
findmnt -T /nfs-storage
test -d /nfs-storage/performances

echo "[5/6] Configuring Nginx"
cp /etc/nginx/nginx.conf /etc/nginx/nginx.conf.original

cat <<'NGINX_MAIN_B64' | base64 -d > /etc/nginx/nginx.conf
__NGINX_MAIN_BASE64__
NGINX_MAIN_B64

cat <<'NGINX_SITE_B64' | base64 -d > /etc/nginx/conf.d/linkticket.conf
__NGINX_SITE_BASE64__
NGINX_SITE_B64

nginx -t


echo "[6/6] Enabling Nginx"
systemctl enable --now nginx

echo "WEB-2 base bootstrap completed"