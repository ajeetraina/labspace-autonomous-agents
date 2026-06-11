#!/bin/bash
# start-labspace.sh - Launch the "From Approval Loops to Autonomous Agents" Labspace
#
# This labspace runs the Labspace content viewer (port 3030) plus a host
# terminal (ttyd) so you can drive `sbx` on your own laptop. The IDE lets you
# explore the Product Catalog source the autonomous agent works on.
#
# Prerequisites (automatically checked on startup):
#
#   macOS:
#     brew install ttyd
#     brew install docker/tap/sbx
#
#   Linux:
#     sudo apt install ttyd
#     curl -fsSL https://get.docker.com | sudo REPO_ONLY=1 sh
#     sudo apt-get install docker-sbx
#     sudo usermod -aG kvm $USER && newgrp kvm
#
#   If any prerequisite is missing, this script tells you exactly what to
#   install and exits cleanly.

set -e

TTYD_PORT=8085
COMPOSE_FILE="compose.yaml"

# ── Color helpers ──────────────────────────────────────────────
RED='\033[0;31m'; YELLOW='\033[1;33m'; GREEN='\033[0;32m'; NC='\033[0m'
info()  { echo -e "${GREEN}==>${NC} $*"; }
warn()  { echo -e "${YELLOW}WARN:${NC} $*"; }
error() { echo -e "${RED}ERROR:${NC} $*"; exit 1; }

# ── 1. Check ttyd ──────────────────────────────────────────────
if ! command -v ttyd &>/dev/null; then
  echo ""
  echo -e "${RED}ERROR: ttyd not found.${NC}"
  echo ""
  echo "  Install it with:"
  echo "    brew install ttyd          # macOS"
  echo "    sudo apt install ttyd      # Ubuntu/Debian"
  echo ""
  echo "  Then re-run: bash start-labspace.sh"
  exit 1
fi

# ── 2. Check sbx ───────────────────────────────────────────────
if ! command -v sbx &>/dev/null; then
  echo ""
  echo -e "${RED}ERROR: sbx not found.${NC}"
  echo ""
  echo "  Install it with:"
  echo "    brew install docker/tap/sbx          # macOS"
  echo "    winget install -h Docker.sbx         # Windows 11"
  echo ""
  echo "  Or check: https://docs.docker.com/ai/sandboxes/"
  echo ""
  echo "  Then re-run: bash start-labspace.sh"
  exit 1
fi

# ── 3. Ensure sbx is responsive ────────────────────────────────
if ! sbx ls &>/dev/null; then
  error "sbx is installed but not responding. Make sure Docker is running, then try 'sbx ls'."
fi
info "sbx ready: $(sbx version 2>/dev/null | head -1)"

# ── 4. Set CONTENT_PATH (fixes 'empty section between colons') ──
export CONTENT_PATH="${CONTENT_PATH:-$(pwd)}"
info "CONTENT_PATH set to: $CONTENT_PATH"

# ── 5. Validate compose file exists ────────────────────────────
if [ ! -f "$COMPOSE_FILE" ]; then
  error "$COMPOSE_FILE not found. Are you running from the repo root?"
fi

# ── 6. Clear port ──────────────────────────────────────────────
info "Clearing port $TTYD_PORT..."
lsof -ti tcp:$TTYD_PORT | xargs kill -9 2>/dev/null || true
sleep 1

# ── 7. Start ttyd terminal ─────────────────────────────────────
# A host shell embedded as the default terminal tab in the interface.
info "Starting terminal on port $TTYD_PORT..."
ttyd -p $TTYD_PORT --writable --max-clients 4 zsh &
TTYD_PID=$!
sleep 1

if ! lsof -ti tcp:$TTYD_PORT &>/dev/null; then
  error "ttyd failed to start on port $TTYD_PORT"
fi
info "ttyd PID: $TTYD_PID"

# ── 8. Start Labspace ──────────────────────────────────────────
# compose.yaml already `include:`s compose.override.yaml, so one -f is enough.
info "Starting Labspace (compose: $COMPOSE_FILE)..."
docker compose -f "$COMPOSE_FILE" up &
COMPOSE_PID=$!

echo ""
echo "==========================================="
echo "  Labspace ready at http://localhost:3030"
echo "  Web Client tab:       http://localhost:5173"
echo "  Terminal tab:         http://localhost:8085"
echo "  Run: sbx ls, sbx version, sbx run claude ..."
echo "==========================================="
echo ""
echo "Press Ctrl+C to stop"

# ── 9. Cleanup on exit ─────────────────────────────────────────
cleanup() {
  echo ""
  info "Stopping..."
  kill $TTYD_PID 2>/dev/null || true
  docker compose -f "$COMPOSE_FILE" down 2>/dev/null || true
}
trap cleanup EXIT
wait $COMPOSE_PID
