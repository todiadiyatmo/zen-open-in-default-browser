# Zen Open in Default Browser

An extension for [Zen Browser](https://zen-browser.app) (Firefox) that adds right-click menu items to open things in your **system default browser**:

- **Open Link in Default Browser**: when you right-click a link
- **Open Page in Default Browser**: when you right-click anywhere on a page
- **Open Tab in Default Browser**: when you right-click a tab

Only `http`/`https` URLs are passed on.

## How it works

Extensions cannot start other apps on their own, so a small native messaging helper (`native/open_in_default_browser.py`, which needs Python 3) receives the URL and runs `open <url>` on macOS or `xdg-open <url>` on Linux.

Tip: right-click a link, then press <kbd>D</kbd> to pick the item from the keyboard.

## Requirements

- Zen Browser (or Firefox) 140+
- macOS or Linux with `/usr/bin/python3`. On macOS it comes with the Command Line Tools (`xcode-select --install`).

## Install

1. Install the native helper (once per machine):

   ```sh
   curl -fsSL https://raw.githubusercontent.com/todiadiyatmo/zen-open-in-default-browser/main/native/install.sh | sh
   ```

   Or from a clone: `./native/install.sh`. This copies the helper to `~/.local/share/zen_open_in_default_browser/` and writes the host manifest to the Mozilla and Zen `NativeMessagingHosts` folders.
2. Download the latest `.xpi` from [Releases](https://github.com/todiadiyatmo/zen-open-in-default-browser/releases/latest), then drag it into a Zen window (or go to `about:addons` → ⚙️ → **Install Add-on From File…**).
3. Restart Zen.

To remove the helper, run `./native/uninstall.sh` (or delete `~/.local/share/zen_open_in_default_browser/` and the `zen_open_in_default_browser.json` files).

## Troubleshooting

If you get a "Native helper not found" notification, check that this file exists:

- macOS: `~/Library/Application Support/Zen/NativeMessagingHosts/zen_open_in_default_browser.json`
- Linux: `~/.zen/native-messaging-hosts/zen_open_in_default_browser.json`

Then restart Zen.

## Install (temporary, for development)

1. Run `./native/install.sh`.
2. Open `about:debugging#/runtime/this-firefox` → **Load Temporary Add-on…** → select `manifest.json`.

## Build

```sh
npm install -g web-ext
web-ext lint
web-ext build   # outputs a .zip in web-ext-artifacts/
```

### Sign locally

Copy `.env.sample` to `.env`, fill in your [AMO API key](https://addons.mozilla.org/developers/addon/api/key/), then:

```sh
set -a; source .env; set +a
web-ext sign --channel=unlisted   # signed .xpi lands in web-ext-artifacts/
```

## License

[MIT](LICENSE)
