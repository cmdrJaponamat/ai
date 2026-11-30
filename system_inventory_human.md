# Инвентарь Системы

Дата генерации: 2026-09-18T18:41:16+03:00

## Свежесть Инвентаря

- package_versions: status=stale, age_hours=1750.0, ttl_hours=72, invalidated=True
- user_services: status=stale, age_hours=1750.0, ttl_hours=24, invalidated=False
- tool_paths: status=stale, age_hours=1750.0, ttl_hours=72, invalidated=True

Обновление 2026-11-30: установлен `dosfstools 4.2-5` (`/usr/bin/mkfs.fat`, версия 4.2) для подготовки SSD. Разделы package_versions и tool_paths помечены stale/invalidated; остальной инвентарь устарел по TTL.

## Система

- Хост: AL-KUZNETSOV-DE
- ОС: Arch Linux (rolling)
- Kernel: 7.2.6-arch2-1
- Архитектура: x86_64
- Shell: /usr/bin/bash
- Session type: wayland
- Desktop/session: niri
- Package manager: pacman

## Ключевые Инструменты

- pacman: installed=yes, version=Pacman v7.1.0 - libalpm v15.0.0, path=/usr/bin/pacman
- systemctl: installed=yes, version=systemd 261 (261.3-1-arch), path=/usr/bin/systemctl
- python3: installed=yes, version=Python 3.14.7, path=/usr/bin/python3
- codex: installed=yes, version=codex-cli 0.155.0, path=/usr/bin/codex
- niri: installed=yes, version=26.04, path=/usr/bin/niri
- alacritty: installed=yes, version=alacritty 0.17.0 (94e7c887), path=/usr/bin/alacritty
- rofi: installed=yes, version=2.0.0 (package version), path=/usr/bin/rofi
- git: installed=yes, version=git version 2.55.0, path=/usr/bin/git
- node: installed=yes, version=v26.9.0, path=/usr/bin/node
- npm: installed=yes, version=12.0.2, path=/usr/bin/npm
- pnpm: installed=no, version=unknown, path=None
- yarn: installed=no, version=unknown, path=None
- cargo: installed=yes, version=cargo 1.94.1 (29ea6fb6a 2026-03-24), path=/home/admin-al/.cargo/bin/cargo
- rustc: installed=yes, version=rustc 1.94.1 (e408947bf 2026-03-25), path=/home/admin-al/.cargo/bin/rustc
- rmkit: installed=yes, version=rmkit 0.0.21, path=/home/admin-al/.cargo/bin/rmkit
- cargo-make: installed=yes, version=cargo-make 0.37.24, path=/home/admin-al/.cargo/bin/cargo-make
- flip-link: installed=yes, version=unknown (the --version flag is handled by bundled lld), path=/home/admin-al/.cargo/bin/flip-link
- cmake: installed=yes, version=cmake version 4.4.3, path=/usr/bin/cmake
- gcc: installed=yes, version=gcc (GCC) 16.2.1 20260209, path=/usr/bin/gcc
- go: installed=no, version=unknown, path=None
- clang: installed=no, version=unknown, path=None
- docker: installed=no, version=unknown, path=None
- podman: installed=no, version=unknown, path=None

## Пакеты

- pacman: installed=yes, version=7.1.0.r9.g54d9411-2
- git: installed=yes, version=2.55.0-1
- python: installed=yes, version=3.14.7-1
- nodejs: installed=yes, version=26.9.0-1
- npm: installed=yes, version=12.0.2-1
- cmake: installed=yes, version=4.4.3-2
- gcc: installed=yes, version=16.2.1+r23+gd564253eb6c8-1
- niri: installed=yes, version=26.04-1
- waybar: installed=yes, version=0.15.0-3
- swayidle: installed=yes, version=1.9.0-1
- alacritty: installed=yes, version=0.17.0-1
- rofi: installed=yes, version=2.0.0-1
- pipewire: installed=yes, version=1:1.6.8-1
- pipewire-pulse: installed=yes, version=1:1.6.8-1
- wireplumber: installed=yes, version=0.5.17-1
- gnome-keyring: installed=yes, version=1:50.0-1
- gvfs: installed=yes, version=1.60.3-1
- xdg-desktop-portal: installed=yes, version=1.22.1-2
- xdg-desktop-portal-gnome: installed=yes, version=50.0-1
- xdg-desktop-portal-gtk: installed=yes, version=1.15.3-1

## User Services

- niri.service: load=loaded, active=active, sub=running, unit_file=static
- pipewire.service: load=loaded, active=active, sub=running, unit_file=disabled
- pipewire-pulse.service: load=loaded, active=active, sub=running, unit_file=disabled
- wireplumber.service: load=loaded, active=active, sub=running, unit_file=enabled
- semaphore-ui.service: load=loaded, active=active, sub=running, unit_file=enabled
- swayidle.service: load=loaded, active=active, sub=running, unit_file=enabled
- waybar-niri.service: load=loaded, active=active, sub=running, unit_file=disabled
- gnome-keyring-daemon.service: load=loaded, active=active, sub=running, unit_file=unknown
- xdg-desktop-portal.service: load=loaded, active=active, sub=running, unit_file=unknown
- xdg-desktop-portal-gnome.service: load=loaded, active=active, sub=running, unit_file=unknown
- xdg-desktop-portal-gtk.service: load=loaded, active=active, sub=running, unit_file=unknown
