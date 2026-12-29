#!/usr/bin/env python3
import json, os, secrets, shutil, socket, subprocess, sys
from http.server import ThreadingHTTPServer, BaseHTTPRequestHandler
from urllib.parse import urlparse, parse_qs
from pathlib import Path

HOME = Path.home()
APP = Path(__file__).resolve().parent
MATERI, PRAKTIKUM = HOME / 'Materi', HOME / 'Praktikum'
DATA = HOME / '.local/share/vision-web/data.json'
WALL = Path('/usr/share/backgrounds/vision/wallpaper.png')
PORT = 8700 + max(os.getuid() - 1000, 0)
for d in (MATERI, PRAKTIKUM, DATA.parent, HOME / '.cache/vision-web'):
    d.mkdir(parents=True, exist_ok=True)
kf = HOME / '.cache/vision-web/token'
if not kf.exists():
    kf.write_text(secrets.token_hex(16))
    kf.chmod(0o600)
KEY = kf.read_text().strip()
URL = f'http://127.0.0.1:{PORT}/?k={KEY}'

def listing(root):
    out = []
    for p in sorted(root.iterdir(), key=lambda x: x.name.lower()):
        if p.name.startswith('.'):
            continue
        files = sorted(f.name for f in p.iterdir() if f.is_file() and not f.name.startswith('.')) if p.is_dir() else []
        out.append({'nama': p.name, 'folder': p.is_dir(), 'berkas': files})
    return out

def state():
    try:
        data = json.loads(DATA.read_text())
    except Exception:
        data = {}
    return {'user': os.environ.get('USER', HOME.name), 'host': socket.gethostname(),
            'data': data, 'materi': listing(MATERI), 'praktikum': listing(PRAKTIKUM)}

def buka(what, root, rel):
    base = PRAKTIKUM if root == 'praktikum' else MATERI
    path = (base / rel).resolve()
    if path != base.resolve() and base.resolve() not in path.parents:
        return 'Lokasi tidak diizinkan'
    if not path.exists():
        return 'Berkas tidak ditemukan'
    folder = str(path if path.is_dir() else path.parent)
    if what == 'terminal':
        cmd = ['gnome-terminal', '--working-directory=' + folder] if shutil.which('gnome-terminal') else ['x-terminal-emulator']
    elif what == 'code':
        code = shutil.which('code') or shutil.which('codium') or ('/snap/bin/code' if os.path.exists('/snap/bin/code') else None)
        if not code:
            return 'VS Code belum terpasang. Pasang: sudo snap install code --classic'
        cmd = [code, str(path)]
    else:
        cmd = ['xdg-open', str(path)]
    subprocess.Popen(cmd, cwd=folder, start_new_session=True)
    return ''

class H(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass
    def send(self, body, kind='application/json', code=200):
        self.send_response(code)
        self.send_header('Content-Type', kind)
        self.send_header('Content-Length', str(len(body)))
        self.send_header('Cache-Control', 'no-store')
        self.end_headers()
        self.wfile.write(body)
    def ok(self):
        q = parse_qs(urlparse(self.path).query).get('k', [''])[0]
        if secrets.compare_digest(self.headers.get('X-K') or q, KEY):
            return True
        self.send(b'ditolak', 'text/plain', 403)
        return False
    def do_GET(self):
        if not self.ok():
            return
        p = urlparse(self.path).path
        if p == '/':
            self.send((APP / 'index.html').read_bytes(), 'text/html; charset=utf-8')
        elif p == '/bg' and WALL.exists():
            self.send(WALL.read_bytes(), 'image/png')
        elif p == '/api/state':
            self.send(json.dumps(state()).encode())
        else:
            self.send(b'', 'text/plain', 404)
    def do_POST(self):
        if not self.ok():
            return
        n = min(int(self.headers.get('Content-Length', 0)), 200000)
        b = json.loads(self.rfile.read(n) or b'{}')
        if self.path == '/api/save':
            DATA.write_text(json.dumps(b, ensure_ascii=False, indent=1))
            self.send(b'{}')
        elif self.path == '/api/open':
            err = buka(b.get('what'), b.get('root'), b.get('path', ''))
            self.send(json.dumps({'error': err}).encode())
        else:
            self.send(b'{}', code=404)

if __name__ == '__main__':
    try:
        server = ThreadingHTTPServer(('127.0.0.1', PORT), H)
    except OSError:
        server = None
    if '--tanpa-browser' not in sys.argv:
        subprocess.Popen([shutil.which('firefox') or 'xdg-open', URL], start_new_session=True)
    if server:
        server.serve_forever()
