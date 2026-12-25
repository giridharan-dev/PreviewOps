#!/bin/bash
set -euo pipefail
export HOME=/root PATH=$PATH:/snap/bin
TAG="$1"
cd /opt/previewops

OLD=$(grep '^IMAGE=' .env | cut -d= -f2)
REPO=${OLD%:*}
aws ecr get-login-password --region ap-south-1 | docker login --username AWS --password-stdin "${REPO%/*}"

sed -i "s|^IMAGE=.*|IMAGE=$REPO:$TAG|" .env
if docker compose up -d && curl -fsS --retry 10 --retry-delay 3 --retry-all-errors http://localhost/health; then
  echo "Deployed $TAG"
else
  sed -i "s|^IMAGE=.*|IMAGE=$OLD|" .env
  docker compose up -d
  echo "Failed, rolled back"
  exit 1
fi