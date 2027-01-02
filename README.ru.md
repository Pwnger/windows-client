<div align="center">

<img src="docs/img/icon.svg" width="88" alt="">

# Pwnger для Windows

**Приватный мессенджер через Tor.**

[![CI](https://github.com/Pwnger/windows-client/actions/workflows/ci.yml/badge.svg)](https://github.com/Pwnger/windows-client/actions/workflows/ci.yml)
[![GTK 4](https://img.shields.io/badge/GTK-4-3584e4)](https://www.gtk.org)
[![Rust](https://img.shields.io/badge/dynamic/toml?url=https%3A%2F%2Fraw.githubusercontent.com%2FPwnger%2Fwindows-client%2Fmain%2Frust-toolchain.toml&query=%24.toolchain.channel&label=rust&color=b7410e)](rust-toolchain.toml)
[![AGPL-3.0](https://img.shields.io/badge/licence-AGPL--3.0-0e5a52)](LICENSE)

**Русский** | [English](README.md)

[Установка](#установка) · [Отличия](#отличия-от-linux) · [Окно](https://github.com/Pwnger/linux-client/blob/main/docs/window.ru.md) · [Ядро](https://github.com/Pwnger/core) · [Политика приватности](https://github.com/Pwnger/core/blob/main/PRIVACY.ru.md)

<img src="docs/img/window.png" width="720" alt="Первая страница в Windows">
<br>
<img src="https://raw.githubusercontent.com/Pwnger/linux-client/main/docs/img/window.ru.png" width="720" alt="Переписка в окне">
<br>
<img src="https://raw.githubusercontent.com/Pwnger/linux-client/main/docs/img/chat.ru.png" width="236" alt="Фото и геопозиция"> <img src="https://raw.githubusercontent.com/Pwnger/linux-client/main/docs/img/plus.ru.png" width="236" alt="Что предлагает +"> <img src="https://raw.githubusercontent.com/Pwnger/linux-client/main/docs/img/settings.ru.png" width="236" alt="Настройки">
<br>
<sub>Переписка снята на Linux: окно то же самое.</sub>

</div>

---

> [!IMPORTANT]
> Внешнего аудита безопасности не было. Не полагайтесь на Pwnger там, где ошибка может стоить кому-то безопасности.

## Что это

Окно из [linux-client](https://github.com/Pwnger/linux-client) как программа Windows: Rust и GTK 4, без браузера внутри. Без номера телефона, без почты, без серверов проекта. Здесь лежит только то, что нужно самой Windows: запуск, блокировка вместе с экраном, установщик.

## Установка

В [выпусках](https://github.com/Pwnger/windows-client/releases) два установщика: `pwnger-<версия>-setup.exe` для Windows 10 1809 и новее на x86-64 и `pwnger-<версия>-arm64-setup.exe` для Windows 11 на Arm64. Права администратора не нужны.

Установщики не подписаны, поэтому Windows предупреждает о неизвестном издателе. Сравните сумму с `SHA256SUMS` (`Get-FileHash <файл>` в PowerShell), затем выберите **Подробнее → Выполнить в любом случае**.

База лежит зашифрованной в `%LOCALAPPDATA%\pwnger` и остаётся там после удаления программы.

## Отличия от Linux

| | Windows |
|---|---|
| Bluetooth | нет; обмен рядом идёт по локальной сети и файлами |
| Камера | нет; QR-код читается с картинки или из буфера обмена |
| Чтение с экрана | нет: GTK для Windows собран без него |
| Журнал буфера обмена (Win+V) | хранит скопированное, программа не может его стереть |
| Снимки, запись экрана, Recall | окно просит Windows его пропускать; переключатель в настройках разрешает его видеть |

## Сборка

Нужны [MSYS2](https://www.msys2.org), [rustup](https://rustup.rs) и Go. В терминале UCRT64, запущенном с `MSYS2_PATH_TYPE=inherit`:

```sh
pacman -S --needed git mingw-w64-ucrt-x86_64-{cmake,gcc,gtk4,libadwaita,nasm,ninja,pkgconf,python}
git clone --recurse-submodules https://github.com/Pwnger/windows-client && cd windows-client
cargo run --release
```

Папка, которая работает без MSYS2, и установщик из неё через [Inno Setup](https://jrsoftware.org/isinfo.php):

```sh
tools/lyrebird.sh target/lyrebird.exe
python tools/bundle.py target/x86_64-pc-windows-gnu/release/pwnger.exe target/lyrebird.exe "$MINGW_PREFIX" bundle
iscc //DVersion=0.1.2 installer.iss
```

На Arm64 терминал — CLANGARM64, пакеты — `mingw-w64-clang-aarch64-{cc,cmake,gtk4,libadwaita,llvm-tools,ninja,pkgconf,python}`. Собирайте с `--target aarch64-pc-windows-gnullvm`, а `iscc` дайте ещё и `//DArm64`.

## Безопасность

Об уязвимости сообщайте закрыто: [SECURITY.md](https://github.com/Pwnger/core/blob/main/SECURITY.md).

## Лицензия

[GNU AGPL 3.0](LICENSE).
