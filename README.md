<div align="center">

# Hyprland-Dots

**An Arch Linux desktop configuration shaped around Hyprland, a developer workflow, and a cohesive visual style.**

[![Hyprland](https://img.shields.io/badge/Compositor-Hyprland-9b7bd5?style=flat-square&logo=wayland&logoColor=white)](https://hypr.land/)
[![Platform](https://img.shields.io/badge/Platform-Arch%20Linux-1793D1?style=flat-square&logo=archlinux&logoColor=white)](https://archlinux.org/)
[![License](https://img.shields.io/badge/License-MIT-667085?style=flat-square)](./LICENSE)

</div>

## Overview

This repository is a personal Linux desktop setup rather than a universal installer. It collects application configuration, themes, icon packs, shell settings, wallpapers, and screenshots from an Arch Linux / Hyprland environment.

The focus is a desktop that feels calm and expressive while remaining useful for everyday work: tiling windows, terminal tools, launchers, notifications, status panels, and editor workflows.

## Screenshots

These are actual screenshots stored in the repository.

<div align="center">

| Desktop view | Workspace view |
| --- | --- |
| ![Hyprland screenshot 0](./review/0.png) | ![Hyprland screenshot 1](./review/1.png) |

| Screenshot 2 | Screenshot 3 |
| --- | --- |
| ![Hyprland screenshot 2](./review/2.png) | ![Hyprland screenshot 3](./review/3.png) |

| Screenshot 4 | Screenshot 5 |
| --- | --- |
| ![Hyprland screenshot 4](./review/4.png) | ![Hyprland screenshot 5](./review/5.png) |

| Screenshot 6 | Screenshot 7 |
| --- | --- |
| ![Hyprland screenshot 6](./review/6.png) | ![Hyprland screenshot 7](./review/7.png) |

</div>

## What's included

| Area | Included configuration |
| --- | --- |
| Window manager | Hyprland, idle/lock settings, scripts, wallpaper effects |
| Desktop shell | AGS and Waybar |
| Launcher and notifications | Rofi and SwayNC |
| Terminal and system tools | Ghostty, Kitty, Fastfetch, btop, Cava |
| Appearance | GTK / Qt settings, Kvantum, themes, icon and cursor packs |
| Development | Neovim configuration, ZSH, Powerlevel10k |
| Wallpapers | The `aesthetic-wallpapers/` collection |
| Previews | `review/` screenshots |

The exact programs required depend on which parts of the configuration you choose to use. Some shell aliases and scripts expect additional command-line utilities to be installed.

## Repository layout

```text
Hyprland-Dots/
├── .config/
│   ├── hypr/             # Hyprland, lock/idle settings and scripts
│   ├── ags/              # Desktop shell widgets
│   ├── waybar/           # Status bar
│   ├── rofi/             # Launcher and menus
│   ├── swaync/           # Notification centre
│   ├── nvim/             # Neovim-related configuration
│   └── ...               # Other application configs
├── .themes/              # GTK themes
├── .icons/               # Icon and cursor themes
├── aesthetic-wallpapers/ # Wallpaper images
├── review/               # Desktop screenshots
├── .zshrc
├── .p10k.zsh
├── .bashrc
├── LICENSE
└── README.md
```

## Before installing

- This is a personal configuration snapshot, not a hardware-independent setup script.
- It is intended for an Arch Linux / Arch-based environment with Hyprland.
- Review configuration files before using them. Monitor names, output rules, paths, keybindings, and package availability may differ on your machine.
- Back up existing dotfiles before copying anything.
- Clone with Git rather than downloading a source ZIP when possible; the repository contains symbolic links that are part of the configuration layout.
- Do not run scripts from a repository until you have read and understood what they change.

## Get the files

```bash
git clone https://github.com/SaOYaD-SZN/Hyprland-Dots.git
cd Hyprland-Dots
```

## Apply selected configurations safely

The safest approach is to inspect the files and copy only the components you need.

### 1. Back up the current setup

```bash
backup="$HOME/dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$backup"

for item in .config .themes .icons .zshrc .p10k.zsh .bashrc; do
  if [ -e "$HOME/$item" ]; then
    cp -a "$HOME/$item" "$backup/"
  fi
done

printf 'Backup created at: %s\n' "$backup"
```

### 2. Copy only the application settings you want

For example, to copy missing configuration files without intentionally replacing files that already exist:

```bash
mkdir -p "$HOME/.config"
cp -an .config/. "$HOME/.config/"
```

Themes and icons are optional:

```bash
mkdir -p "$HOME/.themes" "$HOME/.icons"
cp -an .themes/. "$HOME/.themes/"
cp -an .icons/. "$HOME/.icons/"
```

The `-n` option avoids overwriting existing files. Review any skipped files manually if you want to merge changes.

### 3. Shell configuration is optional

The repository includes `.zshrc`, `.p10k.zsh`, and `.bashrc`. Read them first and copy them only if they suit your shell and installed tools. They reference external utilities and plugins that may not be present on a fresh system.

There is no one-command package installer in this README. Install the programs required by the configuration you choose using the official documentation for your distribution.

## Wallpapers

Wallpapers are stored in `aesthetic-wallpapers/` inside this repository.

There is also a standalone wallpaper collection:

- [Aesthetic-Wallpapers repository](https://github.com/SaOYaD-SZN/Aesthetic-Wallpapers)
- [Browse wallpapers in this repository](./aesthetic-wallpapers)

## Customization

- **Hyprland:** start with `.config/hypr/hyprland.conf` and the related files under `.config/hypr/`.
- **Waybar:** review `.config/waybar/` and its linked configuration/style files.
- **AGS:** inspect `.config/ags/`.
- **Rofi:** adjust the RASI files under `.config/rofi/`.
- **Themes and icons:** choose from `.themes/` and `.icons/`.
- **Shell:** review `.zshrc` and `.p10k.zsh` before adopting them.

Make one change at a time and keep a backup so it is easy to revert.

## Contributing

Suggestions, fixes, and tested improvements are welcome. Please include:

- Which application or configuration was changed
- The relevant distro / application version where useful
- A screenshot or clear reproduction steps for visual or functional issues
- Any new dependency the change requires

## License

The repository includes an [MIT License](./LICENSE). Some bundled theme, icon, cursor, and wallpaper assets may have their own upstream authors and terms. Check the original source and license of third-party assets before redistributing them.

---

<div align="center">

*Make the desktop yours — and keep the workflow yours, too.*

</div>
