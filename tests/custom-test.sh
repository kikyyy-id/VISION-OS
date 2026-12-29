#!/usr/bin/env bash
# Acceptance test fitur Vision OS (jalankan tanpa sudo)
ok=0; bad=0
cek() { n=$1; shift; if "$@" >/dev/null 2>&1; then echo "PASS  $n"; ok=$((ok+1)); else echo "FAIL  $n"; bad=$((bad+1)); fi; }
web() {
  python3 - "$1" <<'PY'
import json, os, subprocess, sys, time, urllib.request as u, urllib.error
port = 8700 + max(os.getuid() - 1000, 0)
base = f'http://127.0.0.1:{port}'
def req(path, key=None, data=None):
    r = u.Request(base + path, data=data, headers={'X-K': key} if key else {})
    try:
        with u.urlopen(r, timeout=3) as x: return x.status, x.read().decode()
    except urllib.error.HTTPError as e: return e.code, ''
try: req('/')
except Exception:
    subprocess.Popen(['vision-web', '--tanpa-browser'], start_new_session=True,
                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL); time.sleep(2)
key = open(os.path.expanduser('~/.cache/vision-web/token')).read().strip()
t = sys.argv[1]
if t == 'normal': good = req('/api/state', key)[0] == 200
elif t == 'token': good = req('/api/state')[0] == 403
else:
    body = json.dumps({'what': 'folder', 'root': 'materi', 'path': '../../etc'}).encode()
    good = 'tidak diizinkan' in req('/api/open', key, body)[1]
sys.exit(0 if good else 1)
PY
}
cek "REQ-WEB-01 halaman web menjawab"            web normal
cek "REQ-WEB-02 ditolak tanpa token"             web token
cek "REQ-WEB-03 akses di luar folder ditolak"    web luar
cek "REQ-DSK-01 profil panel ada di /etc/skel"   test -d /etc/skel/.config/xfce4
cek "REQ-LGN-01 layar login SDDM aktif"          systemctl is-enabled sddm
cek "REQ-BOOT-01 splash vision-os terpilih"      sh -c 'readlink -f /usr/share/plymouth/themes/default.plymouth | grep -q vision'
cek "REQ-SEC-01 salin seluruh home sudah mati"   test ! -e /usr/local/sbin/adduser.local
echo "HASIL: $ok PASS, $bad FAIL"
[ "$bad" = 0 ]
