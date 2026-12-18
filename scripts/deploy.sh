#!/bin/bash
set -e

IMAGE_TAG="$1"
IMAGE="ghcr.io/bsb00/task5-3-github-actions-deployment:$IMAGE_TAG"
STATE_DIR="/home/azureuser/task53-deployment"

mkdir -p "$STATE_DIR"

PREVIOUS=$(cat "$STATE_DIR/current" 2>/dev/null || true)

echo "Pulling new image: $IMAGE"
sudo docker pull "$IMAGE"

sudo docker rm -f task53-node-app 2>/dev/null || true

sudo docker run -d \
  --name task53-node-app \
  --restart unless-stopped \
  -p 3000:3000 \
  "$IMAGE"

echo "Checking application health..."

for i in {1..10}; do
  if sudo docker exec task53-node-app node -e "require('net').connect(3000,'127.0.0.1').on('connect',function(){process.exit(0)}).on('error',function(){process.exit(1)})"; then
    echo "$PREVIOUS" > "$STATE_DIR/previous"
    echo "$IMAGE" > "$STATE_DIR/current"
    echo "Deployment successful: $IMAGE"
    exit 0
  fi
  sleep 3
done

echo "Health check failed. Starting rollback..."
sudo docker rm -f task53-node-app 2>/dev/null || true

if [ -n "$PREVIOUS" ]; then
  sudo docker run -d \
    --name task53-node-app \
    --restart unless-stopped \
    -p 3000:3000 \
    "$PREVIOUS"
  echo "Rollback restored: $PREVIOUS"
else
  echo "No previous version available."
fi

exit 1
