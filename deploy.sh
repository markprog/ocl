#!/bin/bash
# Deploy OpenClaw to production server
# Usage: ./deploy.sh

SERVER="root@31.128.45.186"
DEPLOY_DIR="/home/user/web/ocl.svmatrix.com/public_html"

echo "==> Pushing to GitHub..."
git push origin main

echo "==> Deploying to server..."
ssh "$SERVER" bash << 'ENDSSH'
  set -e
  cd /home/user/web/ocl.svmatrix.com/public_html

  echo "==> Pulling latest code..."
  git pull origin main

  echo "==> Installing dependencies..."
  npm install --omit=dev

  echo "==> Restarting OpenClaw gateway..."
  if command -v pm2 &> /dev/null; then
    pm2 restart openclaw 2>/dev/null || pm2 start "npm start" --name openclaw
  else
    echo "WARNING: pm2 not found. Install with: npm install -g pm2"
    echo "Then run: pm2 start 'npm start' --name openclaw && pm2 save"
  fi

  echo "==> Done!"
ENDSSH
