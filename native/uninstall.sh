#!/bin/sh
# Remove the native messaging host installed by install.sh.
set -eu

NAME="zen_open_in_default_browser"

rm -f \
  "$HOME/Library/Application Support/Mozilla/NativeMessagingHosts/$NAME.json" \
  "$HOME/Library/Application Support/Zen/NativeMessagingHosts/$NAME.json" \
  "$HOME/.mozilla/native-messaging-hosts/$NAME.json" \
  "$HOME/.zen/native-messaging-hosts/$NAME.json"
rm -rf "$HOME/.local/share/$NAME"

echo "Native host removed."
