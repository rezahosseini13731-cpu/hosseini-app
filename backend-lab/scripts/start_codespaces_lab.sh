#!/usr/bin/env bash
set -euo pipefail

# Start only the isolated Codespaces lab service.
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

export HOSSEINI_LAB_MODE=1
export HOSSEINI_LAB_DB_PATH="$ROOT_DIR/data/codespaces_test.sqlite3"
export HOSSEINI_LAB_TOKEN="$(python -c 'import secrets; print(secrets.token_hex(32))')"

mkdir -p "$ROOT_DIR/data"
nohup python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 \
  >/tmp/hosseini-backend-lab.log 2>&1 </dev/null &
echo "$!" >/tmp/hosseini-backend-lab.pid
