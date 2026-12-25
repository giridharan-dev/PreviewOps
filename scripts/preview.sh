#!/bin/bash
set -euo pipefail
export HOME=/root PATH=$PATH:/snap/bin
ACTION=$1
PR=$2
PORT=$((8000 + PR))
DIR=/opt/previews/pr-$PR

if [ "$ACTION" = "down" ]; then
  if [ -d "$DIR" ]; then
    cd "$DIR"
    docker compose down -v
    rm -rf "$DIR"
  fi
  echo "Removed preview $PR"
  exit 0
fi

IMAGE=$(grep '^IMAGE=' /opt/previewops/.env | cut -d= -f2)
REPO=${IMAGE%:*}
aws ecr get-login-password --region ap-south-1 | docker login --username AWS --password-stdin "${REPO%/*}"

mkdir -p "$DIR" && cd "$DIR"
sed "s/\"80:8000\"/\"$PORT:8000\"/" /opt/previewops/docker-compose.yml > docker-compose.yml
echo "IMAGE=$REPO:$3" > .env
echo "DB_PASSWORD=preview$PR" >> .env
docker compose up -d
curl -fsS --retry 10 --retry-delay 3 --retry-all-errors http://localhost:$PORT/health

TOKEN=$(curl -s -X PUT http://169.254.169.254/latest/api/token -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/public-ipv4)
echo
echo "PREVIEW_URL=http://$IP:$PORT/docs"