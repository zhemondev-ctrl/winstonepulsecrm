#!/usr/bin/env bash
# Deploy WinFlux on the Hostinger VPS, or roll it back.
#
#   bash deploy/hostinger/deploy.sh            # build the current git HEAD and restart
#   bash deploy/hostinger/deploy.sh --rollback # return to the previous build
#
# What it does NOT do: touch nginx, touch /etc/winflux.env, or open a firewall port.
# Those are one-time steps in README.md, and a deploy script that rewrites them would
# silently undo the TLS block certbot added.
#
# The previous build is kept in $PREV, so --rollback is a directory swap and a restart
# rather than a rebuild. If the new build never finishes, nothing is restarted and the
# old server keeps answering.
set -euo pipefail

BRANCH="${BRANCH:-main}"
APP_DIR="${APP_DIR:-/opt/winflux/current}"
PREV_DIR="${PREV_DIR:-/opt/winflux/previous}"
SERVICE="${SERVICE:-winflux}"
PORT="${PORT:-4100}"

say() { printf '\n\033[1m%s\033[0m\n' "$*"; }
fail() { printf '\033[31m× %s\033[0m\n' "$*" >&2; exit 1; }

[ -d "$APP_DIR/.git" ] || fail "no git checkout at $APP_DIR (see README.md, step 3)"

if [ "${1:-}" = "--rollback" ]; then
  [ -d "$PREV_DIR/.output" ] || fail "nothing to roll back to at $PREV_DIR"
  say "Rolling back to the previous build"
  sudo systemctl stop "$SERVICE" || true
  sudo rm -rf "$APP_DIR.broken" && sudo mv "$APP_DIR" "$APP_DIR.broken"
  sudo cp -a "$PREV_DIR" "$APP_DIR"
  sudo systemctl start "$SERVICE"
  sleep 3
  sudo systemctl is-active --quiet "$SERVICE" || fail "the restored build did not start; logs: journalctl -u $SERVICE -n 100"
  say "Rolled back. The broken build is still at $APP_DIR.broken"
  exit 0
fi

cd "$APP_DIR"

say "Fetching $BRANCH"
git fetch --depth 1 origin "$BRANCH"
BEFORE="$(git rev-parse --short HEAD)"
git reset --hard "origin/$BRANCH"
AFTER="$(git rev-parse --short HEAD)"
echo "  $BEFORE → $AFTER  $(git log -1 --pretty=%s)"

[ -f /etc/winflux.env ] || fail "missing /etc/winflux.env (README.md, step 2) — the app cannot start without it"

say "Installing dependencies"
npm ci --no-audit --no-fund

say "Building the Node server"
# NITRO_PRESET=node-server is what build:node sets; a plain `vite build` would emit a
# Worker bundle that this machine cannot run.
npm run build:node
[ -f .output/server/index.mjs ] || fail "the build produced no .output/server/index.mjs"

say "Swapping in the new build (the old one is kept for --rollback)"
sudo rm -rf "$PREV_DIR"
sudo cp -a "$APP_DIR" "$PREV_DIR"

say "Restarting $SERVICE"
sudo systemctl restart "$SERVICE"
sleep 3
sudo systemctl is-active --quiet "$SERVICE" || {
  sudo journalctl -u "$SERVICE" -n 40 --no-pager || true
  fail "the server did not start. Old build: $PREV_DIR (bash deploy/hostinger/deploy.sh --rollback)"
}

say "Health"
# The endpoint answers 200 even when a variable is missing, on purpose: the body is
# the diagnosis. So read the body instead of trusting the status code.
BODY="$(curl -fsS "http://127.0.0.1:$PORT/api/public/health" || true)"
[ -n "$BODY" ] || fail "the server is up but /api/public/health did not answer — check nginx and NITRO_PORT"
echo "  $BODY"
case "$BODY" in
  *'"ok":true'*) echo "  all three database values are present" ;;
  *) printf '\033[33m! The app is running but a database value is missing.\033[0m\n'
     printf '\033[33m  Sign-in will fail until /etc/winflux.env is complete, then: sudo systemctl restart %s\033[0m\n' "$SERVICE"
     ;;
esac

say "Done — $AFTER is live on http://127.0.0.1:$PORT"
echo "Public check from any machine:  node scripts/verify-live.mjs"
