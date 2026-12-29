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
