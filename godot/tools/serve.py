"""Serves the web preview of the Godot game: python3 tools/serve.py (port 8780)."""
import functools
import http.server
import pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent / "build" / "web"


class Handler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        # always the newest build after a refresh
        self.send_header("Cache-Control", "no-store")
        super().end_headers()


print("Whisker Tales preview: http://localhost:8780")
http.server.ThreadingHTTPServer(
    ("127.0.0.1", 8780), functools.partial(Handler, directory=str(ROOT))
).serve_forever()
