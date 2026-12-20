#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
PORT="${WEB_PORT:-8080}"
if ! command -v node >/dev/null 2>&1; then
  echo 'Node.js 18 以上をインストールしてください。' >&2
  exit 1
fi
echo "Kanicraft 0.2.9 を起動します: http://localhost:${PORT}"
echo '終了するには Ctrl+C を押してください。'
exec node web-server.mjs
