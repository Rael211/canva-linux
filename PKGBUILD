# Unofficial: builds the official Canva desktop app for Linux on your machine. No Canva code is redistributed.
pkgname=canva-linux
pkgver=1.130.0
_electron=45.1.0
pkgrel=1
pkgdesc="Official Canva desktop app on Linux Electron (unofficial wrapper)"
arch=('x86_64')
url="https://github.com/Rael211/canva-linux"
license=('MIT' 'custom:Canva')
depends=('gtk3' 'nss' 'alsa-lib' 'libxss' 'xdg-utils')
makedepends=('libarchive' 'python' 'icoutils')
source=("canva-setup-${pkgver}.exe::https://desktop-release.canva.com/Canva%20Setup%20${pkgver}.exe"
        "https://github.com/electron/electron/releases/download/v${_electron}/electron-v${_electron}-linux-x64.zip"
        "shim.js")
options=('!strip' '!debug')
noextract=("canva-setup-${pkgver}.exe" "electron-v${_electron}-linux-x64.zip")
sha256sums=('SKIP' 'SKIP' 'SKIP')

package() {
  local d="$pkgdir/opt/canva"
  install -d "$d" "$srcdir/win"
  bsdtar -xf "$srcdir/electron-v${_electron}-linux-x64.zip" -C "$d"
  bsdtar -xf "$srcdir/canva-setup-${pkgver}.exe" -C "$srcdir/win"
  rm -f "$d/resources/default_app.asar"; mv "$d/electron" "$d/canva"
  install -m644 "$srcdir/win/resources/app.asar" "$d/resources/canva.asar"
  install -d "$d/resources/app"; install -m644 "$srcdir/shim.js" "$d/resources/app/shim.js"
  python - "$d/resources" <<'P'
import json, struct, sys
d = sys.argv[1]; f = open(d + "/canva.asar", "rb"); h = f.read(16)
hdr = json.loads(f.read(struct.unpack("<I", h[12:16])[0])); base = 8 + struct.unpack("<I", h[4:8])[0]
e = hdr["files"]["package.json"]; f.seek(base + int(e["offset"])); pk = json.loads(f.read(e["size"]))
open(d + "/app/main.txt", "w").write(pk["main"]); pk["main"] = "shim.js"; json.dump(pk, open(d + "/app/package.json", "w"))
P
  wrestool -x -t14 "$srcdir/canva-setup-${pkgver}.exe" -o "$srcdir/i.ico" && icotool -x -w 256 -o "$srcdir/canva.png" "$srcdir/i.ico"
  install -Dm644 "$srcdir/canva.png" "$pkgdir/usr/share/pixmaps/canva.png"
  install -Dm755 /dev/stdin "$pkgdir/usr/bin/canva" <<'L'
#!/bin/sh
[ "${XDG_CURRENT_DESKTOP:-}" = KDE ] && [ -z "${KDE_SESSION_VERSION:-}" ] && export KDE_SESSION_VERSION=6
case "${XDG_CURRENT_DESKTOP:-}" in *KDE*) PS=--password-store=kwallet6;; *GNOME*|*XFCE*|*Cinnamon*) PS=--password-store=gnome-libsecret;; *) PS=;; esac
exec /opt/canva/canva $PS "$@"
L
  install -Dm644 /dev/stdin "$pkgdir/usr/share/applications/canva.desktop" <<'D'
[Desktop Entry]
Type=Application
Name=Canva
Comment=Canva desktop app (unofficial Linux wrapper)
Exec=canva %U
Icon=canva
Terminal=false
Categories=Graphics;
MimeType=x-scheme-handler/canva;
StartupWMClass=Canva
D
}
