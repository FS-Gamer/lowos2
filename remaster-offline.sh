#!/usr/bin/env bash
# OFFLINE remaster: purani LowOS.iso + config/includes.chroot ki naye/badli hui files => naya ISO. Internet nahi chahiye.
# Zaroorat: Linux (LowOS khud bhi chalega), squashfs-tools, xorriso, rsync, root.
# Limit: naye .deb packages isse nahi aate (sirf scripts/config/profiles). Naye packages ke liye online build karo.
#   sudo ./remaster-offline.sh [LowOS.iso] [LowOS-new.iso]
set -euo pipefail
[ "$EUID" -eq 0 ] || { echo "sudo ./remaster-offline.sh chalao"; exit 1; }
IN="${1:-LowOS.iso}"; OUT="${2:-LowOS-new.iso}"
HERE="$(cd "$(dirname "$0")" && pwd)"; OVER="$HERE/config/includes.chroot"
for t in xorriso unsquashfs mksquashfs rsync; do command -v $t >/dev/null || { echo "$t install nahi hai (squashfs-tools xorriso rsync)"; exit 1; }; done
[ -f "$IN" ] || { echo "$IN nahi mili"; exit 1; }
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
echo ">> squashfs nikal raha hoon..."
xorriso -osirrox on -indev "$IN" -extract /live/filesystem.squashfs "$W/fs.squashfs" 2>/dev/null
unsquashfs -f -d "$W/root" "$W/fs.squashfs" >/dev/null
echo ">> nayi files daal raha hoon..."
rsync -a "$OVER"/ "$W/root"/
chmod 0440 "$W/root/etc/sudoers.d/lowos" 2>/dev/null || true
chmod +x "$W/root"/usr/local/bin/lowos-* "$W/root"/usr/local/sbin/lowos-* 2>/dev/null || true
echo ">> squashfs dobara bana raha hoon (kuch minute lagte hain)..."
mksquashfs "$W/root" "$W/new.squashfs" -comp xz -b 1M -noappend >/dev/null
echo ">> ISO bana raha hoon..."
xorriso -indev "$IN" -outdev "$OUT" -map "$W/new.squashfs" /live/filesystem.squashfs -boot_image any replay -commit 2>/dev/null
echo "=== Done: $OUT ==="
