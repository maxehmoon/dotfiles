# Top panel and shortcuts

Install the [KVitals](https://github.com/yassine20011/kvitals), [Window Title Reborn](https://github.com/ShrekBytes/window-title-reborn) and [Panel Transparency Toggle](https://github.com/sanjay-kr-commit/panelTransparencyToggleForPlasma6) widgets separately. Run `./install.sh kde` from the repository root and log back in to refresh Plasma.

## Existing panel

Add **Top Bar Icons** to the same panel as KVitals and the system tray. This hidden widget replaces the CPU, memory, transfer and volume icons. It also tints the Granola tray icon when present. It follows Plasma's widget tree, so check it after Plasma or KVitals upgrades.

Use a non-floating 30 px top panel. Arrange these widgets left to right.

1. Transparency toggle, window title in bold and global menu.
2. Expanding spacer, digital clock in Inter Medium, expanding spacer.
3. Fixed 14 px spacer, KVitals, system tray and Top Bar Icons.

Use Inter Medium at 13 px and 18 px icons for KVitals. Pin CPU usage, RAM percentage, download and upload in that order. Disable separators.

## New panel

On a fresh Plasma desktop without a top panel, review [create-panel.js](topbar/create-panel.js) first. With the widgets installed, run the following from the repository root in the graphical session.

```sh
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$(cat kde/topbar/create-panel.js)"
```

This optional step creates a panel in the current Plasma profile. Use Edit Mode to remove it, including if a widget could not load. The file uninstaller leaves panel arrangements alone.

## Launcher shortcut

The desktop entry runs `vicinae toggle`. In System Settings → Keyboard → Shortcuts, assign **Alt+Space** to Open Vicinae. Resolve any KRunner conflict there. To undo, remove the binding before uninstalling the desktop entry.
