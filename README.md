# Vision OS

> Belajar dan praktikum dalam satu tempat.

Kustomisasi **Ubuntu 24.04 LTS** dengan desktop **Xfce**, dibuat untuk Project Akhir Praktikum Sistem Operasi, D4 Teknologi Rekayasa Perangkat Lunak, Politeknik Negeri Banyuwangi, 2026/2027.

**Kelompok 01** · Ahmad Riski

## Daftar Isi
- [Ringkasan](#ringkasan)
- [Bab 1: Baseline dan arsitektur](#bab-1-baseline-dan-arsitektur)
- [Bab 2: Prototipe fungsional](#bab-2-prototipe-fungsional)
- [Bab 3: Otomasi aman](#bab-3-otomasi-aman)
- [Bab 4: Rilis ISO](#bab-4-rilis-iso)
- [Memasang di VM baru](#memasang-di-vm-baru)
- [Analisis kesalahan dan solusi](#analisis-kesalahan-dan-solusi)
- [Rencana perbaikan](#rencana-perbaikan)

---

## Ringkasan

| Item | Nilai |
|---|---|
| Versi ISO | 1.0.0-rc1, amd64 |
| Basis | Ubuntu 24.04 (ISO dasar Kubuntu 24.04.4) |
| Desktop / login / splash | Xfce / SDDM / Plymouth |
| Ukuran ISO | 6.304.714.752 byte |
| MD5 | `3d4eaa18b8104c28a2f46321dbb7fc3e` |

ISO tidak disertakan di repository karena ukurannya besar dan memuat file akun desain.

---

## Bab 1: Baseline dan arsitektur

### Materi

**Distribusi Linux** adalah kernel Linux ditambah pustaka, alat sistem, pengelola paket, dan aplikasi. Vision OS tidak membuat kernel sendiri; ia mengubah lapisan di atas Ubuntu.

Urutan lapisan saat komputer dinyalakan:

```
Firmware UEFI → GRUB → Kernel + initramfs → Plymouth → systemd → SDDM → Xfce → Aplikasi
```

| Lapisan | Tugas | Yang diubah di Vision OS |
|---|---|---|
| GRUB | memilih dan memuat kernel | resolusi boot |
| initramfs | sistem kecil sementara untuk menyiapkan perangkat | modul grafis dan splash |
| Plymouth | layar saat boot | tema `vision-os` |
| systemd | menjalankan layanan | `vision-health.service` |
| SDDM | layar login | tema `vision` |
| Xfce | desktop | panel, tema, jam, wallpaper |

Tahap ini menentukan pengguna sasaran (mahasiswa yang belajar dan praktikum), identitas, fitur utama, dan rencana uji sebelum sistem diubah.

### Kode

Identitas tim disimpan sebagai data JSON, bukan ditulis di dalam program, supaya bisa diubah tanpa menyentuh kode.

**`branding/team-style.json`**

```json
{
  "team": "Kelompok 01",

 "mark": "VS",
 "audience": "mahasiswa yang ingin melakukan pembelajaran dan praktikum",
 "mission": "menyediakan tempat pembelajaran dan praktikum dalam satu tempat",
 "background": "#0E1830",
  "foreground": "#F3F6FC",
  "accent": "#4DA3FF",
  "pattern": "orbit",
"actions": ["Buka materi", "Siapkan tempat belajar dan praktikum", "Baca panduan"]
}
```

**`branding/desktop-profile.json`**

```json
{
  "profile_revision": "1",
  "gtk_theme": "Greybird-dark",
  "icon_theme": "Papirus-Dark",
  "font": "Sans 10",
  "terminal_font": "Monospace 11",
  "top_panel_size": 32,
  "dock_size": 44,
  "compositing": false,
  "first_login_welcome": true
}
```

<details>
<summary>Lihat kode <code>configs/project.env</code></summary>

```bash
# Salin menjadi configs/project.env. Format wajib KEY="VALUE".
# Jangan memasukkan password, token, command substitution, atau shell code.


BASE_OS_ID="ubuntu"
BASE_VERSION_ID="24.04"
BASE_ARCH="x86_64"
REQUIRE_VIRTUALIZATION="yes"
VM_MIN_CPU="2"
VM_MIN_RAM_MIB="3800"
VM_MIN_DISK_GIB="38"

# Gunakan regular expression extended (grep -E).
EXPECTED_USER="student"
EXPECTED_GROUPS="sudo"

# Nama unit lengkap, contoh: nama-service.service


# Host stabil untuk pemeriksaan resolusi DNS.
NETWORK_TEST_HOST="archive.ubuntu.com"

# Pisahkan port dengan spasi. Kosong berarti tidak ada port produk yang diwajibkan.
EXPECTED_OPEN_TCP_PORTS=""

# Semua TCP port non-loopback yang diizinkan mendengarkan. Harus mencakup EXPECTED_OPEN_TCP_PORTS.
ALLOWED_LISTEN_TCP_PORTS=""

# Pisahkan dengan spasi dan hindari path yang mengandung spasi.
SECURITY_PATHS="/etc/vision-os /var/lib/vision-os"
OS_VERSION="0.1.5"
BUILD_CHANNEL="development"
OS_NAME="Vision OS"
OS_ID="vision-os"
BUILD_ID="vision-os-0.1.5-dev1"
CUSTOM_SERVICE="vision-health.service"
CUSTOM_SERVICE_HEALTH_PATTERN="VISION_READY"
MONITOR_COMMAND="/usr/local/lib/vision-os/team-health"
CUSTOM_FEATURE_COMMAND="/usr/local/lib/vision-os/feature-self-test"
BRANDING_WALLPAPER_PATH="/usr/share/backgrounds/vision-os-wallpaper.png"
BRANDING_LOGO_PATH="/usr/share/pixmaps/vision-os.svg"
EXPECTED_HOSTNAME_PATTERN="^vision-os(-[a-z0-9-]+)?$"
```

</details>

### Penjelasan
- `team-style.json`: nama tim, sasaran, misi, warna, pola logo, dan label aksi.
- `desktop-profile.json`: rancangan awal tampilan. Hasil akhir memakai tema UKUI, jadi ada perbedaan dengan rancangan ini.
- `project.env`: satu sumber untuk nama, ID, versi, dan jalur file produk.

Generator kit dari dosen dijalankan seperti berikut. Kodenya tidak disertakan karena bukan buatan kelompok.

```bash
python3 tools/team-studio/studio.py check --root .   # memeriksa konfigurasi
python3 tools/team-studio/studio.py build --root .   # membuat pratinjau aset
```

---

## Bab 2: Prototipe fungsional

### Materi
- **Plymouth** menggambar layar boot lewat skrip sendiri (bahasa *script*).
- **Display manager** (SDDM) memeriksa password lalu memulai sesi desktop. Temanya ditulis dengan QML.
- **Xfce** menyimpan setelan per pengguna di `~/.config`.
- **`/etc/skel`** adalah cetakan folder home untuk akun baru.
- **systemd service** adalah program yang dikelola sistem, bisa dibatasi haknya.

### 2.1 Splash boot

**`/usr/share/plymouth/themes/vision-os/vision-os.plymouth`**

```ini
[Plymouth Theme]
Name=Vision OS
Description=Tema latihan tim
ModuleName=script

[script]
ImageDir=/usr/share/plymouth/themes/vision-os
ScriptFile=/usr/share/plymouth/themes/vision-os/splash.script
```

<details>
<summary>Lihat kode <code>/usr/share/plymouth/themes/vision-os/splash.script</code></summary>

```c
Window.SetBackgroundTopColor(0.01, 0.02, 0.05);
Window.SetBackgroundBottomColor(0.00, 0.01, 0.03);

bgimg = Image("bg.png");
bg = Sprite();
disc = Sprite(Image("disc.png"));
logo = Sprite(Image("logo.png").Scale(260, 260));
orbit = Sprite(Image("orbit.png"));
ringimg = Image("ring.png");
for (i = 0; i < 60; i++) rot[i] = ringimg.Rotate(i * 0.10472);
ring = Sprite(rot[0]);
title = Sprite(Image("title.png"));
line = Sprite(Image("line.png"));
loading = Sprite(Image("loading.png"));
track = Sprite(Image("track.png"));
fillimg = Image("fill.png");
fill = Sprite();
tip = Sprite(Image("tip.png"));
label = Sprite();

t = 0;
shown = -1;
lw = 0;
bw = 0;
bh = 0;

fun refresh() {
  global.t++;
  x = Window.GetX(0);
  y = Window.GetY(0);
  cx = x + Window.GetWidth(0) / 2;
  cy = y + Window.GetHeight(0) / 2;

  W = Window.GetWidth(0) + 2 * x;
  H = Window.GetHeight(0) + 2 * y;
  if (W != bw || H != bh) {
    global.bw = W;
    global.bh = H;
    bg.SetImage(bgimg.Scale(W, H));
  }
  bg.SetPosition(0, 0, -10);

  disc.SetPosition(cx - 120, cy - 202, 1);
  logo.SetPosition(cx - 130, cy - 215, 2);
  orbit.SetPosition(cx - 170, cy - 255, 3);
  ring.SetImage(rot[Math.Int(t / 2) % 60]);
  ring.SetPosition(cx - 170, cy - 255, 4);
  title.SetPosition(cx - 210, cy + 96, 2);
  line.SetPosition(cx - 35, cy + 162, 2);

  if (Plymouth.GetMode() == "boot") target = Math.Int(real * 125);
  else target = Math.Int(t * 2);
  if (target > 100) target = 100;
  if (p < target) global.p++;
  v = p;
  end = Math.Int(360 * v / 100);

  loading.SetPosition(cx - 180, cy + 270, 2);
  track.SetPosition(cx - 181, cy + 295, 2);
  fill.SetPosition(cx - 180, cy + 296, 3);
  tip.SetPosition(cx - 180 + end - 24, cy + 277, 4);
  if (v != shown) {
    global.shown = v;
    fill.SetImage(fillimg.Scale(end + 1, 10));
    img = Image.Text(v + "%", 1, 1, 1, 1, "Sans Bold 13");
    global.lw = img.GetWidth();
    label.SetImage(img);
  }
  label.SetPosition(cx + 180 - lw, cy + 268, 3);
}
Plymouth.SetRefreshFunction(refresh);

real = 0;
p = 0;
fun onboot(duration, progress) {
  global.real = progress;
}
Plymouth.SetBootProgressFunction(onboot);

fun onquit() {
  global.p = 100;
  refresh();
}
Plymouth.SetQuitFunction(onquit);

hello = Sprite(Image("hello.png"));
hello.SetOpacity(0);
wt = 0;

fun intro() {
  refresh();
  if (Plymouth.GetMode() == "boot") global.wt++;
  else global.wt = 225;

  a = 1;
  if (wt < 25) a = wt / 25;
  if (wt > 200) a = (225 - wt) / 25;
  if (a < 0) a = 0;
  b = (wt - 200) / 25;
  if (b < 0) b = 0;
  if (b > 1) b = 1;
  if (wt < 200) global.p = 0;

  cx = Window.GetX(0) + Window.GetWidth(0) / 2;
  cy = Window.GetY(0) + Window.GetHeight(0) / 2;
  hello.SetPosition(cx - 450, cy - 110, 10);
  hello.SetOpacity(a);

  disc.SetOpacity(b);
  logo.SetOpacity(b);
  orbit.SetOpacity(b);
  ring.SetOpacity(b);
  title.SetOpacity(b);
  line.SetOpacity(b);
  loading.SetOpacity(b);
  track.SetOpacity(b);
  fill.SetOpacity(b);
  tip.SetOpacity(b);
  label.SetOpacity(b);
}
Plymouth.SetRefreshFunction(intro);

fun selesai() {
  global.wt = 225;
  global.p = 100;
  intro();
}
Plymouth.SetQuitFunction(selesai);
```

</details>

**Penjelasan:**
| Bagian | Fungsi |
|---|---|
| `Image(...)`, `Sprite(...)` | memuat gambar dan menaruhnya di layar |
| `refresh()` | dipanggil berulang: memutar cincin, mengatur posisi, mengisi batang loading |
| `onboot()` | menerima progres boot asli (0 sampai 1) |
| `real * 125` | mempercepat angka supaya sempat mencapai 100% |
| `intro()` | menampilkan "Welcome to my Vision OS" sekitar 225 langkah, lalu memudar |
| `selesai()` | memaksa 100% saat boot selesai |

`SetRefreshFunction` dan `SetQuitFunction` dipanggil dua kali; yang berlaku adalah yang terakhir (`intro` dan `selesai`).

### 2.2 Layar login

<details>
<summary>Lihat kode <code>/usr/share/sddm/themes/vision/Main.qml</code></summary>

```qml
import QtQuick 2.15

Rectangle {
    id: root
    width: 1280
    height: 800
    color: "#050a1c"
    property int idx: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property var now: new Date()

    Repeater {
        id: users
        model: userModel
        Item { property string uname: model.name }
        onItemAdded: root.show()
    }
    function show() {
        var it = users.itemAt(idx)
        nama.text = it ? it.uname : ""
        info.text = "Akun " + (idx + 1) + " dari " + users.count
    }
    function geser(n) {
        if (users.count < 1) return
        idx = (idx + n + users.count) % users.count
        pass.text = ""
        show()
        pass.forceActiveFocus()
    }
    function masuk() { sddm.login(nama.text, pass.text, sessionModel.lastIndex) }
    Component.onCompleted: { show(); pass.forceActiveFocus() }
    Connections {
        target: sddm
        function onLoginFailed() { pass.text = ""; info.text = "Password salah, coba lagi" }
    }
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    Image { anchors.fill: parent; source: "wallpaper.png"; fillMode: Image.PreserveAspectCrop }

    Item {
        width: 1280
        height: 800
        anchors.centerIn: parent
        scale: Math.min(root.width / 1280, root.height / 800)

        Text {
            y: 175; anchors.horizontalCenter: parent.horizontalCenter
            color: "white"; font.family: "Montserrat"; font.pixelSize: 17
            text: ["Minggu","Senin","Selasa","Rabu","Kamis","Jumat","Sabtu"][root.now.getDay()] + ", " + root.now.getDate() + " " +
                  ["Januari","Februari","Maret","April","Mei","Juni","Juli","Agustus","September","Oktober","November","Desember"][root.now.getMonth()] + " " + root.now.getFullYear()
        }
        Rectangle { x: 575; y: 208; width: 130; height: 1; color: "#aaffffff" }

        Repeater {
            model: [446, 537, 655, 747]
            Rectangle {
                x: modelData; y: 219; width: 86; height: 146; radius: 8
                color: "#22101c3c"; border.color: "#66b0c4ee"
                Text {
                    anchors.centerIn: parent
                    color: "white"; font.family: "Montserrat"; font.weight: Font.Light; font.pixelSize: 100
                    text: Qt.formatDateTime(root.now, "HHmm").charAt(index)
                }
            }
        }
        Text { x: 632; y: 252; text: ":"; color: "white"; font.family: "Montserrat"; font.weight: Font.Light; font.pixelSize: 60 }
        Text {
            y: 378; anchors.horizontalCenter: parent.horizontalCenter
            text: "WELCOME TO VISION OS"; color: "white"; font.family: "Montserrat"; font.pixelSize: 15; font.letterSpacing: 4
        }

        Rectangle {
            x: 455; y: 596; width: 330; height: 192; radius: 14; scale: 0.76; transformOrigin: Item.Bottom
            color: "#b30a1430"; border.color: "#33b0c4ee"

            Repeater {
                model: [-1, 1]
                Rectangle {
                    x: modelData < 0 ? 14 : 272; y: 14; width: 44; height: 44; radius: 8
                    color: area.containsMouse ? "#3a5aa0" : "#24396e"
                    Text { anchors.centerIn: parent; anchors.verticalCenterOffset: -3; text: modelData < 0 ? "‹" : "›"; color: "white"; font.pixelSize: 32 }
                    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: root.geser(modelData) }
                }
            }
            Rectangle {
                x: 66; y: 14; width: 198; height: 44; radius: 8
                color: "#66101c3c"; border.color: "#44b0c4ee"
                Text { id: nama; anchors.centerIn: parent; width: 186; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; color: "white"; font.pixelSize: 18; font.bold: true }
            }
            Rectangle {
                x: 14; y: 66; width: 302; height: 44; radius: 8
                color: "#66101c3c"; border.color: pass.activeFocus ? "#6f9bd8" : "#44b0c4ee"
                TextInput {
                    id: pass
                    anchors.fill: parent; anchors.margins: 12
                    color: "white"; font.pixelSize: 16; echoMode: TextInput.Password; clip: true
                    onAccepted: root.masuk()
                    Keys.onUpPressed: root.geser(-1)
                    Keys.onDownPressed: root.geser(1)
                }
                Text { x: 12; anchors.verticalCenter: parent.verticalCenter; visible: pass.text === ""; text: "Password"; color: "#8fa4cc"; font.pixelSize: 15 }
            }
            Rectangle {
                x: 14; y: 118; width: 302; height: 44; radius: 8
                color: go.containsMouse ? "#2f4f94" : "#213a70"
                Text { anchors.centerIn: parent; text: "Masuk"; color: "white"; font.pixelSize: 17 }
                MouseArea { id: go; anchors.fill: parent; hoverEnabled: true; onClicked: root.masuk() }
            }
            Text { id: info; y: 168; anchors.horizontalCenter: parent.horizontalCenter; color: "#a9c0ea"; font.pixelSize: 12 }
        }
    }
}
```

</details>

| Fungsi | Kegunaan |
|---|---|
| `show()` | menampilkan nama akun yang dipilih |
| `geser(n)` | pindah ke akun sebelum atau sesudahnya |
| `masuk()` | mengirim nama dan password ke SDDM |
| `onLoginFailed()` | menampilkan pesan password salah |
| `Timer` | memperbarui jam tiap detik |

### 2.3 Jam desktop (Conky + Lua)

**`.config/conky/vision.conf`**

```lua
conky.config = {
  update_interval = 1, double_buffer = true, alignment = 'top_middle', gap_y = 165,
  minimum_width = 440, minimum_height = 245, maximum_width = 440,
  own_window = true, own_window_type = 'normal',
  own_window_hints = 'undecorated,below,sticky,skip_taskbar,skip_pager',
  own_window_argb_visual = true, own_window_argb_value = 0,
  draw_shades = false, draw_borders = false,
  lua_load = os.getenv('HOME') .. '/.config/conky/jam.lua',
  lua_draw_hook_post = 'jam',
}
conky.text = [[ ]]
```

<details>
<summary>Lihat kode <code>.config/conky/jam.lua</code></summary>

```lua
require 'cairo'
pcall(require, 'cairo_xlib')

local function teks(cr, t, cx, y, ukuran, font)
  cairo_select_font_face(cr, font, CAIRO_FONT_SLANT_NORMAL, CAIRO_FONT_WEIGHT_NORMAL)
  cairo_set_font_size(cr, ukuran)
  local e = cairo_text_extents_t:create()
  cairo_text_extents(cr, t, e)
  cairo_move_to(cr, cx - e.width / 2 - e.x_bearing, y)
  cairo_show_text(cr, t)
end

function conky_jam()
  local w = conky_window
  if w == nil then return end
  local cs = cairo_xlib_surface_create(w.display, w.drawable, w.visual, w.width, w.height)
  local cr = cairo_create(cs)
  local hari = {"Minggu","Senin","Selasa","Rabu","Kamis","Jumat","Sabtu"}
  local bulan = {"Januari","Februari","Maret","April","Mei","Juni","Juli","Agustus","September","Oktober","November","Desember"}
  local d = os.date("*t")
  local jam = os.date("%H%M")
  local tengah = w.width / 2

  cairo_set_source_rgba(cr, 1, 1, 1, 1)
  teks(cr, hari[d.wday]..", "..d.day.." "..bulan[d.month].." "..d.year, tengah, 20, 16, "Montserrat")
  cairo_set_line_width(cr, 1)
  cairo_move_to(cr, tengah - 65, 33.5); cairo_line_to(cr, tengah + 65, 33.5); cairo_stroke(cr)

  local x = tengah - 195
  for i = 1, 5 do
    local lebar = (i == 3) and 22 or 87
    if i ~= 3 then
      cairo_set_source_rgba(cr, 0.72, 0.83, 0.94, 0.6)
      cairo_rectangle(cr, x + 0.5, 46.5, lebar, 146); cairo_stroke(cr)
    end
    cairo_set_source_rgba(cr, 1, 1, 1, 1)
    if i == 3 then
      teks(cr, ":", x + lebar / 2, 138, 66, "Montserrat Light")
    else
      local n = (i < 3) and i or i - 1
      teks(cr, jam:sub(n, n), x + lebar / 2, 156, 100, "Montserrat Light")
    end
    x = x + lebar + 5
  end

  teks(cr, "W E L C O M E   T O   V I S I O N   O S", tengah, 220, 14, "Montserrat")
  cairo_destroy(cr)
  cairo_surface_destroy(cs)
end
```

</details>

`vision.conf` mengatur ukuran, posisi (`top_middle`), dan jendela transparan. `teks()` menggambar tulisan tepat di tengah titik tertentu, sedangkan `conky_jam()` menggambar tanggal, empat kotak angka, dan tulisan sambutan memakai Cairo.

### 2.4 Terminal

```bash
PS1='\[\e[1;33m\]★ \[\e[1;36m\]\u\[\e[1;35m\]@\h \[\e[1;32m\]\w \[\e[1;33m\]❯ \[\e[0m\]'
neofetch
[ -r /usr/share/vision-os/banner.txt ] && cat /usr/share/vision-os/banner.txt
```

`PS1` mengatur bentuk prompt: `\u` nama pengguna, `\h` nama komputer, `\w` folder aktif, dan `\e[...m` warna.

### 2.5 Menu Belajar

<details>
<summary>Lihat kode <code>/usr/local/bin/vision-learning</code></summary>

```python
#!/usr/bin/python3
import os, shutil, subprocess, gi
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk, Gdk

MATERI = os.path.expanduser("~/Materi")
os.makedirs(MATERI, exist_ok=True)

APPS = [
    ("VS Code", "Menulis program", ["code"], "vscode"),
    ("Chrome", "Mencari referensi", ["google-chrome"], "google-chrome"),
    ("Firefox", "Menjelajah web", ["firefox"], "firefox"),
    ("Writer", "Membuat laporan", ["libreoffice", "--writer"], "libreoffice-writer"),
    ("Presentasi", "Membuka dan membuat PPT", ["libreoffice", "--impress"], "libreoffice-impress"),
    ("PDF", "Membaca modul", ["libreoffice", "--draw"], "libreoffice-draw"),
    ("VLC", "Memutar video", ["vlc"], "vlc"),
    ("Edlink", "Kelas online kampus", ["google-chrome", "https://edlink.id"], "edlink"),
    ("ChatGPT", "Tanya jawab belajar", ["google-chrome", "https://chatgpt.com"], "help-browser"),
    ("Claude", "Bantu memahami materi", ["google-chrome", "https://claude.ai"], "applications-science"),
]

CSS = b"""
window { background: #0b1430; }
label { color: #eef2ff; }
.judul { font-size: 28px; font-weight: bold; }
.redup { color: #9fb0e0; }
button { background: #16224a; border: 1px solid #2a3a72; border-radius: 12px; padding: 14px; box-shadow: none; text-shadow: none; }
button:hover, button:focus { background: #23377a; border-color: #6f93ff; }
list, list row { background: #101b3d; }
"""

def pesan(teks):
    d = Gtk.MessageDialog(transient_for=win, modal=True, buttons=Gtk.ButtonsType.OK, text=teks)
    d.run(); d.destroy()

def buka(_, cmd, nama):
    if shutil.which(cmd[0]):
        subprocess.Popen(cmd)
    else:
        pesan(nama + " belum terpasang di komputer ini.")

def isi_materi(*_):
    for r in daftar.get_children():
        daftar.remove(r)
    files = sorted(f for f in os.listdir(MATERI) if not f.startswith("."))
    for f in files or ["Belum ada materi. Klik Buka folder lalu salin modulmu ke sana."]:
        row = Gtk.ListBoxRow()
        row.path = os.path.join(MATERI, f) if files else None
        lab = Gtk.Label(label=f, xalign=0, margin=10)
        lab.set_line_wrap(True)
        row.add(lab); daftar.add(row)
    daftar.show_all()

prov = Gtk.CssProvider(); prov.load_from_data(CSS)
Gtk.StyleContext.add_provider_for_screen(Gdk.Screen.get_default(), prov, 800)

win = Gtk.Window(title="Vision Learning")
win.set_default_size(820, 520)
win.set_icon_name("vision-learning")
win.connect("destroy", Gtk.main_quit)
utama = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=16, margin=22)
win.add(utama)

kepala = Gtk.Box(spacing=14)
kepala.pack_start(Gtk.Image.new_from_file("/usr/share/icons/hicolor/scalable/apps/vision-learning.svg"), False, False, 0)
judul = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
for teks, kelas in (("Vision Learning", "judul"), ("Belajar dan praktikum dalam satu tempat", "redup")):
    l = Gtk.Label(label=teks, xalign=0); l.get_style_context().add_class(kelas); judul.add(l)
kepala.pack_start(judul, False, False, 0)
utama.pack_start(kepala, False, False, 0)

isi = Gtk.Box(spacing=18)
utama.pack_start(isi, True, True, 0)

grid = Gtk.Grid(column_spacing=10, row_spacing=10, column_homogeneous=True)
for i, (nama, ket, cmd, ikon) in enumerate(APPS):
    b = Gtk.Button()
    box = Gtk.Box(spacing=12)
    img = Gtk.Image.new_from_icon_name(ikon, Gtk.IconSize.DIALOG); img.set_pixel_size(40)
    box.pack_start(img, False, False, 0)
    t = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
    t.add(Gtk.Label(label=nama, xalign=0))
    k = Gtk.Label(label=ket, xalign=0); k.get_style_context().add_class("redup"); t.add(k)
    box.pack_start(t, False, False, 0)
    b.add(box); b.connect("clicked", buka, cmd, nama)
    grid.attach(b, i % 2, i // 2, 1, 1)
isi.pack_start(grid, False, False, 0)

kanan = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
kanan.add(Gtk.Label(label="Materi", xalign=0))
gulir = Gtk.ScrolledWindow()
daftar = Gtk.ListBox(); daftar.set_activate_on_single_click(False)
daftar.connect("row-activated", lambda _, r: r.path and subprocess.Popen(["xdg-open", r.path]))
gulir.add(daftar)
kanan.pack_start(gulir, True, True, 0)
for teks, aksi in (("Buka folder", lambda _: subprocess.Popen(["xdg-open", MATERI])), ("Muat ulang", isi_materi)):
    b = Gtk.Button(label=teks); b.connect("clicked", aksi); kanan.add(b)
isi.pack_start(kanan, True, True, 0)

isi_materi()
win.show_all()
Gtk.main()
```

</details>

| Fungsi | Kegunaan |
|---|---|
| `APPS` | daftar tombol: nama, keterangan, perintah, ikon |
| `buka()` | menjalankan aplikasi, atau memberi pesan bila belum terpasang |
| `pesan()` | menampilkan kotak pesan |
| `isi_materi()` | membaca isi `~/Materi` ke daftar |

### 2.6 Web Vision OS

**`/usr/local/bin/vision-web`**

```bash
#!/bin/sh
exec python3 /opt/vision-web/server.py "$@"
```

<details>
<summary>Lihat kode <code>/opt/vision-web/server.py</code></summary>

```python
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
```

</details>

<details>
<summary>Lihat kode <code>/opt/vision-web/index.html</code></summary>

```html
<!doctype html><html lang="id"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Vision OS</title>
<style>
*{box-sizing:border-box;margin:0;padding:0}
body{font-family:Montserrat,Inter,"Noto Sans",sans-serif;color:#f1f5ff;background:#050a1c;min-height:100vh}
#bg{position:fixed;inset:0;z-index:-1;background-size:cover;background-position:center}
#bg:after{content:"";position:absolute;inset:0;background:linear-gradient(90deg,#040816bb,#04081655)}
.g{background:#101c3eb8;border:1px solid #ffffff1f;border-radius:18px;backdrop-filter:blur(12px);box-shadow:0 14px 40px #0006}
nav{display:flex;flex-wrap:wrap;gap:12px;align-items:center;justify-content:space-between;padding:18px 36px}
.brand{font-weight:700;letter-spacing:4px;font-size:14px}
.tabs{display:flex;flex-wrap:wrap;gap:4px;background:#0b1535cc;border:1px solid #ffffff18;border-radius:30px;padding:5px}
.tabs a{padding:8px 16px;border-radius:30px;font-size:13px;color:#b4c4e8;text-decoration:none}
.tabs a.on{background:#f1f5ff;color:#0b1535;font-weight:600}
.who{font-size:13px;color:#8fd0ff}
main{max-width:1120px;margin:0 auto;padding:22px 28px 50px;animation:in .45s ease}
@keyframes in{from{opacity:0;transform:translateY(14px)}}
h1{font-size:46px;line-height:1.18;margin:14px 0;text-shadow:0 4px 24px #000a}h1 span{color:#8fd0ff}h2{font-size:28px;margin-bottom:6px}h3{font-size:16px;margin-bottom:12px}
small{color:#f2c27b;letter-spacing:2px;font-size:11px;font-weight:600;text-transform:uppercase}
.sub{color:#a9bbe4;font-size:13px;margin-bottom:22px;line-height:1.6}
button,.btn{font:inherit;font-size:13px;font-weight:600;color:#fff;border:0;cursor:pointer;background:linear-gradient(135deg,#4b8dff,#2a57c4);padding:10px 20px;border-radius:30px;text-decoration:none;display:inline-block}
button.ghost,.btn.ghost{background:#ffffff14;border:1px solid #ffffff38}
button:hover,.btn:hover{filter:brightness(1.18)}
input,select,textarea{font:inherit;font-size:13px;color:#fff;background:#060c22cc;border:1px solid #ffffff2b;border-radius:10px;padding:10px 12px;color-scheme:dark;outline:0}
input:focus,textarea:focus{border-color:#6fb6f2}
.top{display:grid;grid-template-columns:1fr 320px;gap:28px;align-items:start}
.box{padding:22px 24px}.clock{font-size:60px;font-weight:200;line-height:1}
.cards{display:grid;grid-template-columns:repeat(4,1fr);gap:16px;margin-top:30px}
.card{padding:20px;text-decoration:none;color:inherit;border-top:3px solid var(--c);transition:.2s}
.card:hover{transform:translateY(-6px);box-shadow:0 18px 44px #0009}
.card i{font-style:normal;font-size:26px}.card h3{margin:12px 0 4px}.card p{font-size:12px;color:#b4c4e8}
.two{display:grid;grid-template-columns:1fr 1fr;gap:16px;margin-top:16px}
.bar{height:7px;background:#ffffff1c;border-radius:9px;overflow:hidden;margin:12px 0}.bar b{display:block;height:100%;background:#7fe0b5;transition:.4s}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(250px,1fr));gap:16px}
.item{padding:20px}.item p{font-size:12px;color:#a9bbe4;margin:6px 0 14px}
.row{display:flex;gap:8px;flex-wrap:wrap}.row button{padding:8px 14px;font-size:12px}
.file{display:block;width:100%;text-align:left;background:#ffffff0f;border-radius:8px;padding:8px 10px;margin-top:6px;font-weight:400;font-size:12px}
form{display:flex;gap:10px;flex-wrap:wrap;padding:16px;margin-bottom:18px}form .grow{flex:1;min-width:200px}
.task{display:flex;align-items:center;gap:14px;padding:14px 18px;margin-bottom:10px}
.task input{width:22px;height:22px;accent-color:#7fe0b5;cursor:pointer}
.task div{flex:1}.task h4{font-size:14px}.task p{font-size:12px;color:#a9bbe4;margin-top:4px}
.task.done h4{text-decoration:line-through;color:#8392b8}
.tag{font-size:11px;font-weight:600;padding:5px 11px;border-radius:20px;background:#4b8dff33;color:#bcd6ff}
.tag.late{background:#ff6b7a33;color:#ffb6bd}.tag.soon{background:#f2c27b33;color:#ffdca8}.tag.ok{background:#7fe0b533;color:#b6f3d8}
.x{background:none;padding:4px 8px;color:#8ea2cf;font-size:18px}
.week{display:grid;grid-template-columns:repeat(6,1fr);gap:10px}.day{padding:12px;min-height:280px}.day.now{border:2px solid #8fd0ff;box-shadow:0 0 30px #4b8dff55}
.les{border-left:4px solid #7cc4ff;background:#ffffff10;border-radius:10px;padding:10px;margin-top:10px;font-size:11px;color:#b4c4e8;line-height:1.7;position:relative}.les h5{font-size:12px;color:#fff;padding-right:14px}.les .x{position:absolute;right:0;top:2px;font-size:15px}
.paper{background:#eef2fb;color:#1a2444;border-radius:18px;padding:34px 44px;font-size:14px;line-height:2.1}.paper h3{margin:18px 0 4px}.paper ol{padding-left:20px}
textarea{width:100%;min-height:110px;resize:vertical}
.empty{padding:30px;text-align:center;color:#a9bbe4;font-size:13px;line-height:1.8}
#intro{position:fixed;inset:0;z-index:9;display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center;background:#040816e8;transition:opacity .7s;cursor:pointer;padding:20px}
#intro h1{animation:in 1.1s ease}#intro p{color:#8fd0ff;letter-spacing:5px;font-size:13px;animation:in 1.8s ease}
#msg{position:fixed;bottom:22px;left:50%;transform:translateX(-50%);background:#f1f5ff;color:#0b1535;padding:12px 20px;border-radius:30px;font-size:13px;display:none;z-index:8}
@media(max-width:850px){.top,.two{grid-template-columns:1fr}.cards,.week{grid-template-columns:repeat(2,1fr)}h1{font-size:34px}}
</style>
<div id="bg"></div><div id="intro"><small id="ih"></small><h1>Belajar dan praktikum<br>dalam <span>satu tempat.</span></h1><p>VISION OS</p></div>
<nav><div class="brand">VISION OS</div><div class="tabs" id="tabs"></div><div class="who" id="who"></div></nav><main id="m"></main><div id="msg"></div>
<script>
const K=new URLSearchParams(location.search).get('k'),$=s=>document.querySelector(s);
const PAGES={beranda:'Beranda',jadwal:'Jadwal',materi:'Materi',praktikum:'Praktikum',tugas:'Tugas',panduan:'Panduan'};
const HARI=['Senin','Selasa','Rabu','Kamis','Jumat','Sabtu'];
let S,D,timer=null,left=1500;
const esc=s=>String(s??'').replace(/[&<>"']/g,c=>'&#'+c.charCodeAt(0)+';');
const api=(u,b)=>fetch(u,{method:b?'POST':'GET',headers:{'X-K':K},body:b?JSON.stringify(b):undefined}).then(r=>r.json());
const save=()=>api('/api/save',D);
function toast(t){const m=$('#msg');m.textContent=t;m.style.display='block';setTimeout(()=>m.style.display='none',5000)}
async function buka(what,root,path){const r=await api('/api/open',{what,root,path});toast(r.error||'Membuka…')}
const act=(t,what,root,path,cls='')=>`<button class="${cls}" data-o="${esc(JSON.stringify([what,root,path]))}">${t}</button>`;
const sorted=()=>[...D.tugas].sort((a,b)=>a.selesai-b.selesai||(a.deadline||'9').localeCompare(b.deadline||'9'));
function tag(t){if(t.selesai)return['ok','Selesai'];if(!t.deadline)return['','Tanpa deadline'];const ms=new Date(t.deadline)-Date.now();if(ms<0)return['late','Terlambat'];const h=ms/36e5;if(h<24)return['soon',h<1?'Kurang dari 1 jam':Math.floor(h)+' jam lagi'];return[h<72?'soon':'',Math.floor(h/24)+' hari lagi']}
const fmt=d=>d?new Date(d).toLocaleString('id-ID',{weekday:'long',day:'numeric',month:'long',hour:'2-digit',minute:'2-digit'}):'Belum ada deadline';
function taskRow(t){const[c,l]=tag(t);return `<div class="task g ${t.selesai?'done':''}"><input type="checkbox" data-c="${t.id}" ${t.selesai?'checked':''}><div><h4>${esc(t.judul)}</h4><p>${t.matkul?esc(t.matkul)+' · ':''}${fmt(t.deadline)}</p></div><span class="tag ${c}">${l}</span><button class="x" data-dt="${t.id}" title="Hapus">×</button></div>`}
const lesson=(j,del)=>`<div class="les"><h5>${esc(j.matkul)}</h5>${esc(j.jam)}<br>${esc(j.ruang)}${del?`<button class="x" data-dj="${j.id}">×</button>`:''}</div>`;
const today=()=>D.jadwal.filter(j=>+j.hari===new Date().getDay()-1).sort((a,b)=>a.jam.localeCompare(b.jam));
const V={
beranda(){const h=new Date().getHours(),sapa=h<11?'Selamat pagi':h<15?'Selamat siang':h<18?'Selamat sore':'Selamat malam';
 const n=D.tugas.length,done=D.tugas.filter(t=>t.selesai).length,next=sorted().filter(t=>!t.selesai).slice(0,3);
 return `<div class="top"><div><small>${sapa}, ${esc(S.user)}@${esc(S.host)}</small><h1>Belajar dan praktikum<br>dalam <span>satu tempat.</span></h1><p class="sub">Atur jadwal, buka materi, kerjakan praktikum, dan pantau tugasmu.</p><a class="btn" href="#praktikum">Mulai Praktikum →</a> <a class="btn ghost" href="#tugas">Tambah Tugas</a></div>
 <div class="box g"><div class="clock" id="jam"></div><p class="sub" id="tgl" style="margin:6px 0 16px"></p><small>Kelas hari ini</small>${today().map(j=>lesson(j)).join('')||'<p class="sub" style="margin:10px 0 0">Tidak ada kelas.</p>'}</div></div>
 <div class="cards">${[['jadwal','📅','Jadwal',D.jadwal.length+' kelas','#7cc4ff'],['materi','📚','Materi',S.materi.length+' isi di ~/Materi','#f2c27b'],['praktikum','💻','Praktikum',S.praktikum.length+' isi di ~/Praktikum','#7fe0b5'],['tugas','✅','Tugas',(n-done)+' belum selesai','#c4a8ff']].map(([a,i,t,p,c])=>`<a class="card g" style="--c:${c}" href="#${a}"><i>${i}</i><h3>${t}</h3><p>${p}</p></a>`).join('')}</div>
 <div class="two"><div class="box g"><h3>Progres tugas</h3><div class="bar"><b style="width:${n?done/n*100:0}%"></b></div><p class="sub">${done} dari ${n} tugas selesai</p>${next.map(taskRow).join('')}</div>
 <div class="box g"><h3>Timer fokus</h3><div class="clock" id="fokus"></div><div class="row" style="margin:14px 0 22px"><button id="go">${timer?'Jeda':'Mulai'}</button><button class="ghost" id="rst">Ulang</button></div><h3>Catatan cepat</h3><textarea id="note" placeholder="Tulis apa saja, tersimpan otomatis">${esc(D.catatan)}</textarea></div></div>`},
jadwal(){const now=new Date().getDay()-1;return `<h2>Jadwal Kuliah</h2><p class="sub">Isi sekali, hari ini otomatis disorot.</p><form class="g" id="fj"><select name="hari">${HARI.map((h,i)=>`<option value="${i}">${h}</option>`).join('')}</select><input name="matkul" class="grow" placeholder="Mata kuliah" required><input name="jam" type="time" required><input name="ruang" placeholder="Ruang"><button>Tambah</button></form>
 <div class="week">${HARI.map((h,i)=>`<div class="day g ${i===now?'now':''}"><h3>${h}</h3>${D.jadwal.filter(j=>+j.hari===i).sort((a,b)=>a.jam.localeCompare(b.jam)).map(j=>lesson(j,1)).join('')}</div>`).join('')}</div>`},
materi(){return `<h2>Materi</h2><p class="sub">Diambil dari folder ~/Materi. Taruh berkas di sana, lalu muat ulang halaman.</p><form class="g"><input id="cari" class="grow" placeholder="Cari materi…">${act('Buka folder Materi','folder','materi','')}</form>
 ${S.materi.length?`<div class="grid">${S.materi.map(x=>`<div class="item g" data-s="${esc((x.nama+' '+x.berkas.join(' ')).toLowerCase())}"><h3>${x.folder?'📁':'📄'} ${esc(x.nama)}</h3><p>${x.folder?x.berkas.length+' berkas':'Berkas'}</p>${x.folder?x.berkas.slice(0,6).map(f=>act(esc(f),'folder','materi',x.nama+'/'+f,'file')).join(''):''}<div class="row" style="margin-top:12px">${act('Buka','folder','materi',x.nama)}</div></div>`).join('')}</div>`:'<div class="empty g">Folder Materi masih kosong.</div>'}`},
praktikum(){return `<h2>Ruang Praktikum</h2><p class="sub">Diambil dari folder ~/Praktikum. Pilih Terminal atau VS Code.</p><form class="g"><div class="grow" style="align-self:center;font-size:13px">Seluruh folder praktikum</div>${act('Terminal','terminal','praktikum','')}${act('VS Code','code','praktikum','')}${act('Folder','folder','praktikum','','ghost')}</form>
 ${S.praktikum.length?`<div class="grid">${S.praktikum.map(x=>`<div class="item g"><h3>${x.folder?'📁':'📄'} ${esc(x.nama)}</h3><p>${x.folder?x.berkas.length+' berkas':'Berkas'}</p><div class="row">${act('Terminal','terminal','praktikum',x.nama)}${act('VS Code','code','praktikum',x.nama)}${act(x.folder?'Folder':'Buka','folder','praktikum',x.nama,'ghost')}</div></div>`).join('')}</div>`:'<div class="empty g">Folder Praktikum masih kosong.<br>Isi dengan folder praktikummu, lalu muat ulang halaman.</div>'}`},
tugas(){return `<h2>Daftar Tugas</h2><p class="sub">Centang kalau sudah selesai. Deadline terdekat ada di atas.</p><form class="g" id="ft"><input name="judul" class="grow" placeholder="Judul tugas" required><input name="matkul" placeholder="Mata kuliah"><input name="deadline" type="datetime-local" required><button>Tambah tugas</button></form>${sorted().map(taskRow).join('')||'<div class="empty g">Belum ada tugas. Tambahkan di atas.</div>'}`},
panduan(){return `<h2>Buku Panduan</h2><p class="sub">Cara memakai Vision OS.</p><div class="paper"><h3>1. Memulai</h3><ol><li>Masuk memakai akunmu di layar login.</li><li>Halaman ini terbuka otomatis, atau klik ikon Selamat Datang di desktop.</li></ol><h3>2. Jadwal</h3>Pilih hari, isi mata kuliah, jam, dan ruang, lalu tekan Tambah.<h3>3. Materi</h3>Simpan berkas materi di folder <b>Materi</b>, lalu buka dari menu Materi.<h3>4. Praktikum</h3>Simpan proyek di folder <b>Praktikum</b>. Setiap folder bisa dibuka di Terminal atau VS Code.<h3>5. Tugas</h3>Isi judul dan deadline. Centang jika sudah selesai, tekan × untuk menghapus.<h3>6. Jika ada masalah</h3>Muat ulang halaman, atau tutup browser lalu klik ikon Selamat Datang lagi.</div>`}};
function tick(){const d=new Date(),j=$('#jam');if(j){j.textContent=d.toTimeString().slice(0,5);$('#tgl').textContent=d.toLocaleDateString('id-ID',{weekday:'long',day:'numeric',month:'long',year:'numeric'})}
 const f=$('#fokus');if(f)f.textContent=String(Math.floor(left/60)).padStart(2,'0')+':'+String(left%60).padStart(2,'0')}
function render(){if(!D)return;const p=V[location.hash.slice(1)]?location.hash.slice(1):'beranda';$('#tabs').innerHTML=Object.entries(PAGES).map(([k,v])=>`<a href="#${k}" class="${k===p?'on':''}">${v}</a>`).join('');$('#m').innerHTML=V[p]();tick()}
const id=()=>Date.now().toString(36);
document.addEventListener('click',e=>{const b=e.target.closest('button');if(!b)return;
 if(b.dataset.o){e.preventDefault();buka(...JSON.parse(b.dataset.o))}
 else if(b.dataset.dt){D.tugas=D.tugas.filter(t=>t.id!==b.dataset.dt);save();render()}
 else if(b.dataset.dj){D.jadwal=D.jadwal.filter(j=>j.id!==b.dataset.dj);save();render()}
 else if(b.id==='go'){if(timer){clearInterval(timer);timer=null}else timer=setInterval(()=>{if(--left<=0){clearInterval(timer);timer=null;left=1500;toast('Waktu fokus selesai, istirahat dulu');b.textContent='Mulai'}tick()},1000);b.textContent=timer?'Jeda':'Mulai'}
 else if(b.id==='rst'){clearInterval(timer);timer=null;left=1500;render()}});
document.addEventListener('change',e=>{const c=e.target.dataset.c;if(c){D.tugas.find(t=>t.id===c).selesai=e.target.checked;save();render()}});
document.addEventListener('input',e=>{if(e.target.id==='note'){D.catatan=e.target.value;save()}if(e.target.id==='cari'){const q=e.target.value.toLowerCase();document.querySelectorAll('[data-s]').forEach(x=>x.hidden=!x.dataset.s.includes(q))}});
document.addEventListener('submit',e=>{e.preventDefault();const o=Object.fromEntries(new FormData(e.target));if(e.target.id==='ft')D.tugas.push({id:id(),selesai:false,...o});else if(e.target.id==='fj')D.jadwal.push({id:id(),...o});else return;save();render()});
addEventListener('hashchange',render);setInterval(tick,1000);
const intro=$('#intro'),tutup=()=>{intro.style.opacity=0;setTimeout(()=>intro.remove(),700)};
if(sessionStorage.intro)intro.remove();else{intro.onclick=tutup;setTimeout(tutup,3500);sessionStorage.intro=1}
(async()=>{$('#bg').style.backgroundImage=`url(/bg?k=${K})`;S=await api('/api/state');D=Object.assign({tugas:[],jadwal:[],catatan:''},S.data);$('#who').textContent=S.user+'@'+S.host;if($('#ih'))$('#ih').textContent=S.host;render()})();
</script></html>
```

</details>

| Fungsi server | Kegunaan |
|---|---|
| `listing()` | membaca folder Materi atau Praktikum |
| `state()` | mengirim nama pengguna, data tersimpan, dan daftar berkas |
| `buka()` | membuka berkas, terminal, atau VS Code; lokasi di luar folder ditolak |
| `ok()` | memeriksa token rahasia |
| `do_GET()` / `do_POST()` | mengirim data / menyimpan dan menjalankan aksi |

Di halaman web: `render()` menggambar menu aktif, `api()` berbicara dengan server, `tag()` menghitung sisa deadline, `tick()` menjalankan jam dan timer, dan `esc()` mencegah teks dibaca sebagai HTML.

Keamanannya: server hanya mendengarkan di `127.0.0.1`, memakai token acak, dan memeriksa jalur berkas.

### 2.7 Layanan pemeriksa

**`services/vision-health.sh`**

```bash
#!/usr/bin/env bash
# Baca source ini. Ubah prasyarat produk, bukan angka pengukuran.
set -euo pipefail
cpu="$(LC_ALL=C awk '{print $1}' /proc/loadavg)"
memory="$(LC_ALL=C awk '/MemTotal:/ {total=$2} /MemAvailable:/ {avail=$2} END {printf "%.1f%%",100*(total-avail)/total}' /proc/meminfo)"
disk="$(LC_ALL=C df -P / | awk 'NR==2 {print $5}')"
uptime="$(LC_ALL=C awk '{printf "%.0f seconds",$1}' /proc/uptime)"
printf 'CPU_LOAD_1M=%s\nMEMORY_USED=%s\nDISK_USED=%s\nUPTIME=%s\n' \
  "$cpu" "$memory" "$disk" "$uptime"
if command -v cc >/dev/null 2>&1; then
  printf 'COMPILER=available\n'
else
  printf 'COMPILER=missing\n'
fi
printf '%s\n' VISION_READY
```

**`configs/systemd/vision-health.service`**

```ini
[Unit]
Description=Vision OS readiness and resource report
After=local-fs.target

[Service]
Type=oneshot
RemainAfterExit=yes
DynamicUser=yes
ExecStart=/usr/local/lib/vision-os/team-health
NoNewPrivileges=yes
PrivateTmp=yes
ProtectSystem=strict
ProtectHome=yes
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
```

Skrip membaca beban CPU, pemakaian memori dan disk, lama menyala, serta ketersediaan compiler, lalu mencetak `VISION_READY`. `DynamicUser=yes` membuatnya berjalan dengan akun sementara, dan `ProtectSystem=strict` membuat sistem hanya bisa dibaca.

```bash
systemctl status vision-health.service
journalctl -u vision-health.service
```

---

## Bab 3: Otomasi aman

### Materi
- **Otomasi**: perubahan manual ditulis menjadi skrip agar bisa diulang.
- **Dry run**: melihat rencana tanpa mengubah sistem.
- **Idempoten**: dijalankan dua kali, yang kedua tidak mengubah apa pun.
- **Checksum**: sidik jari file untuk mendeteksi perubahan atau kerusakan.
- **Cadangan**: file lama disimpan sebelum ditimpa.

```
kumpulkan.sh  →  install.sh  →  configure.sh  →  custom-test.sh
```

### 3.1 Fungsi bersama

**`scripts/lib/vision.sh`**

```bash
#!/usr/bin/env bash
# Fungsi bersama untuk skrip otomasi Vision OS
set -euo pipefail
PROJECT_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
DRY_RUN=0
SNAPSHOT_NAME=""

die() { echo "GAGAL: $*" >&2; exit 1; }

parse_args() {
  while [ $# -gt 0 ]; do
    case $1 in
      --dry-run) DRY_RUN=1 ;;
      --confirm-snapshot) [ $# -ge 2 ] || die "nama snapshot belum diisi"; SNAPSHOT_NAME=$2; shift ;;
      *) die "argumen tidak dikenal: $1" ;;
    esac
    shift
  done
  [ -n "$SNAPSHOT_NAME" ] || die "wajib --confirm-snapshot NAMA (buat snapshot dulu di VirtualBox)"
}

require_supported_target() {
  . /etc/os-release
  [ "$ID" = ubuntu ] && [ "$VERSION_ID" = 24.04 ] || die "hanya untuk Ubuntu 24.04"
  [ -d /run/systemd/system ] || die "harus di VM yang sedang berjalan, bukan chroot"
  [ "$DRY_RUN" = 1 ] || [ "$(id -u)" = 0 ] || die "jalankan dengan sudo"
}

run_cmd() {
  if [ "$DRY_RUN" = 1 ]; then echo "[dry-run] $*"; else "$@"; fi
}
```

`set -euo pipefail` menghentikan skrip saat ada error atau variabel kosong. `die` berhenti dengan pesan, `parse_args` membaca pilihan, `require_supported_target` menolak sistem yang salah, dan `run_cmd` hanya mencetak perintah saat dry run.

### 3.2 Mengumpulkan kustomisasi

<details>
<summary>Lihat kode <code>scripts/kumpulkan.sh</code></summary>

```bash
#!/usr/bin/env bash
# Menyalin kustomisasi Vision OS (hanya yang dipilih) ke configs/custom/
# Jalankan TANPA sudo dari akun desain
source "$(dirname "$0")/lib/vision.sh"
[ "$(id -u)" != 0 ] || die "jalankan tanpa sudo"
OUT="$PROJECT_ROOT/configs/custom"
ROOT="$OUT/root"
rm -rf "$OUT"
mkdir -p "$ROOT/etc/skel" "$PROJECT_ROOT/packages"

ambil() {  # salin file/folder sistem dengan alamat yang sama
  [ -e "$1" ] || { echo "dilewati (tidak ada): $1"; return 0; }
  mkdir -p "$ROOT$(dirname "$1")"
  cp -rL --preserve=mode "$1" "$ROOT$(dirname "$1")/"
}

# aset sistem, layar login, web, dan pengaturan boot
for p in /usr/share/sddm/themes/vision /etc/sddm.conf.d/vision.conf \
  /usr/share/backgrounds/vision /usr/share/vision-os /usr/share/pixmaps/vision-os.svg \
  /opt/vision-web /usr/local/bin/vision-web /etc/xdg/autostart/vision-web.desktop \
  /etc/default/grub.d/99-vision.cfg /etc/initramfs-tools/conf.d/vision-splash \
  /etc/systemd/system/plymouth-quit.service.d/tahan.conf; do
  ambil "$p"
done

# tema splash yang sedang aktif
F=$(readlink -f /usr/share/plymouth/themes/default.plymouth)
ambil "$(dirname "$F")"
IMG=$(sed -n 's/^ImageDir=//p' "$F")
[ "$IMG" = "$(dirname "$F")" ] || ambil "$IMG"
echo "$F" > "$OUT/plymouth.txt"
grep -xE 'vmwgfx|vboxvideo' /etc/initramfs-tools/modules > "$OUT/modules.txt" 2>/dev/null || true

# profil pengguna baru (/etc/skel): hanya daftar ini
cd "$HOME"
for p in .config/xfce4 .config/gtk-3.0 .config/gtk-4.0 .config/conky .config/autostart \
  .config/neofetch .config/mimeapps.list .local/share/applications .local/share/icons \
  .local/share/themes .local/share/fonts .themes .icons .bashrc Desktop/selamat-datang.desktop; do
  [ -e "$p" ] && cp -rL --preserve=mode --parents "$p" "$ROOT/etc/skel/"
done

rm -f "$ROOT"/etc/skel/.config/xfce4/desktop/icons.screen*.rc "$ROOT"/etc/skel/.config/gtk-3.0/bookmarks "$ROOT"/etc/skel/.local/share/applications/chrome-*.desktop
source "$PROJECT_ROOT/scripts/semua.sh"
# file di home yang dirujuk pengaturan dipindah ke /usr/share
{ grep -rhoI "$HOME/[^\"'<>;:) ]*" "$ROOT/etc/skel" || true; } | sort -ur | while read -r f; do
  [ -f "$f" ] || continue
  r=${f#"$HOME"/}
  mkdir -p "$ROOT/usr/share/vision-os/assets/$(dirname "$r")"
  cp -L --preserve=mode "$f" "$ROOT/usr/share/vision-os/assets/$r"
  { grep -rlIF -- "$f" "$ROOT" || true; } | while read -r t; do
    sed -i "s|$f|/usr/share/vision-os/assets/$r|g" "$t"
  done
done

# pengaturan terminal menjadi default sistem
D="$ROOT/etc/dconf/db/local.d"
mkdir -p "$D" "$ROOT/etc/dconf/profile"
dconf dump /org/gnome/terminal/ | sed 's|^\[/\]$|[org/gnome/terminal]|; t; s|^\[\(.*\)\]$|[org/gnome/terminal/\1]|' > "$D/50-vision-terminal"
printf 'user-db:user\nsystem-db:local\n' > "$ROOT/etc/dconf/profile/user"

# daftar paket yang dipakai
for p in xfce4 xfce4-terminal xfce4-whiskermenu-plugin gnome-terminal sddm conky-all neofetch \
  plymouth-themes papirus-icon-theme ukui-themes fonts-montserrat fonts-bebas-neue \
  evince dconf-cli python3 qml-module-qtquick2 qml-module-qtquick-window2; do
  dpkg -s "$p" >/dev/null 2>&1 && echo "$p"
done > "$PROJECT_ROOT/packages/vision.list" || true

find "$ROOT" -name __pycache__ -type d -exec rm -rf {} +
(cd "$ROOT" && find . -type f -print0 | sort -z | xargs -0 sha256sum) > "$OUT/manifest.sha256"
echo "TERKUMPUL: $(wc -l < "$OUT/manifest.sha256") file, $(wc -l < "$PROJECT_ROOT/packages/vision.list") paket"
if grep -rnI -- "$HOME" "$ROOT"; then echo "PERIKSA: baris di atas masih menyebut $HOME"; fi
```

</details>

<details>
<summary>Lihat kode <code>scripts/semua.sh</code></summary>

```bash
# Menyalin seluruh home ke /etc/skel, kecuali rahasia, cache, dan bahan build
{ tar -C "$HOME" --warning=no-file-changed \
  --exclude=./.cache --exclude=./snap --exclude=./.mozilla --exclude=./.ssh --exclude=./.gnupg --exclude=./.pki \
  --exclude=./.local/share/keyrings --exclude=./.local/share/Trash \
  --exclude=./.config/google-chrome --exclude=./.config/chromium --exclude=./.config/Code \
  --exclude=./.config/gh --exclude=./.git-credentials --exclude=./.netrc \
  --exclude='./.*_history' --exclude=./.lesshst --exclude=./.Xauthority --exclude=./.ICEauthority \
  --exclude='./.xsession-errors*' --exclude=./.sudo_as_admin_successful \
  --exclude=./.config/gtk-3.0/bookmarks --exclude='./.config/xfce4/desktop/icons.screen*.rc' \
  --exclude='./.local/share/applications/chrome-*.desktop' \
  --exclude=./trpl-customos-project --exclude=./cubic-vision --exclude=./iso \
  --exclude='*.iso' --exclude='*.deb' --exclude='*.log' --exclude='*.tmp' --exclude='panel-cadangan.xml' --exclude=./.config/ibus --exclude=./.config/calibre --exclude=./.config/vlc --exclude=./.config/libreoffice --exclude=./.config/QtProject.conf --exclude=./.local/share/recently-used.xbel --exclude=./.local/share/xorg --exclude=./.local/share/pki --exclude=./.gnome --exclude='./team-customos-source.tar.gz' --exclude='./pasang-*.sh' \
  -cf - . || [ $? = 1 ]; } | tar -C "$ROOT/etc/skel" -xf - --overwrite
```

</details>

`ambil()` menyalin file sistem dengan alamat yang sama. `semua.sh` menyalin isi home ke `/etc/skel` kecuali kunci, password, cache, riwayat, dan bahan build. Setelah itu dibuat daftar paket dan `manifest.sha256`.

> Catatan: `displays.xml` ikut tersalin, baik oleh salinan `.config/xfce4` di `kumpulkan.sh` maupun oleh `semua.sh`. Ini penyebab layar hitam setelah instalasi ISO.

### 3.3 Memasang

**`scripts/install.sh`**

```bash
#!/usr/bin/env bash
# Memasang paket dari packages/vision.list
source "$(dirname "$0")/lib/vision.sh"
parse_args "$@"
require_supported_target
LIST="$PROJECT_ROOT/packages/vision.list"
[ -s "$LIST" ] || die "daftar paket kosong, jalankan kumpulkan.sh dulu"
mapfile -t PKG < "$LIST"
run_cmd apt-get update
run_cmd env DEBIAN_FRONTEND=noninteractive apt-get install -y "${PKG[@]}"
echo "SELESAI: ${#PKG[@]} paket"
```

<details>
<summary>Lihat kode <code>scripts/configure.sh</code></summary>

```bash
#!/usr/bin/env bash
# Memasang kustomisasi Vision OS. Aman diulang.
source "$(dirname "$0")/lib/vision.sh"
parse_args "$@"
require_supported_target
OUT="$PROJECT_ROOT/configs/custom"
ROOT="$OUT/root"
STATE=/var/lib/vision-os
BACKUP="/var/backups/vision-os/pa3-$(date +%Y%m%dT%H%M%S)"

# 1. periksa semua sumber sebelum mengubah apa pun
[ -s "$OUT/manifest.sha256" ] || die "manifest tidak ada, jalankan kumpulkan.sh dulu"
(cd "$ROOT" && sha256sum --quiet -c ../manifest.sha256) || die "isi sumber berubah atau hilang"
F=$(cat "$OUT/plymouth.txt")
[ -f "$ROOT$F" ] || die "tema splash tidak ada di sumber"

# 2. resep tim dari PA2 (sekali untuk tiap versi manifest)
M="$PROJECT_ROOT/build/team-overlay"
if [ -d "$M" ]; then
  SUM=$(find "$M" -type f -print0 | sort -z | xargs -0 -r cat | sha256sum | cut -d' ' -f1)
  if [ "$(cat $STATE/recipe.sha 2>/dev/null || true)" != "$SUM" ]; then
    run_cmd python3 "$PROJECT_ROOT/tools/team-studio/recipe.py" apply --root "$PROJECT_ROOT" \
      --mode vm --confirm-snapshot "$SNAPSHOT_NAME"
    run_cmd mkdir -p $STATE
    [ "$DRY_RUN" = 1 ] || echo "$SUM" > $STATE/recipe.sha
  fi
fi

# 3. salin file yang berbeda saja, file lama dicadangkan
changed=0
while IFS= read -r -d '' s; do
  d=${s#"$ROOT"}
  [ -f "$d" ] && cmp -s "$s" "$d" && continue
  changed=$((changed + 1))
  mode=0644
  if [ -x "$s" ]; then mode=0755; fi
  if [ -e "$d" ] && [ "$DRY_RUN" = 0 ]; then
    mkdir -p "$BACKUP$(dirname "$d")"
    cp -a "$d" "$BACKUP$d"
  fi
  run_cmd install -D -m "$mode" -o root -g root "$s" "$d"
done < <(find "$ROOT" -type f -print0 | sort -z)

# 4. aktivasi, hanya jika ada yang berubah
if [ "$changed" -gt 0 ]; then
  while read -r mod; do
    grep -qx "$mod" /etc/initramfs-tools/modules || run_cmd sh -c "echo $mod >> /etc/initramfs-tools/modules"
  done < "$OUT/modules.txt"
  run_cmd dconf update
  run_cmd sh -c 'echo /usr/bin/sddm > /etc/X11/default-display-manager'
  run_cmd systemctl daemon-reload
  run_cmd systemctl enable --force sddm
  run_cmd update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth "$F" 200
  run_cmd update-alternatives --set default.plymouth "$F"
  run_cmd update-initramfs -u
  run_cmd update-grub
fi

# 5. cara lama (menyalin seluruh home) dimatikan, sesuai aturan PA3
if [ -f /usr/local/sbin/adduser.local ]; then
  run_cmd mv /usr/local/sbin/adduser.local /usr/local/sbin/adduser.local.nonaktif
fi

if [ "$DRY_RUN" = 1 ]; then echo "RENCANA changed=$changed (tidak ada yang diubah)"
else
  echo "APPLIED changed=$changed"
  if [ -d "$BACKUP" ]; then echo "Cadangan: $BACKUP"; fi
fi
```

</details>

`configure.sh` bekerja berurutan: memeriksa checksum, menjalankan resep tim, menyalin hanya file yang berbeda sambil mencadangkan, mengaktifkan login dan splash bila ada perubahan, lalu mematikan cara lama.

### 3.4 Pengujian

<details>
<summary>Lihat kode <code>tests/custom-test.sh</code></summary>

```bash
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
```

</details>

`cek()` menjalankan satu uji dan mencatat PASS atau FAIL. `web()` menguji server: menjawab, menolak tanpa token, dan menolak akses ke luar folder.

### Cara menjalankan

```bash
bash scripts/kumpulkan.sh
sudo bash scripts/install.sh --confirm-snapshot sebelum-pa3
bash scripts/configure.sh --dry-run --confirm-snapshot sebelum-pa3
sudo bash scripts/configure.sh --confirm-snapshot sebelum-pa3
bash tests/custom-test.sh
```

| Uji | Hasil |
|---|---|
| Dry run | rencana 30 perubahan |
| Penerapan pertama | 33 perubahan |
| Penerapan kedua | 0 perubahan |
| Sumber dirusak | ditolak |
| Akun baru dan reboot | tampilan tetap |
| `custom-test.sh` | 7 PASS, 0 FAIL |

Reproduksi di VM bersih oleh anggota lain belum dilakukan.

---

## Bab 4: Rilis ISO

### Materi
- **ISO** adalah citra disk yang bisa dipakai untuk boot dan memasang sistem.
- **SquashFS** adalah sistem file terkompresi berisi sistem di dalam ISO.
- **Cubic** membongkar ISO, memberi terminal di dalamnya, lalu membungkusnya lagi.
- **Casper** menyiapkan sesi live dan pengguna sementara.
- **Calamares** adalah installer yang menyalin sistem ke disk.

### Langkah
1. Pasang Cubic, pilih folder proyek dan ISO Kubuntu 24.04.4.
2. Masukkan arsip source, lalu pasang paket, VS Code, dan Chrome.
3. Jalankan `image.sh` di terminal Cubic.
4. Pasang `ukui-themes`, Dart, dan aplikasi yang kurang.
5. Salin `vision-learning` dari VM desain.
6. Hapus `/opt/vision-build`, lalu Generate.

### Kode: skrip kecil pemasang overlay

```python
import sys
from pathlib import Path
sys.path.insert(0, 'tools/team-studio')
import recipe
root = Path.cwd()
if (root / 'build/team-overlay-manifest.json').exists():
    print('APPLIED overlay changed=%d' % recipe.install_manifest(root, Path('/')))
else:
    print('overlay tim tidak ada, dilewati')
```

Skrip ini memakai fungsi pemasang milik kit (checksum tetap diperiksa), tetapi melewati deteksi chroot yang tidak mengenali Cubic.

### Kode: resep image

<details>
<summary>Lihat kode <code>image.sh</code></summary>

```bash
#!/usr/bin/env bash
# Resep image: menerapkan Vision OS ke filesystem ISO (hanya di terminal Cubic)
set -euo pipefail
[ -d /opt/vision-build/source ] || { echo "GAGAL: jalankan di terminal Cubic"; exit 1; }
cd /opt/vision-build/source
ROOT="$PWD/configs/custom/root"
(cd "$ROOT" && sha256sum --quiet -c ../manifest.sha256)

echo "== 1. resep tim"
python3 /opt/vision-build/overlay.py

echo "== 2. file Vision OS"
while IFS= read -r -d '' s; do
  d=${s#"$ROOT"}
  if [ -L "$s" ]; then mkdir -p "$(dirname "$d")"; cp -P --remove-destination "$s" "$d"; continue; fi
  mode=0644; if [ -x "$s" ]; then mode=0755; fi
  install -D -m "$mode" "$s" "$d"
done < <(find "$ROOT" \( -type f -o -type l \) -print0)

echo "== 3. desktop Xfce untuk live dan hasil instalasi"
DEBIAN_FRONTEND=noninteractive apt-get install -y plymouth-label plymouth-themes
mkdir -p /var/lib/vision-os/sesi-nonaktif/x /var/lib/vision-os/sesi-nonaktif/wayland
for f in /usr/share/xsessions/plasma*.desktop; do [ -e "$f" ] && mv "$f" /var/lib/vision-os/sesi-nonaktif/x/; done
for f in /usr/share/wayland-sessions/plasma*.desktop; do [ -e "$f" ] && mv "$f" /var/lib/vision-os/sesi-nonaktif/wayland/; done
cp /usr/share/xsessions/xfce.desktop /usr/share/xsessions/kubuntu-live-environment.desktop

sed -i '/USERNAME=\|USERFULLNAME=\|HOST=\|FLAVOUR=/d' /etc/casper.conf
printf 'export USERNAME="vision"\nexport USERFULLNAME="Vision OS"\nexport HOST="vision-os"\nexport FLAVOUR="Kubuntu"\n' >> /etc/casper.conf

printf '[Desktop Entry]\nType=Application\nName=Instal Vision OS\nTryExec=calamares\nExec=sh -c "sudo -E calamares"\nIcon=system-software-install\nCategories=System;\n' > /usr/share/applications/instal-vision-os.desktop

echo "== 4. login, service, terminal"
echo /usr/bin/sddm > /etc/X11/default-display-manager
if [ -f configs/custom/modules.txt ]; then
  while read -r mod; do grep -qx "$mod" /etc/initramfs-tools/modules || echo "$mod" >> /etc/initramfs-tools/modules; done < configs/custom/modules.txt
fi
dconf update
systemctl --root=/ enable sddm.service
systemctl --root=/ set-default graphical.target
if [ -f /etc/systemd/system/vision-health.service ]; then systemctl --root=/ enable vision-health.service; fi

echo "== 5. splash"
F=$(cat configs/custom/plymouth.txt)
update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth "$F" 200
update-alternatives --set default.plymouth "$F"
update-initramfs -u -k all

echo "== 6. pemeriksaan"
X=/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml
for n in ThemeName IconThemeName; do
  t=$(sed -n "s/.*name=\"$n\" type=\"string\" value=\"\([^\"]*\)\".*/\1/p" "$X" 2>/dev/null | head -n1 || true)
  if [ -n "$t" ] && ! ls -d /usr/share/themes/"$t" /usr/share/icons/"$t" /etc/skel/.themes/"$t" /etc/skel/.icons/"$t" >/dev/null 2>&1; then echo "PERIKSA: $n $t belum ada"; fi
done
readlink -f /usr/share/plymouth/themes/default.plymouth
ls /usr/share/xsessions
echo "TERAPKAN SELESAI"
```

</details>

| Bagian | Fungsi |
|---|---|
| 1 | memasang overlay tim |
| 2 | menyalin file Vision OS dengan izin yang benar |
| 3 | mengganti sesi Plasma dengan Xfce, mengatur pengguna live, menambah menu installer |
| 4 | mengaktifkan SDDM, terminal, dan layanan |
| 5 | memilih splash dan membangun ulang initramfs |
| 6 | memeriksa tema dan sesi |

### Perintah tambahan

```bash
apt-get install -y ukui-themes build-essential flameshot fonts-dancingscript gimp inkscape \
  python3-pip python3-venv ubuntu-wallpapers vlc xournalpp zenity virtualbox-guest-utils virtualbox-guest-x11
apt-get install -y dart     # setelah repo dan kunci Dart disalin
cd / && rm -rf /opt/vision-build && apt-get clean
```

---

## Memasang di VM baru

1. Cek ISO di Windows:
   ```powershell
   certutil -hashfile "vision-os-1.0.0-rc1-amd64.iso" MD5
   ```
2. VirtualBox → **New**: Linux, Ubuntu (64-bit), jangan pakai unattended installation.
3. RAM **4096 MB**, CPU **2**, **EFI** aktif, disk **40 GB** (uji kelompok memakai 25 GB).
4. Display: **VMSVGA**, video memory **128 MB**, 3D acceleration mati.
5. Start, pilih **Kubuntu (safe graphics)**.
6. Di desktop live, buka terminal:
   ```bash
   sudo -E calamares
   ```
7. Pilih bahasa dan lokasi, **Erase disk** (hanya disk virtual kosong), buat akun, **Install**.
8. Jangan langsung restart. Matikan VM, lepas ISO di **Settings → Storage**, lalu Start.
9. Login. Bila desktop hitam, jalankan perbaikan nomor 6 di bawah.

---

## Analisis kesalahan dan solusi

### 1. Masuk menu UEFI, tidak bisa boot
- **Penyebab:** tipe VM masih *Other* 32-bit.
- **Solusi:** ganti ke Ubuntu 64-bit, RAM 4 GB, EFI aktif.
- **Pencegahan:** cek ikon VM bertuliskan x64.

### 2. `Failed to open the disk image file` (`VERR_NOT_SUPPORTED`)
- **Analisis:** ukuran salinan 6.304.710.864 byte, seharusnya 6.304.714.752, dan MD5 berbeda.
- **Penyebab:** file tidak tersalin lengkap.
- **Solusi:** salin ulang, jalankan `sync`, cocokkan MD5.

### 3. Layar hitam di sesi live
- **Dugaan:** driver grafis.
- **Solusi:** boot **safe graphics**.

### 4. Kernel panic `Fatal exception in interrupt`
- **Kejadian:** saat boot setelah `quiet splash` dihapus.
- **Status:** penyebab belum dipastikan, perlu diuji ulang.

### 5. Menu UEFI muncul setelah reboot sesi live
- **Penyebab:** ISO dikeluarkan dari drive virtual.
- **Solusi:** *Devices → Optical Drives*, pasang lagi.

### 6. Layar hitam setelah login
- **Gejala:** layar login normal, desktop hitam.
- **Analisis:** `df` menunjukkan disk masih lega, dan `pgrep` menunjukkan `xfce4-session`, `xfwm4`, `xfce4-panel`, serta `xfdesktop` berjalan. Jadi desktop hidup tetapi tidak tampil. Mematikan compositor tidak membantu.
- **Penyebab:** `displays.xml` (setelan monitor VM desain) ikut tersalin ke `/etc/skel`.
- **Solusi:** Ctrl+Alt+F3 (di VirtualBox: Ctrl kanan+F3), login, lalu:
  ```bash
  cd ~/.config/xfce4/xfconf/xfce-perchannel-xml
  mv displays.xml displays.bak && sudo reboot
  ```
- **Pencegahan (belum diuji):** hapus `displays.xml` dari `/etc/skel` saat membangun image.

### 7. Jam tidak di tengah
- **Analisis:** `vision.conf` sudah memakai `alignment = 'top_middle'`.
- **Kemungkinan penyebab:** `own_window_type = 'normal'` membuat window manager ikut menentukan posisi.
- **Usulan (belum diuji):** ganti menjadi `'desktop'`.

### 8. Ikon panel tidak tampil
- **Kemungkinan penyebab:** `vision-learning.svg` tidak ikut disalin ke image; kode memanggil `/usr/share/icons/hicolor/scalable/apps/vision-learning.svg`.
- **Usulan:** salin file itu ke image.

### 9. Masalah saat membangun

| Masalah | Solusi |
|---|---|
| Splash berhenti di 83% | skala progres `real * 125`, ditutup 100% |
| Tulisan splash terpotong | pasang font Bebas Neue, render ulang |
| Mode image ditolak di Cubic | skrip overlay kecil |
| Tema UKUI tidak ada | pasang `ukui-themes` |
| Menu Belajar tidak ikut | salin dari VM desain |
| Dart tidak ditemukan | salin repo dan kunci Dart |

---

## Rencana perbaikan

- [ ] Di `kumpulkan.sh`, sesudah baris `source .../semua.sh`, tambahkan `rm -f "$ROOT/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/displays.xml"`
- [ ] Salin ikon `vision-learning.svg`
- [ ] Perbaiki posisi jam
- [ ] Tombol PDF di Menu Belajar masih memakai LibreOffice Draw, ganti ke `evince`
- [ ] Uji ulang boot mode grafis biasa
- [ ] Rilis rc2

---

Vision OS adalah proyek belajar, bukan distribusi resmi Ubuntu atau Kubuntu. Nama dan merek dagang milik pemiliknya masing-masing.
