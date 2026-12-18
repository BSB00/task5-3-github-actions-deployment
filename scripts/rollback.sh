#!/bin/bash
set -e

STATE_DIR="/home/azureuser/task53-deployment"
CURRENT=$(cat "$STATE_DIR/current")
PREVIOUS=$(cat "$STATE_DIR/previous")

if [ -z "$PREVIOUS" ]; then
  echo "No previous deployment available."
  exit 1
fi

echo "Rolling back to $PREVIOUS"
sudo docker pull "$PREVIOUS"
sudo docker rm -f task53-node-app 2>/dev/null || true

sudo docker run -d \
  --name task53-node-app \
  --restart unless-stopped \
  -p 3000:3000 \
  "$PREVIOUS"

for i in {1..10}; do
  if sudo docker exec task53-node-app node -e "require('net').connect(3000,'127.0.0.1').on('connect',function(){process.exit(0)}).on('error',function(){process.exit(1)})"; then
    echo "$CURRENT" > "$STATE_DIR/previous"
    echo "$PREVIOUS" > "$STATE_DIR/current"
    echo "Rollback successful."
    exit 0
  fi
  sleep 3
done

echo "Rollback health check failed."
exit 1
