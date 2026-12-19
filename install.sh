#!/bin/sh
# canva-linux: run the official Canva desktop app on Linux.
# Downloads Canva's own Windows installer and the matching official Linux Electron, and puts them together
# in ~/.local/opt/canva. No Canva code is in this repository. Unofficial; not made or endorsed by Canva.
set -eu
CANVA_VERSION="${CANVA_VERSION:-1.130.0}"
CANVA_URL="https://desktop-release.canva.com/Canva%20Setup%20${CANVA_VERSION}.exe"
DEST="${DEST:-$HOME/.local/opt/canva}"
APPS="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
MISSING=""
for c in curl bsdtar strings python3 sha256sum; do command -v "$c" >/dev/null 2>&1 || MISSING="$MISSING $c"; done
if [ -n "$MISSING" ]; then
  echo "Missing:$MISSING. Install the tools first:"
  echo "  Debian / Ubuntu / Mint:  sudo apt install curl libarchive-tools binutils python3"
  echo "  Fedora:                  sudo dnf install curl bsdtar binutils python3"
  echo "  openSUSE:                sudo zypper install curl bsdtar binutils python3"
  echo "  Arch / Manjaro:          sudo pacman -S --needed curl libarchive binutils python"
  echo "  (optional, for the icon: icoutils)"
  exit 1
fi
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
echo "1/5 Downloading Canva ${CANVA_VERSION} for Windows from canva.com..."
if [ -n "${CANVA_SETUP_FILE:-}" ]; then cp "$CANVA_SETUP_FILE" "$W/canva-setup.exe"; else curl -fL --progress-bar -o "$W/canva-setup.exe" "$CANVA_URL"; fi
mkdir "$W/win"
if ! bsdtar -xf "$W/canva-setup.exe" -C "$W/win" 2>/dev/null; then
  # older libarchive (Debian, Ubuntu, Fedora) cannot find the 7z archive inside the installer; cut it out first
  python3 - "$W/canva-setup.exe" "$W/app.7z" <<'P'
import sys
d = open(sys.argv[1], "rb").read(); i = d.find(b"7z\xbc\xaf\x27\x1c")
if i < 0: sys.exit("no 7z archive found in the Canva installer")
open(sys.argv[2], "wb").write(d[i:])
P
  bsdtar -xf "$W/app.7z" -C "$W/win"
fi
[ -f "$W/win/resources/app.asar" ] || { echo "Unexpected installer layout (no resources/app.asar)"; exit 1; }
EV=$(strings -n 8 "$W/win/Canva.exe" | grep -oE 'Electron/[0-9]+\.[0-9]+\.[0-9]+' | head -1 | cut -d/ -f2)
[ -n "$EV" ] || { echo "Could not read the Electron version from Canva.exe"; exit 1; }
case "$(uname -m)" in x86_64) EA=x64;; aarch64) EA=arm64;; *) echo "Unsupported CPU: $(uname -m)"; exit 1;; esac
echo "2/5 Downloading the official Electron ${EV} for Linux (${EA}) from GitHub..."
EZ="electron-v${EV}-linux-${EA}.zip"; EB="https://github.com/electron/electron/releases/download/v${EV}"
if [ -n "${ELECTRON_ZIP_FILE:-}" ]; then cp "$ELECTRON_ZIP_FILE" "$W/$EZ"; else curl -fL --progress-bar -o "$W/$EZ" "$EB/$EZ"; fi; curl -fsSL -o "$W/SHASUMS256.txt" "$EB/SHASUMS256.txt"
echo "3/5 Verifying the Electron checksum..."
( cd "$W" && grep " \*$EZ\$" SHASUMS256.txt | sed 's/ \*/  /' | sha256sum -c - )
echo "4/5 Installing to $DEST..."
rm -rf "$DEST"; mkdir -p "$DEST"; bsdtar -xf "$W/$EZ" -C "$DEST"
rm -f "$DEST/resources/default_app.asar"; mv "$DEST/electron" "$DEST/canva"
cp "$W/win/resources/app.asar" "$DEST/resources/canva.asar"
mkdir -p "$DEST/resources/app"
python3 - "$DEST/resources" <<'P'
import json, struct, sys
d = sys.argv[1]; f = open(d + "/canva.asar", "rb"); h = f.read(16)
hdr = json.loads(f.read(struct.unpack("<I", h[12:16])[0])); base = 8 + struct.unpack("<I", h[4:8])[0]
e = hdr["files"]["package.json"]; f.seek(base + int(e["offset"])); pk = json.loads(f.read(e["size"]))
main = pk["main"]; pk["main"] = "shim.js"; json.dump(pk, open(d + "/app/package.json", "w"))
open(d + "/app/main.txt", "w").write(main)
P
cat > "$DEST/resources/app/shim.js" <<'S'
// canva-linux starter. Canva's main process only knows win32 and darwin, so it is told win32;
// its own, unmodified code is loaded from ../canva.asar.
const path = require("path"), fs = require("fs");
const real = path.join(__dirname, "..", "canva.asar");
const main = fs.readFileSync(path.join(__dirname, "main.txt"), "utf8").trim();
Object.defineProperty(process, "platform", { value: "win32" });
const { app } = require("electron");
app.getAppPath = () => real;
require(path.join(real, main));
S
cat > "$DEST/canva-launch" <<'L'
#!/bin/sh
D="$(dirname "$(readlink -f "$0")")"
# xdg-open needs a KDE session version on KDE to open the sign-in page in the browser
[ "${XDG_CURRENT_DESKTOP:-}" = KDE ] && [ -z "${KDE_SESSION_VERSION:-}" ] && export KDE_SESSION_VERSION=6
case "${XDG_CURRENT_DESKTOP:-}" in *KDE*) PS=--password-store=kwallet6;; *GNOME*|*Unity*|*Cinnamon*|*XFCE*) PS=--password-store=gnome-libsecret;; *) PS=;; esac
exec "$D/canva" $PS "$@"
L
chmod 755 "$DEST/canva-launch"
if command -v wrestool >/dev/null && command -v icotool >/dev/null; then
  wrestool -x -t14 "$W/canva-setup.exe" -o "$W/i.ico" 2>/dev/null && icotool -x -w 256 -o "$DEST/canva.png" "$W/i.ico" 2>/dev/null || true
fi
echo "5/5 Adding the menu entry and the canva:// link handler..."
mkdir -p "$APPS"
cat > "$APPS/canva.desktop" <<D
[Desktop Entry]
Type=Application
Name=Canva
Comment=Canva desktop app (unofficial Linux wrapper)
Exec=$DEST/canva-launch %U
Icon=$( [ -f "$DEST/canva.png" ] && echo "$DEST/canva.png" || echo applications-graphics )
Terminal=false
Categories=Graphics;
MimeType=x-scheme-handler/canva;
StartupWMClass=Canva
D
command -v update-desktop-database >/dev/null && update-desktop-database "$APPS" 2>/dev/null || true
command -v xdg-mime >/dev/null && xdg-mime default canva.desktop x-scheme-handler/canva || true
echo "Done. Start Canva from your app menu, or run: $DEST/canva-launch"
