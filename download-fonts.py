#!/usr/bin/env python3

import argparse
import os
import shutil
import subprocess
import sys
import urllib.request
import zipfile
from pathlib import Path

BASE_URL = "https://github.com/ryanoasis/nerd-fonts/releases/latest/download"
FONTS = ["ComicShannsMono", "CommitMono", "Hack", "FiraCode"]
FONT_DIR = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share") / "fonts"

def confirm(font: str, default: bool) -> bool:
    hint = "[Y/n]" if default else "[y/N]"
    try:
        reply = input(f"Install {font}? {hint} ").strip().lower()
    except EOFError:
        return default
    if not reply:
        return default
    return reply.startswith("y")

def install(font: str, dry: bool) -> None:
    url = f"{BASE_URL}/{font}.zip"
    zip_path = FONT_DIR / f"{font}.zip"
    print(f"==> {font}")
    if dry:
        print(f"[dry-run] download {url} -> {zip_path}")
        print(f"[dry-run] extract {zip_path} into {FONT_DIR} (no overwrite)")
        print(f"[dry-run] remove {zip_path}")
        return
    try:
        urllib.request.urlretrieve(url, zip_path)
        with zipfile.ZipFile(zip_path) as zf:
            for member in zf.infolist():
                # Same as `unzip -n`: never overwrite existing files
                if (FONT_DIR / member.filename).exists():
                    continue
                zf.extract(member, FONT_DIR)
    finally:
        zip_path.unlink(missing_ok=True)

def main() -> int:
    font_list = ", ".join(f"{i}={f}" for i, f in enumerate(FONTS))
    parser = argparse.ArgumentParser(
        description="Install Nerd Fonts.",
        epilog=f"fonts: {font_list}",
    )
    parser.add_argument("-a", "--all", action="store_true",
                        help="install every font without prompting")
    parser.add_argument("-d", "--dry-run", action="store_true",
                        help="show what would be done, change nothing")
    parser.add_argument("-i", "--default-index", type=int, default=-1, metavar="N",
                        help="index of the font that defaults to Yes; "
                             "negative counts from the end (default: -1, the last)")
    args = parser.parse_args()
    n = len(FONTS)
    if not -n <= args.default_index < n:
        parser.error(f"--default-index must be between {-n} and {n - 1}")
    default_index = args.default_index % n
    if not args.dry_run:
        FONT_DIR.mkdir(parents=True, exist_ok=True)
    else:
        print(f"[dry-run] mkdir -p {FONT_DIR}")
    installed = 0
    for i, font in enumerate(FONTS):
        if not args.all and not confirm(font, default=(i == default_index)):
            print(f"Skipping {font}")
            continue
        try:
            install(font, args.dry_run)
        except Exception as e:
            print(f"Failed to install {font}: {e}", file=sys.stderr)
            return 1
        installed += 1
    if not installed:
        print("Nothing installed.")
    elif args.dry_run:
        print("[dry-run] fc-cache -f")
    elif shutil.which("fc-cache"):
        subprocess.run(["fc-cache", "-f"], check=True)
    else:
        print("fc-cache not found; skipping cache refresh", file=sys.stderr)
    return 0

if __name__ == "__main__":
    sys.exit(main())
