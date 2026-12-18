
#!/usr/bin/env bash

set -euo pipefail

PROJECT_DIR="/home/ubuntu/Interview-AI"
FRONTEND_DIR="/var/www/mern"
EXPECTED_SHA="${1:?Commit SHA is required}"

echo "Starting Interview-AI deployment..."

cd "$PROJECT_DIR"

echo "Checking working directory..."

if [[ -n "$(git status --porcelain)" ]]; then
    echo "Deployment stopped: uncommitted changes found."
    exit 1
fi

echo "Fetching latest code..."

git fetch origin main

if [[ "$(git rev-parse origin/main)" != "$EXPECTED_SHA" ]]; then
    echo "Deployment skipped: a newer commit exists."
    exit 0
fi

git checkout main
git merge --ff-only "$EXPECTED_SHA"

echo "Installing backend dependencies..."

cd "$PROJECT_DIR/Backend"
npm ci --omit=dev

echo "Checking backend syntax..."

node --check src/app.js
node --check server.js

echo "Installing frontend dependencies..."

cd "$PROJECT_DIR/Frontend"
npm ci

echo "Building React application..."

npm run build

test -f dist/index.html

echo "Publishing frontend..."

rsync -a dist/ "$FRONTEND_DIR/"

echo "Restarting backend..."

pm2 restart backend --update-env

echo "Checking backend health..."

curl --fail --silent --show-error \
    --retry 5 \
    --retry-delay 3 \
    --retry-connrefused \
    http://127.0.0.1:3000/api/health

echo "Checking public website..."

curl --fail --silent --show-error \
    --output /dev/null \
    https://aiinterview123.duckdns.org/

echo "Deployment completed successfully!"
