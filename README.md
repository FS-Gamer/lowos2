# LowOS (i5 2nd gen / 8GB / no GPU / HDD)

## Build
    sudo ./build.sh         # full (~4GB ISO, Play Store images bundled)
    sudo ./build.sh lite    # ~2GB ISO, Android images first boot pe download
Ya cloud mein: GitHub pe project upload -> Actions -> "Build LowOS ISO" -> LowOS.iso download.

## Install
Rufus se ISO likho -> boot -> "Install LowOS" -> apni 32GB disk choose karo.
Pehle boot pe "Android Setup" (Play Store + ARM translation + Android ID).

## Keymapper (har app ka alag profile)
Game Mode mein game kholo, phir:
- F12 = Keymap Editor (game ka screenshot dikhta hai; buttons drag karo)
- F10 = mapping ON/OFF   |   F9 = game se bahar
Editor: "+ Key", "+ Mouse button", "+ WASD", "+ Mouse Look", "+ Macro"
- Drag = move, right-click/double-click = key badlo, scroll = size
- Macro commands:  tap X Y | hold X Y SEC | swipe X1 Y1 X2 Y2 [SEC] | wait SEC
  (Macro dialog mein "Tap" dabao, screen pe click karo -> coordinates khud likh jate hain)
Profiles: ~/.config/lowos/keymaps/<package>.json  (system defaults: /etc/lowos/keymaps)

## Windows apps
.exe double-click = Wine. Game Mode ke saath: lowos-wine-game game.exe  (Open With > Run Windows Game)
Intel HD 2000/3000 pe Vulkan nahi hai -> DXVK nahi, sirf OpenGL (wined3d).

## .lowpkg feature packs
Double-click -> password -> install.  Banane ke liye: lowos-pkg-build <folder> out.lowpkg

## v3 additions
- Double-click: .exe/.msi (Wine), .apk (Android), .deb, .AppImage, .lowpkg
- Jo bhi app install ho (Wine / Android / .deb) uska shortcut Desktop pe khud aata hai (lowos-shortcuts, har 6 sec).
  Desktop se shortcut delete karoge to dobara nahi banega. App uninstall => shortcut ghayab.
  Android apps ki list tab update hoti hai jab Game Mode / APK install ke dauran Android chal raha ho.
- File Manager (Admin / Full Access): poora system, sab disks, Android data (password puchta hai).
  Thunar mein right-click -> "Open as Administrator" / "Edit as Administrator".
- ~/Android = Android ki internal storage. NTFS/exFAT USB aur disks auto-mount.
- Extras: Android Resolution (FPS boost), lowos-adb-connect, mpv, screenshot, task manager, 7z/zip support.
- BGMI/Free Fire ISO mein NAHI hain: Play Store se khud download karo. Sirf keymap profiles bundled hain.

## Double-click (Windows jaisa)
.exe/.msi -> Wine | .apk -> Android (band ho to khud start) | .deb -> install | .lowpkg -> feature pack | .AppImage -> run
Koi bhi naya app install ho (Wine, Android ya apt) -> Desktop pe shortcut khud aa jata hai; app hatao to shortcut bhi hat jata hai.
Android app ka shortcut -> Android window khud khulti hai aur app seedha start hota hai.

## File manager
"Files (Admin)" = root access, poora system. Thunar mein right-click > "Open as Admin". "Android Storage" = Android ki files.

## Game Mode (sab ek saath)
CPU governor performance + turbo + energy bias, Intel GPU clock max lock, game/Android/Wine processes ki CPU+disk priority,
swap kam, cache saaf, mesa_glthread, vsync off. Boot par mitigations=off (CPU speed badhti hai, security kam - /etc/default/grub.d/lowos.cfg se hata sakte ho).
Free Fire / BGMI ISO mein NAHI hain - Play Store se download karo; unka keymap profile apne aap lag jata hai.

## Ek hi 1TB HDD hai? (dual boot)
Windows ke Disk Management se C: ko shrink karke 80-100GB "Unallocated" jagah banao (pehle data backup!).
Installer mein "Erase disk" kabhi mat chuno (poori HDD saaf ho jayegi). "Install alongside" ya "Manual partitioning" chuno
aur sirf us khaali jagah mein install karo. os-prober Windows ko boot menu mein khud add kar dega.

## Settings app (lowos-settings)
Menu/Desktop pe "Settings" aur "Wi-Fi". Pages: Wi-Fi & Network, Display, Sound, Power, Date & Time, Keyboard, Personalization,
Storage, Windows apps (Wine), Android (Mobile), Game Mode, Updates & Install, About.
Wi-Fi: network chuno -> Connect (password poochta hai), hidden network, Disconnect, Forget, adapter/hardware check.
Direct page: lowos-settings wifi | display | sound | android | gamemode ...

## ISO offline banana
1) Pehli ISO ke liye internet ek baar zaroori hai (3-4GB packages + Android images) - ye bina internet ban hi nahi sakti.
2) Uske baad scripts/config/keymap badalne ho to OFFLINE:  sudo ./remaster-offline.sh LowOS.iso LowOS-new.iso
   (squashfs-tools, xorriso, rsync chahiye - LowOS ISO mein ye pehle se hain, to LowOS ke andar se bhi chalega).
   Naye .deb packages isse nahi aate; unke liye online build.

## Internet chala jaye to (resume)
- ISO build: build.sh khud internet check karti hai, wait karti hai aur aate hi wahin se shuru. Band ho jaye to wahi command dobara chalao (lite ho to `lite` ke saath).
  Zyada tar download (Android images, Chrome) byte-level resume hote hain; Debian packages package-by-package.
  Shuru se karna ho: sudo ./build.sh clean
- Android Setup: step-by-step (images -> init -> ARM translation). Adhoora reh jaye to dobara chalao, jo ho chuka wo skip.
- Play Store app downloads Android khud pause/resume karta hai (Android chalu rehna chahiye).
- Chrome: default browser. Chrome .deb build ke time Google se aata hai.
