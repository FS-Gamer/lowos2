#!/usr/bin/env bash
# LowOS ISO builder (Debian 12 / Ubuntu, root, ~25GB free disk).
#   sudo ./build.sh          full ISO (Android images bundled)
#   sudo ./build.sh lite     chhoti ISO (Android images first boot pe)
#   sudo ./build.sh clean    sab saaf karke shuru se
# Internet chala jaye to Ctrl+C ki zaroorat nahi: script khud wait karti hai.
# Band ho jaye to wahi command dobara chalao - jahan ruka tha wahin se shuru hoga.
set -uo pipefail
[ "$EUID" -eq 0 ] || { echo "Chalao: sudo ./build.sh [lite|clean]"; exit 1; }
cd "$(dirname "$0")"
# Windows se aayi/upload ki hui files mein "executable" permission kho jati hai - wapas lagao
chmod +x build.sh remaster-offline.sh config/hooks/live/* config/includes.chroot/usr/local/bin/* config/includes.chroot/usr/local/sbin/* 2>/dev/null
chmod +x config/includes.chroot/etc/skel/Desktop/*.desktop 2>/dev/null
. /etc/os-release 2>/dev/null
if [ "${ID:-}" = ubuntu ] && [ "${VERSION_ID%%.*}" -lt 24 ] 2>/dev/null; then echo "WARNING: Ubuntu 24.04 ya Debian 12 use karo (purani Ubuntu ki keyring mein Debian 12 ki key nahi hoti)"; fi
FETCH="$PWD/config/includes.chroot/usr/local/bin/lowos-fetch"; chmod +x "$FETCH"
CACHE=config/includes.chroot/opt/lowos-cache; PF=.prefetch; mkdir -p "$PF"

net_ok() { curl -fsI --max-time 8 https://deb.debian.org >/dev/null 2>&1 || curl -fsI --max-time 8 https://www.google.com/generate_204 >/dev/null 2>&1; }
wait_net() { until net_ok; do echo "[internet nahi hai] 10 second baad dobara check..."; sleep 10; done; echo "[internet wapas aa gaya]"; }
retry() { local n=0; until "$@"; do if net_ok; then n=$((n+1)); [ $n -ge 4 ] && return 1; sleep 5; else wait_net; fi; done; }

MODE=full; [ -f .build-mode ] && MODE=$(cat .build-mode); CLEAN=0
for a in "$@"; do case "$a" in lite) MODE=lite;; full) MODE=full;; clean) CLEAN=1;; esac; done
if [ $CLEAN = 1 ]; then command -v lb >/dev/null && lb clean --purge; rm -rf "$PF" "$CACHE" config/includes.chroot/opt/waydroid_script .build-mode; mkdir -p "$PF"; fi
echo "$MODE" > .build-mode; echo "=== Mode: $MODE ==="

echo ">> Host tools"
retry apt-get update && retry apt-get install -y live-build debootstrap squashfs-tools xorriso syslinux-utils debian-archive-keyring curl jq git unzip gnupg mtools dosfstools isolinux syslinux syslinux-common grub-pc-bin grub-efi-amd64-bin || { echo "Host tools install nahi hue"; exit 1; }

mkdir -p "$CACHE"
# ---- Google Chrome (.deb, resumable)
if [ ! -f $PF/chrome ]; then
  echo ">> Chrome download"
  for t in 1 2; do
    "$FETCH" https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb "$CACHE/google-chrome.deb"
    dpkg-deb --info "$CACHE/google-chrome.deb" >/dev/null 2>&1 && { touch $PF/chrome; break; }; rm -f "$CACHE/google-chrome.deb"
  done
  [ -f $PF/chrome ] || echo "WARN: Chrome nahi mila - ISO mein Firefox rahega"
fi
# ---- Android Play Store images (resumable) - lite mein skip
if [ "$MODE" = full ]; then
  for item in "system|https://ota.waydro.id/system/lineage/waydroid_x86_64/GAPPS.json" "vendor|https://ota.waydro.id/vendor/waydroid_x86_64/MAINLINE.json"; do
    n=${item%%|*}; j=${item#*|}; [ -f $PF/$n ] && continue
    echo ">> Android $n image"
    for t in 1 2; do
      URL=""; k=0
      until URL=$(curl -fsSL --max-time 30 "$j" | jq -r '.response | sort_by(.datetime) | last | .url') && [ -n "$URL" ] && [ "$URL" != null ]; do
        k=$((k+1)); [ $k -ge 6 ] && { echo "Link nahi mila: $j"; break 2; }; net_ok || wait_net; sleep 5
      done
      "$FETCH" "$URL" "$CACHE/$n.zip" || break
      unzip -tq "$CACHE/$n.zip" >/dev/null 2>&1 && { touch $PF/$n; break; }; echo "File kharab, dobara..."; rm -f "$CACHE/$n.zip"
    done
    [ -f $PF/$n ] || echo "WARN: $n image nahi mili - first boot pe download hogi"
  done
fi
# ---- waydroid_script (ARM translation tool)
if [ ! -d config/includes.chroot/opt/waydroid_script ]; then
  echo ">> waydroid_script"
  clone() { rm -rf /tmp/wds && git clone --depth 1 https://github.com/casualsnek/waydroid_script /tmp/wds; }
  if retry clone; then rm -rf /tmp/wds/.git; mkdir -p config/includes.chroot/opt; mv /tmp/wds config/includes.chroot/opt/waydroid_script; else echo "WARN: waydroid_script nahi mila"; fi
fi

# ---- live-build config (sirf pehli baar)
if [ ! -f config/common ]; then
  lb config \
    --distribution bookworm --architectures amd64 \
    --binary-images iso-hybrid --bootloaders "syslinux,grub-efi" \
    --debian-installer none \
    --archive-areas "main contrib non-free non-free-firmware" \
    --apt-recommends false --apt-options "--yes -o Acquire::Retries=10 -o Acquire::http::Timeout=30" \
    --iso-volume "LOWOS" \
    --bootappend-live "boot=live components quiet splash zswap.enabled=1 zswap.compressor=zstd"
fi

# ---- build: internet gaya to wait, wapas aate hi wahin se (live-build apne stages yaad rakhta hai)
tries=0
while true; do
  echo ">> lb build"
  if lb build; then break; fi
  if ! net_ok; then echo "[build ruki: internet nahi hai]"; wait_net; continue; fi
  tries=$((tries+1))
  [ $tries -ge 3 ] && { echo "Build fail hui (internet theek hai). Upar ka error dekho / mujhe bhejo."; exit 1; }
  echo "Dobara koshish ($tries/3)..."; sleep 5
done
mv -f live-image-amd64.hybrid.iso LowOS.iso
echo "=== Done: $(pwd)/LowOS.iso ==="
