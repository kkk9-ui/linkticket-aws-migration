#!/bin/bash
set -euo pipefail

APP_DIR="/home/ec2-user/linkticket-app"
CONF="$APP_DIR/deploy/gunicorn_aws.conf.py"
ENV_FILE="$APP_DIR/.env"
REGION="ap-northeast-2"
SECRET_ID="linkticket/app-db-v2"

# Verify required files
test -f "$CONF"
test -f "$ENV_FILE"

# Configure Gunicorn for dynamically assigned private IP
sed -i 's/10\.0\.12\.242:8082/0.0.0.0:8082/g' "$CONF"
sed -i 's/^GUNICORN_BIND=.*/GUNICORN_BIND=0.0.0.0:8082/' "$ENV_FILE"

# Retrieve DB password from Secrets Manager
DB_PASSWORD=$(aws secretsmanager get-secret-value \
  --secret-id "$SECRET_ID" \
  --region "$REGION" \
  --query SecretString \
  --output text)

# Update DB_PASSWORD in the environment file
ENV_FILE="$ENV_FILE" DB_PASSWORD="$DB_PASSWORD" python3 - <<'PY'
import os
from pathlib import Path

path = Path(os.environ["ENV_FILE"])
password = os.environ["DB_PASSWORD"]

lines = path.read_text().splitlines()
updated = False

for i, line in enumerate(lines):
    if line.startswith("DB_PASSWORD="):
        lines[i] = "DB_PASSWORD=" + password
        updated = True

if not updated:
    raise RuntimeError("DB_PASSWORD not found")

path.write_text("\n".join(lines) + "\n")
PY

chmod 600 "$ENV_FILE"
unset DB_PASSWORD

# Start Gunicorn
systemctl daemon-reload
systemctl enable linkticket-gunicorn
systemctl restart linkticket-gunicorn

# Verify service
systemctl is-active --quiet linkticket-gunicorn
