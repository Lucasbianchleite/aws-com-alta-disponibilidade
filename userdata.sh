#!/usr/bin/env bash
# Exemplo de user data para Amazon Linux 2. Configure as variáveis antes de executar.
set -euo pipefail
exec > >(tee -a /var/log/user-data.log) 2>&1

: "${RDS_ENDPOINT:?Defina o endpoint do RDS}"
: "${DB_NAME:?Defina o nome do banco}"
: "${DB_USER:?Defina o usuário do banco}"
: "${DB_PASS:?Forneça a senha por um mecanismo seguro}"
: "${EFS_FS_ID:?Defina o ID do EFS}"
RDS_PORT="${RDS_PORT:-3306}"
EFS_MOUNT="/mnt/efs"
WP_IMAGE="wordpress:6.4.3-php8.2-apache"

yum install -y docker amazon-efs-utils
systemctl enable --now docker
docker info >/dev/null

if ! docker compose version >/dev/null 2>&1; then
  yum install -y docker-compose-plugin
fi
docker compose version >/dev/null

mkdir -p "$EFS_MOUNT" /opt/wordpress
if ! grep -qF "$EFS_FS_ID:/ $EFS_MOUNT " /etc/fstab; then
  printf '%s:/ %s efs _netdev,tls 0 0\n' "$EFS_FS_ID" "$EFS_MOUNT" >> /etc/fstab
fi
mountpoint -q "$EFS_MOUNT" || mount "$EFS_MOUNT"

# A senha não é escrita no compose nem no repositório.
install -m 600 /dev/null /opt/wordpress/db_password
printf '%s' "$DB_PASS" > /opt/wordpress/db_password
unset DB_PASS

cat > /opt/wordpress/compose.yaml <<EOF
services:
  wordpress:
    image: ${WP_IMAGE}
    restart: unless-stopped
    ports:
      - "80:80"
    environment:
      WORDPRESS_DB_HOST: "${RDS_ENDPOINT}:${RDS_PORT}"
      WORDPRESS_DB_NAME: "${DB_NAME}"
      WORDPRESS_DB_USER: "${DB_USER}"
      WORDPRESS_DB_PASSWORD_FILE: "/run/secrets/db_password"
    volumes:
      - "${EFS_MOUNT}:/var/www/html"
    secrets:
      - db_password
secrets:
  db_password:
    file: /opt/wordpress/db_password
EOF

cd /opt/wordpress
docker compose up -d
docker compose ps
