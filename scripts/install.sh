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
