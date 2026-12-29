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
