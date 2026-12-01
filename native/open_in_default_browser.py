#!/usr/bin/python3
"""Native messaging host: opens an http(s) URL in the OS default browser.

Protocol: the browser writes one message (4-byte native-endian length +
UTF-8 JSON {"url": "..."}) to stdin and expects one reply in the same format.
"""
import json
import struct
import subprocess
import sys
from urllib.parse import urlsplit


def read_message():
    raw_len = sys.stdin.buffer.read(4)
    if len(raw_len) < 4:
        return None
    (length,) = struct.unpack("@I", raw_len)
    return json.loads(sys.stdin.buffer.read(length).decode("utf-8"))


def send_message(obj):
    data = json.dumps(obj).encode("utf-8")
    sys.stdout.buffer.write(struct.pack("@I", len(data)))
    sys.stdout.buffer.write(data)
    sys.stdout.buffer.flush()


def opener_command(url):
    if sys.platform == "darwin":
        return ["/usr/bin/open", url]
    if sys.platform.startswith("linux"):
        return ["xdg-open", url]
    raise RuntimeError(f"unsupported platform: {sys.platform}")


def main():
    try:
        msg = read_message()
        url = msg.get("url") if isinstance(msg, dict) else None
        if not isinstance(url, str) or urlsplit(url).scheme not in ("http", "https"):
            send_message({"ok": False, "error": "only http/https URLs are allowed"})
            return
        subprocess.run(opener_command(url), check=True,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        send_message({"ok": True})
    except Exception as exc:  # report every failure back to the extension
        send_message({"ok": False, "error": str(exc)})


if __name__ == "__main__":
    main()
