"""Stage desktop components before changing anything under the user's profile."""
import argparse
import datetime
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
HOME = Path.home()
STATE = HOME / ".local/state/graphite-dotfiles"
SHARE = Path(".local/share")
PLASMOIDS = SHARE / "plasma/plasmoids"


def file_search():
    roots = []
    for key in ("DESKTOP", "DOCUMENTS", "DOWNLOAD", "PICTURES", "VIDEOS", "MUSIC",
                "PUBLICSHARE", "TEMPLATES"):
        result = subprocess.check_output(["xdg-user-dir", key], text=True).strip()
        path = Path(result)
        if path.is_absolute() and path.is_dir() and path.resolve() not in (HOME.resolve(), Path("/")):
            roots.append(path)
    for name in ("Projects", "Applications", "DaVinci Resolve Media"):
        if (HOME / name).is_dir():
            roots.append(HOME / name)
    if not roots:
        raise SystemExit("No personal folders found. Configure XDG user directories first.")
    documents = Path(subprocess.check_output(["xdg-user-dir", "DOCUMENTS"], text=True).strip())
    excluded = set()
    if documents in roots:
        excluded.update(documents.glob("Codex/????-??-??/*/work"))
        code = documents / "Code"
        for parent, children, _ in os.walk(code):
            for name in children.copy():
                if name in {".git", ".venv", "node_modules", ".cache"}:
                    children.remove(name)  # Already ignored by Vicinae
                elif name in {"build", "target", ".stversions", "vendor", "cache", ".theos"}:
                    excluded.add(Path(parent) / name)
                    children.remove(name)
    return {"indexingPaths": list(dict.fromkeys(map(str, roots))),
            "excludedIndexingPaths": sorted(str(p) for p in excluded if p.is_dir())}


def stage(components, tmp, theme_only):
    files = {}
    if "vicinae" in components:
        src = ROOT / "vicinae"
        settings = json.loads((src / "settings.json").read_text())
        settings["providers"]["files"] = {"preferences": file_search()}
        generated = tmp / "settings.json"
        generated.write_text(json.dumps(settings, indent=2) + "\n")
        files[Path(".config/vicinae/settings.json")] = generated
        files[SHARE / "vicinae/themes/cast-dark.toml"] = src / "themes/cast-dark.toml"
        files[SHARE / "vicinae/extensions/process-picker"] = src / "extensions/process-picker"
        if not theme_only:
            subprocess.run([src / "build.sh", tmp / "server"], check=True)
            files[Path(".local/lib/vicinae-spacing")] = tmp / "server"
            override = Path(".config/systemd/user/vicinae.service.d/highlight-spacing.conf")
            files[override] = src / "highlight-spacing.conf"

    if "kde" in components:
        files[PLASMOIDS / "local.topbar.icons"] = ROOT / "kde/topbar/local.topbar.icons"
        shortcut = "net.local.vicinae.desktop"
        files[SHARE / "applications" / shortcut] = ROOT / "kde/shortcuts" / shortcut

    if "latte" in components:
        src = ROOT / "latte"
        subprocess.run([src / "build.sh", tmp / "latte"], check=True)
        widget = PLASMOIDS / "org.kde.latte.plasmoid"
        files[widget] = tmp / "latte" / widget.name
        layout = "Graphite.layout.latte"
        files[Path(".config/latte") / layout] = src / "layouts" / layout
        name = "local.latte.graphite.preview.desktop"
        exe = HOME / widget / "contents/ui/graphite/graphite-preview"
        if any(c in str(exe) for c in '"`$%\\\n\r'):
            raise SystemExit("Unsupported character in the desktop entry path.")
        template = (src / "graphite" / (name + ".in")).read_text()
        (tmp / name).write_text(template.replace("@PREVIEW@", str(exe)))
        files[SHARE / "applications" / name] = tmp / name
    return files


def move(source, dest):
    dest.parent.mkdir(parents=True, exist_ok=True)
    shutil.move(str(source), str(dest))


def restore(backup):
    paths = json.loads((backup / "manifest.json").read_text())
    for name in reversed(paths):
        path = Path(name)
        if path.is_absolute() or ".." in path.parts or path.parts[:1] not in [(".config",), (".local",)]:
            raise SystemExit("Invalid backup entry")
        dest = HOME / path
        current = backup / "removed" / path
        original = backup / "original" / path
        if os.path.lexists(current):
            continue
        if os.path.lexists(dest):
            move(dest, current)
        if os.path.lexists(original):
            move(original, dest)
    (backup / "manifest.json").rename(backup / "restored.json")
    print("Restored previous files. Displaced copies:", backup / "removed")


def install(files):
    stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M%S-%f")
    backup = STATE / stamp
    backup.mkdir(parents=True, mode=0o700)
    print("Backup:", backup)
    changed = []
    manifest = backup / "manifest.json"
    manifest.write_text("[]")
    try:
        for path, source in files.items():
            dest = HOME / path
            dest.parent.mkdir(parents=True, exist_ok=True)
            if os.path.lexists(dest):
                move(dest, backup / "original" / path)
            changed.append(str(path))
            manifest.write_text(json.dumps(changed, indent=2))
            if source.is_dir():
                shutil.copytree(source, dest)
            else:
                shutil.copy2(source, dest)
            print("Installed", path)
    except BaseException:
        restore(backup)
        raise


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=["install", "restore"])
    parser.add_argument("components", nargs="*", metavar="COMPONENT")
    parser.add_argument("--theme-only", action="store_true", help="Skip the custom Vicinae server")
    args = parser.parse_args()
    if os.geteuid() == 0:
        parser.error("Run as your normal desktop user.")
    if args.action == "restore":
        if args.components or args.theme_only:
            parser.error("uninstall.sh restores the last installation as a unit.")
        manifests = sorted(STATE.glob("*/manifest.json"))
        if not manifests:
            raise SystemExit("No pending backups.")
        restore(manifests[-1].parent)
    else:
        choices = {"kde", "latte", "vicinae"}
        components = set(args.components) or ({"vicinae"} if args.theme_only else choices)
        if not components <= choices or (args.theme_only and "vicinae" not in components):
            parser.error("Choose vicinae, kde or latte. --theme-only requires vicinae.")
        with tempfile.TemporaryDirectory() as tmp:
            install(stage(components, Path(tmp), args.theme_only))
    print("Reload systemd user units and restart the affected apps. See README.md.")


if __name__ == "__main__":
    main()
