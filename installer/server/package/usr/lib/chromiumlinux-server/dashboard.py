#!/usr/bin/python3
"""Read-only local status dashboard. Access through an SSH tunnel."""
from http.server import BaseHTTPRequestHandler, HTTPServer
import html, json, os, socket, subprocess

HOST, PORT = "127.0.0.1", 8787

def run(args):
    try:
        return subprocess.run(args, text=True, capture_output=True, timeout=3, check=False).stdout.strip()
    except (OSError, subprocess.TimeoutExpired):
        return "Unavailable"

def snapshot():
    return {
        "hostname": socket.gethostname(),
        "kernel": run(["uname", "-sr"]),
        "uptime": run(["uptime", "-p"]),
        "memory": run(["free", "-h"]),
        "filesystems": run(["df", "-hT", "-x", "tmpfs", "-x", "devtmpfs"]),
        "network": run(["ip", "-brief", "address"]),
        "failed_units": run(["systemctl", "--failed", "--no-legend", "--no-pager"]),
        "load": open("/proc/loadavg", encoding="ascii").read().strip(),
    }

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/api/status":
            body = json.dumps(snapshot()).encode()
            self.send_response(200)
            self.send_header("Content-Type", "application/json; charset=utf-8")
        elif self.path == "/":
            data = snapshot()
            sections = "".join(
                "<section><h2>%s</h2><pre>%s</pre></section>" %
                (html.escape(k.replace("_", " ").title()), html.escape(str(v)))
                for k, v in data.items()
            )
            body = ("<!doctype html><html lang='en'><meta charset='utf-8'>"
                    "<meta name='viewport' content='width=device-width,initial-scale=1'>"
                    "<title>ChromiumLinux Server</title><style>"
                    "body{max-width:1000px;margin:3rem auto;padding:0 1rem;"
                    "font:16px system-ui;color:#222;background:#f4f4f1}"
                    "h1{font-weight:600}section{background:white;padding:1rem;"
                    "margin:1rem 0;border:1px solid #ddd}pre{white-space:pre-wrap}"
                    "</style><h1>ChromiumLinux Server</h1>" + sections +
                    "</html>").encode()
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
        else:
            body = b"Not found"
            self.send_response(404)
            self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, fmt, *args):
        print("%s - %s" % (self.address_string(), fmt % args))

if __name__ == "__main__":
    print("Read-only dashboard at http://127.0.0.1:%d/" % PORT)
    HTTPServer((HOST, PORT), Handler).serve_forever()
