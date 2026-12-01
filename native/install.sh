#!/bin/sh
# Install the native messaging host so the extension can open URLs in the
# system default browser. Run once per machine; re-run after moving this repo.
set -eu

NAME="zen_open_in_default_browser"
EXT_ID="zen-open-in-default-browser@todiadiyatmo"
RAW_URL="https://raw.githubusercontent.com/todiadiyatmo/zen-open-in-default-browser/main/native/open_in_default_browser.py"
SHARE_DIR="$HOME/.local/share/$NAME"
HOST="$SHARE_DIR/open_in_default_browser.py"

case "$(uname -s)" in
  Darwin)
    DIRS="$HOME/Library/Application Support/Mozilla/NativeMessagingHosts
$HOME/Library/Application Support/Zen/NativeMessagingHosts" ;;
  Linux)
    DIRS="$HOME/.mozilla/native-messaging-hosts
$HOME/.zen/native-messaging-hosts" ;;
  *) echo "Unsupported OS: $(uname -s)" >&2; exit 1 ;;
esac

if [ ! -x /usr/bin/python3 ]; then
  echo "Warning: /usr/bin/python3 not found. On macOS run: xcode-select --install" >&2
fi

# Copy the host out of the repo so it keeps working if the repo moves.
# When piped from curl (no local checkout), download it from GitHub instead.
mkdir -p "$SHARE_DIR"
LOCAL_SRC="$(dirname "$0")/open_in_default_browser.py"
if [ -f "$LOCAL_SRC" ]; then
  cp "$LOCAL_SRC" "$HOST"
else
  curl -fsSL "$RAW_URL" -o "$HOST"
fi
chmod 755 "$HOST"

echo "$DIRS" | while IFS= read -r dir; do
  mkdir -p "$dir"
  cat > "$dir/$NAME.json" <<EOF
{
  "name": "$NAME",
  "description": "Open URLs in the system default browser",
  "path": "$HOST",
  "type": "stdio",
  "allowed_extensions": ["$EXT_ID"]
}
EOF
  echo "Installed manifest: $dir/$NAME.json"
done

echo "Host: $HOST"
echo "Done. Restart Zen if it was running."
