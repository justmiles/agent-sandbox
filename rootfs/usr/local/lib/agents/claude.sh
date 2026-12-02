#!/usr/bin/env bash
# Claude Code Remote Control. Runs as sandbox.

set -euo pipefail

cd /home/sandbox/workspace

# BROWSER=true: give Claude Code the harness's Chrome, through Playwright MCP
# connected to its DevTools port. The harness owns the user-scope MCP server
# named agent-browser: it's written on every start, and removed when the
# browser is off.
. /usr/local/lib/harness/browser.sh
if browser_enabled; then
  claude mcp remove --scope user agent-browser >/dev/null 2>&1 || true
  claude mcp add --scope user agent-browser -- \
    npx -y "@playwright/mcp@${PLAYWRIGHT_MCP_VERSION}" --cdp-endpoint "http://127.0.0.1:${BROWSER_CDP_PORT}" \
    >/dev/null || echo "Could not add the agent-browser MCP server; Claude Code starts without it"
elif grep -qs '"agent-browser"' /home/sandbox/.claude.json; then
  claude mcp remove --scope user agent-browser >/dev/null 2>&1 || true
fi

# `script` allocates a terminal, which keeps the status screen from flooding the
# log. -e makes it return the command's exit status, so a failure reaches here.
script -qe -c "claude rc ${CLAUDE_RC_ARGS:-}" /dev/null || {
  echo ""
  echo "================================================================"
  echo "  Claude Remote Control exited. Authentication or workspace trust"
  echo "  may be required."
  echo ""
  echo "  To authenticate, run:"
  echo "    docker exec -it -u sandbox -e HOME=/home/sandbox <container> claude auth login"
  echo ""
  echo "  If it reports that the workspace isn't trusted, run Claude Code"
  echo "  there once and accept the trust dialog:"
  echo "    docker exec -it -u sandbox -e HOME=/home/sandbox -w /home/sandbox/workspace <container> claude"
  echo ""
  echo "  Waiting 5 minutes before exiting to allow time to log in..."
  echo "================================================================"
  sleep 300
  exit 1
}
