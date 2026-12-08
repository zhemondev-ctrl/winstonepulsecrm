#!/usr/bin/env bash
# Removes the model-arena module: a blind LLM voting game that has nothing to do
# with a property CRM and no navigation of its own.
#
# Kept as a script rather than a plain `git rm` list so the reason survives: this is
# the only file that describes what was taken out and why.
set -euo pipefail
cd "$(dirname "$0")/.."

git rm -q -r \
  src/routes/arena.tsx \
  src/routes/api/public/arena \
  src/lib/arena-guard.ts \
  src/lib/arena-rating.ts \
  src/lib/arena.server.ts \
  src/lib/arena-rate-store.server.ts \
  tests/arena-guard.test.ts \
  tests/arena-rating.test.ts \
  tests/arena-wiring.test.ts

echo "removed the arena module"
