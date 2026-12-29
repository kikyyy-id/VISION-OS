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
