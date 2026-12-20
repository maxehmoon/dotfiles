# Graphite window previews

Adapted from Latte Dock NG 1.5.12 under GPL-2.0-or-later. See [COPYING](COPYING).

The helper renders local KWin and PipeWire window previews. KScreen supplies display priorities for the screen labels. The generated desktop entry declares the KDE Wayland screen capture interface for the helper. Review [the entry](local.latte.graphite.preview.desktop.in) before enabling it.

Run `./install.sh latte` from the repository root with Latte stopped. The build stages a patched copy of the system task widget with a local QML plugin and preview executable. This override takes precedence over the system widget. It can mask package updates. Uninstall before upgrading Latte and review the substitutions in [stage.py](stage.py) against the new source.

Start Latte and select **Graphite** in the layout manager. The layout contains one dock with generic launchers. Add personal favourites and adjust the screen placement locally. Switch away from Graphite and quit Latte before restoring a backup.
