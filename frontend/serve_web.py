"""Serve Flutter Web routes while keeping missing static assets as 404."""

import os
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlsplit


class SpaHandler(SimpleHTTPRequestHandler):
    def _route(self):
        path = urlsplit(self.path).path
        if not os.path.exists(self.translate_path(self.path)) and not os.path.splitext(path)[1]:
            self.path = "/index.html"

    def do_GET(self):
        self._route()
        super().do_GET()

    def do_HEAD(self):
        self._route()
        super().do_HEAD()


if __name__ == "__main__":
    ThreadingHTTPServer(("0.0.0.0", int(os.environ.get("PORT", "8080"))), SpaHandler).serve_forever()
