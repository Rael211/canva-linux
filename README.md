# canva-linux

Run the **official Canva desktop app on Linux**: designs open in tabs in one window, and you sign in once.

> **Unofficial.** This project is not made, supported or endorsed by Canva. "Canva" is a trademark of Canva Pty Ltd.
> This repository contains **no Canva code**. The installer downloads Canva's own Windows installer from canva.com and
> the matching official Electron for Linux from GitHub, on your machine, and puts them together.

## Install

```sh
git clone https://github.com/Rael211/canva-linux && cd canva-linux && ./install.sh
```

Then start **Canva** from your app menu. Click "Log in through browser", sign in, and let the browser open Canva.

Needs `curl`, `bsdtar`, `strings` and `python3` (the installer prints the exact command if one is missing):

| Distro | Install the tools |
|---|---|
| Debian / Ubuntu / Mint | `sudo apt install curl libarchive-tools binutils python3 icoutils` |
| Fedora | `sudo dnf install curl bsdtar binutils python3 icoutils` |
| openSUSE | `sudo zypper install curl bsdtar binutils python3 icoutils` |
| Arch / Manjaro | `sudo pacman -S --needed curl libarchive binutils python icoutils` |

`icoutils` is optional and gives you the Canva icon.
Installs into `~/.local/opt/canva`; nothing needs root.

Arch users can build a package instead: `makepkg -si` in this folder.

Another Canva version: `CANVA_VERSION=1.131.0 ./install.sh` (the app does not update itself; run the installer again).

Uninstall: `./uninstall.sh`

## How it works

Canva's desktop app is an Electron app written in JavaScript with no Windows-only native parts. Its main process only
recognises Windows and macOS, so a 9-line starter (`resources/app/shim.js`) reports Windows to it and loads Canva's
unmodified code (`canva.asar`) on the Linux build of the same Electron version.

Tested: the app on Arch-based KDE Plasma 6 (Wayland); the installer on Arch, Ubuntu 24.04, Debian 12, Fedora 41 and openSUSE Tumbleweed. Canva 1.130.0, Electron 45.1.0.

## Known limits

- No automatic updates. Re-run `install.sh` with the new `CANVA_VERSION`.
- Features that call Windows-only system services may not work.

## License

The scripts in this repository are MIT licensed. Canva and Electron keep their own licenses.
