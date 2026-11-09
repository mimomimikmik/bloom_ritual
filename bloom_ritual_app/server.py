import http.server
import socketserver
import os

PORT = 8080
DIRECTORY = os.path.join(os.environ['USERPROFILE'], 'Documents', 'bloom_ritual_app', 'build', 'web')

class SPARequestHandler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=DIRECTORY, **kwargs)

    def do_GET(self):
        path = self.translate_path(self.path)
        if not os.path.exists(path) or os.path.isdir(path):
            if not os.path.exists(os.path.join(path, "index.html")):
                self.path = "/index.html"
        return super().do_GET()

with socketserver.TCPServer(("", PORT), SPARequestHandler) as httpd:
    print(f"Serving Bloom Ritual Web at http://localhost:{PORT}")
    httpd.serve_forever()
