<div align="center">

<img src="docs/img/icon.svg" width="88" alt="">

# Pwnger for Windows

**A private messenger over Tor.**

[![CI](https://github.com/Pwnger/windows-client/actions/workflows/ci.yml/badge.svg)](https://github.com/Pwnger/windows-client/actions/workflows/ci.yml)
[![GTK 4](https://img.shields.io/badge/GTK-4-3584e4)](https://www.gtk.org)
[![Rust](https://img.shields.io/badge/dynamic/toml?url=https%3A%2F%2Fraw.githubusercontent.com%2FPwnger%2Fwindows-client%2Fmain%2Frust-toolchain.toml&query=%24.toolchain.channel&label=rust&color=b7410e)](rust-toolchain.toml)
[![AGPL-3.0](https://img.shields.io/badge/licence-AGPL--3.0-0e5a52)](LICENSE)

**English** | [Русский](README.ru.md)

[Install](#install) · [What differs](#what-differs-from-linux) · [Window](https://github.com/Pwnger/linux-client/blob/main/docs/window.md) · [Core](https://github.com/Pwnger/core) · [Privacy policy](https://github.com/Pwnger/core/blob/main/PRIVACY.md)

<img src="docs/img/window.png" width="720" alt="The first page on Windows">
<br>
<img src="https://raw.githubusercontent.com/Pwnger/linux-client/main/docs/img/window.png" width="720" alt="A conversation in the window">
<br>
<img src="https://raw.githubusercontent.com/Pwnger/linux-client/main/docs/img/chat.png" width="236" alt="A photo and a location"> <img src="https://raw.githubusercontent.com/Pwnger/linux-client/main/docs/img/plus.png" width="236" alt="What + offers"> <img src="https://raw.githubusercontent.com/Pwnger/linux-client/main/docs/img/settings.png" width="236" alt="Settings">
<br>
<sub>The conversation is shown on Linux: the window is the same.</sub>

</div>

---

> [!IMPORTANT]
> There has been no external security audit. Do not rely on Pwnger where a mistake can cost somebody their safety.

## What it is

The window of [linux-client](https://github.com/Pwnger/linux-client) as a Windows program: Rust and GTK 4, no browser inside. No phone number, no email, no servers of the project. This repository holds what only Windows needs: the start, the lock together with the screen, the installer.

## Install

The [releases](https://github.com/Pwnger/windows-client/releases) hold two installers: `pwnger-<version>-setup.exe` for Windows 10 1809 or newer on x86-64 and `pwnger-<version>-arm64-setup.exe` for Windows 11 on Arm64. They need no rights of an administrator.

The installers are not signed, so Windows warns about an unknown publisher. Compare the sum with `SHA256SUMS` (`Get-FileHash <file>` in PowerShell), then choose **More info → Run anyway**.

The database lies encrypted in `%LOCALAPPDATA%\pwnger` and stays there when the program is removed.

## What differs from Linux

| | Windows |
|---|---|
| Bluetooth | no; nearby exchange goes over the local network and through files |
| Camera | no; a QR code is read from a picture or the clipboard |
| Screen readers | no: GTK for Windows is built without them |
| Clipboard history (Win+V) | keeps what was copied, the program cannot wipe it |
| Screenshots, recordings, Recall | the window asks Windows to leave it out; a switch in the settings lets it be seen |

## Build

Needs [MSYS2](https://www.msys2.org), [rustup](https://rustup.rs) and Go. In the UCRT64 terminal, started with `MSYS2_PATH_TYPE=inherit`:

```sh
pacman -S --needed git mingw-w64-ucrt-x86_64-{cmake,gcc,gtk4,libadwaita,nasm,ninja,pkgconf,python}
git clone --recurse-submodules https://github.com/Pwnger/windows-client && cd windows-client
cargo run --release
```

A folder that works without MSYS2, and the installer from it with [Inno Setup](https://jrsoftware.org/isinfo.php):

```sh
tools/lyrebird.sh target/lyrebird.exe
python tools/bundle.py target/x86_64-pc-windows-gnu/release/pwnger.exe target/lyrebird.exe "$MINGW_PREFIX" bundle
iscc //DVersion=0.1.2 installer.iss
```

On Arm64 the terminal is CLANGARM64 and the packages are `mingw-w64-clang-aarch64-{cc,cmake,gtk4,libadwaita,llvm-tools,ninja,pkgconf,python}`. Build with `--target aarch64-pc-windows-gnullvm` and give `iscc` also `//DArm64`.

## Security

Report a vulnerability in private: [SECURITY.md](https://github.com/Pwnger/core/blob/main/SECURITY.md).

## Licence

[GNU AGPL 3.0](LICENSE).
