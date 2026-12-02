# Sourced by the browser services and start.sh. BROWSER=true (exactly) runs
# Google Chrome on a virtual display, viewed in a web page through noVNC, with
# its DevTools port open to the agent on 127.0.0.1 only.

browser_enabled() { [ "${BROWSER:-}" = true ]; }

BROWSER_DISPLAY=:99
BROWSER_VNC_PORT=5900
BROWSER_WEB_PORT=${BROWSER_WEB_PORT:-6080}
BROWSER_CDP_PORT=${BROWSER_CDP_PORT:-9222}
BROWSER_RESOLUTION=${BROWSER_RESOLUTION:-1920x1080}
BROWSER_PROFILE=/home/sandbox/.config/agent-browser
BROWSER_PASSWD=/run/agent-browser/passwd

# Prefix for a command that runs as sandbox, on the virtual display.
AS_SANDBOX=(s6-setuidgid sandbox env HOME=/home/sandbox USER=sandbox DISPLAY="$BROWSER_DISPLAY")

# browser_log NAME: send the rest of this script's output to /var/log/browser/NAME.
browser_log() {
  mkdir -p /var/log/browser
  exec > >(exec s6-log -bp n3 "p[browser-$1]" 1 "/var/log/browser/$1") 2>&1
}

# browser_wait_display: wait until the X server takes connections.
browser_wait_display() {
  until [ -S "/tmp/.X11-unix/X${BROWSER_DISPLAY#:}" ]; do sleep 0.5; done
}
