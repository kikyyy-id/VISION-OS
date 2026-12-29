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
