#!/bin/bash
# Double-click this file to run the simulator on your own computer.
# It starts a small local web server and opens your browser.
# Close this window (or press Control+C) to stop it.

cd "$(dirname "$0")" || exit 1

# Pick the first free port from 8000 to 8010
PORT=""
for p in 8000 8001 8002 8003 8004 8005 8006 8007 8008 8009 8010; do
  if ! lsof -iTCP:"$p" -sTCP:LISTEN >/dev/null 2>&1; then PORT=$p; break; fi
done
if [ -z "$PORT" ]; then
  echo "Could not find a free port. Opening the file directly instead."
  open "index.html"; exit 0
fi
URL="http://localhost:$PORT/"

echo ""
echo "  Roman WFI image pipeline sim"
echo "  Running at: $URL"
echo "  Leave this window open while you use it. Close it to stop."
echo ""

# Ruby ships with macOS, so try it first; then Python 3.
if [ -x /usr/bin/ruby ] && /usr/bin/ruby -e 'require "webrick"' >/dev/null 2>&1; then
  (sleep 1; open "$URL") &
  exec /usr/bin/ruby -run -e httpd . -p "$PORT" -b 127.0.0.1
elif xcode-select -p >/dev/null 2>&1 && command -v python3 >/dev/null 2>&1; then
  (sleep 1; open "$URL") &
  exec python3 -m http.server "$PORT" --bind 127.0.0.1
elif command -v python3 >/dev/null 2>&1 && [ "$(command -v python3)" != "/usr/bin/python3" ]; then
  (sleep 1; open "$URL") &
  exec python3 -m http.server "$PORT" --bind 127.0.0.1
else
  echo "No built-in web server found. Opening the file directly instead (this works too)."
  open "index.html"
fi
