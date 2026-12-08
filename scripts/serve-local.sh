#!/usr/bin/env bash
# Runs the production build on this machine against the live database.
#
#   npm run build:node && bash scripts/serve-local.sh
#
# Why a script instead of `node .output/server/index.mjs`: the built server reads
# process.env at request time (it is rendered on the server, not inlined at build
# time the way VITE_ values are), so `.env` has to be in the process environment.
# `.env.local` holds the service-role key and is git-ignored, so it is optional —
# without it the CRM still signs in, but the server-side admin routes answer 500.
set -euo pipefail

cd "$(dirname "$0")/.."

PORT="${PORT:-4100}"
HOST="${HOST:-0.0.0.0}"

if [ ! -f .output/server/index.mjs ]; then
  echo "No build found. Run: npm run build:node" >&2
  exit 1
fi

echo "Starting WinFlux on http://localhost:${PORT}"
exec env PORT="$PORT" HOST="$HOST" \
  NODE_ENV=production \
  node --env-file-if-exists=.env --env-file-if-exists=.env.local \
  .output/server/index.mjs
