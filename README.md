# Graphite · CachyOS dotfiles

My KDE Plasma desktop on Wayland. A compact top panel, a floating Latte dock with window previews, and a keyboard-first Vicinae launcher.

| Launcher | Clipboard history |
| --- | --- |
| ![Vicinae in Cast Dark with floating controls](screenshots/launcher.png) | ![Clipboard filter over a synthetic image](screenshots/clipboard.png) |

## What's here

- **[Vicinae](vicinae)** — Cast Dark, a 750 × 475 launcher, floating actions, a compact clipboard view and a [searchable process picker](vicinae/extensions/process-picker). The [QML patch](vicinae/patches/vicinae-0.31.2-appearance.patch) handles layout. The theme controls colour.
- **[KDE](kde)** — Inter typography, a hidden Plasma widget for tray and activity icons, plus an optional top panel recipe. CPU, memory, download and upload appear in that order.
- **[Latte](latte/graphite)** — the Graphite dock layout and a C++/QML preview helper with screen labels. The layout starts with generic launchers.
- **[LibrePods](optional/librepods/PKGBUILD)** — experimental microphone build recipe pinned to a commit from [PR 888](https://github.com/librepods-org/librepods/pull/888). Separate from desktop setup. Review before building. Untested here.

## Install

Developed on CachyOS x86-64, Plasma 6.8.4, Qt 6.12.1. This is a personal configuration. Review the [installer](desktop.py) and stop Vicinae and Latte before replacing their files. The Vicinae profile replaces your settings, enables clipboard history and changes search paths. **Enter in Kill Process sends SIGTERM immediately** to the selected process.

```sh
git clone https://github.com/maxehmoon/dotfiles.git
cd dotfiles
./install.sh --packages
```

The packages command asks pacman to install [build and runtime dependencies](packages/pacman.txt). It is the only step that uses sudo. Install the [matching desktop applications](packages/desktop.txt) separately for the components you want. Start stock Vicinae once to extract its runtime, then stop it. The full Vicinae build verifies both the package binary and the extracted runtime by SHA-256. It downloads the pinned source and its build dependencies.

Run **one** of the following as your normal user.

```sh
./install.sh                        # All three desktop components
./install.sh vicinae                # Custom server, settings, theme and process picker
./install.sh vicinae --theme-only   # Settings, theme and process picker with the stock server
./install.sh kde                    # Top Bar Icons widget and shortcut entry
./install.sh latte                  # Dock layout, local task widget and preview helper
```

You can combine component names. Builds default to four parallel jobs. Set `JOBS` to change this. The installer stages builds before copying files and assumes the standard home-directory locations for configuration, data and state.

## Activate

1. **Vicinae** — run `systemctl --user daemon-reload` and `systemctl --user start vicinae.service`. Enable that unit if you want it to start at login. The service override falls back to the packaged server after its checksum changes. Review and rebase the patch before updating the pin. The theme-only option skips server installation and leaves any prior override alone.
2. **KDE** — log back in, then follow [the panel and shortcut instructions](kde/README.md). Alt+Space and panel placement are deliberate manual choices, so installation leaves your existing bindings and panels untouched.
3. **Latte** — start Latte Dock NG and select Graphite. See [preview setup](latte/graphite/README.md) for the screen capture interface and upgrade notes.

### File search

Installation discovers your XDG document, desktop, download, media, public and template folders. It also includes Projects, Applications and DaVinci Resolve Media when present. It skips existing dated Codex scratch directories and common build, cache and dependency directories under Documents/Code. The installed search paths are a snapshot. Adjust them in Vicinae if you create new project folders. If old entries remain, run Vicinae's rebuild index command.

### Undo

Stop the affected apps. If you created a new panel, remove it in Plasma Edit Mode. Switch away from the Graphite layout before stopping Latte.

```sh
./uninstall.sh
systemctl --user daemon-reload
```

The uninstaller restores the most recent installation as a unit. Repeat to step back further. Files displaced during rollback are kept alongside the originals under `~/.local/state/graphite-dotfiles/`. Keep that directory private. Restart the apps or log back in. System packages, panel edits and shortcut choices remain yours to manage.

## Sources and licences

The Vicinae changes target [v0.31.2](https://github.com/vicinaehq/vicinae/tree/ed0e22a9e3466d5fb8020d53b408cbe2ec183184) and include its [GPLv3 licence](vicinae/COPYING). The Graphite preview is derived from Latte Dock NG 1.5.12 under [GPL-2.0-or-later](latte/graphite/COPYING). The top panel includes [Framework7 Icons](kde/topbar/local.topbar.icons/contents/icons/LICENSE-Framework7-Icons.txt). Component licences apply individually.
