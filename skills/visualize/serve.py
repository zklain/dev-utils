#!/usr/bin/env python3
"""Serve visualize pages on localhost with live reload, and open one.

usage: serve.py PAGE.html   start the server if needed, open PAGE in the browser
       serve.py --run       run the server in the foreground (serve.py spawns this)

PAGE must live in the pages dir. Env: VISUALIZE_DIR (default ~/.cache/visualize),
VISUALIZE_PORT (default 4747). Stop the server with: pkill -f visualize/serve.py
"""
import http.server
import os
import subprocess
import sys
import time
import urllib.parse
import urllib.request

PORT = int(os.environ.get("VISUALIZE_PORT", "4747"))
ROOT = os.path.realpath(os.path.expanduser(os.environ.get("VISUALIZE_DIR", "~/.cache/visualize")))
BASE = f"http://127.0.0.1:{PORT}"
PING = b"visualize"

# Polls the page's mtime and reloads the tab when the file changes.
RELOAD = b"""<script>(()=>{let seen;setInterval(async()=>{try{
const r=await fetch('/__mtime?p='+encodeURIComponent(location.pathname),{cache:'no-store'});
const m=await r.text();if(seen&&m!==seen)location.reload();seen=m}catch{}},800)})()</script>"""


def hidden(path):
    """True when any segment of a URL path is a dotfile, e.g. /.server.log."""
    return any(part.startswith(".") for part in urllib.parse.unquote(path).split("/"))


class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=ROOT, **kwargs)

    def log_message(self, *args):
        pass

    def send_text(self, body, ctype="text/plain; charset=utf-8"):
        self.send_response(200)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def list_directory(self, path):
        self.send_error(404)

    def allowed(self):
        """Answer only this machine's own URLs, and never a dotfile; send the error otherwise."""
        # A page on another site whose domain resolves to 127.0.0.1 (DNS
        # rebinding) sends its own name as Host.
        if self.headers.get("Host") not in (f"127.0.0.1:{PORT}", f"localhost:{PORT}"):
            self.send_error(403)
            return False
        if hidden(urllib.parse.urlsplit(self.path).path):
            self.send_error(404)
            return False
        return True

    def do_HEAD(self):
        if self.allowed():
            super().do_HEAD()

    def do_GET(self):
        if not self.allowed():
            return
        url = urllib.parse.urlsplit(self.path)
        if url.path == "/__ping":
            return self.send_text(PING)
        if url.path == "/__mtime":
            page = urllib.parse.parse_qs(url.query).get("p", ["/"])[0]
            if hidden(page):
                return self.send_text(b"0")
            try:
                mtime = str(os.stat(self.translate_path(page)).st_mtime_ns)
            except OSError:
                mtime = "0"
            return self.send_text(mtime.encode())
        if url.path.endswith(".html"):
            try:
                with open(self.translate_path(url.path), "rb") as f:
                    html = f.read()
            except OSError:
                return self.send_error(404)
            i = html.lower().rfind(b"</body>")
            html = html[:i] + RELOAD + html[i:] if i >= 0 else html + RELOAD
            return self.send_text(html, "text/html; charset=utf-8")
        return super().do_GET()


def server_up():
    try:
        with urllib.request.urlopen(BASE + "/__ping", timeout=0.5) as r:
            return r.read() == PING
    except OSError:
        return False


def main():
    if sys.argv[1:] == ["--run"]:
        os.makedirs(ROOT, exist_ok=True)
        http.server.ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
        return
    if len(sys.argv) != 2:
        sys.exit(__doc__)

    page = os.path.realpath(os.path.expanduser(sys.argv[1]))
    if not page.startswith(ROOT + os.sep) or not os.path.isfile(page):
        sys.exit(f"error: {page} is not a file inside {ROOT}")

    if not server_up():
        log = open(os.path.join(ROOT, ".server.log"), "ab")
        subprocess.Popen([sys.executable, os.path.abspath(__file__), "--run"],
                         stdin=subprocess.DEVNULL, stdout=log, stderr=log, start_new_session=True)
        for _ in range(30):
            if server_up():
                break
            time.sleep(0.1)
        else:
            sys.exit(f"error: server did not start on port {PORT} (busy? set VISUALIZE_PORT). "
                     f"See {ROOT}/.server.log")

    url = BASE + "/" + urllib.parse.quote(os.path.relpath(page, ROOT))
    opener = "open" if sys.platform == "darwin" else "xdg-open"
    subprocess.run([opener, url], check=False)
    print(url)


if __name__ == "__main__":
    main()
