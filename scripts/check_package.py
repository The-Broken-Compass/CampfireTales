"""List what a packaged release would contain, without running the packager.

Reads the `ignore` list from .pkgmeta, walks the repository the way the
BigWigs packager copies it (dot files and the ignored paths are left out),
then checks each TOC against the result:

- every file a TOC loads must ship;
- the IconTexture must ship;
- every shipped .lua file should be loaded by at least one TOC.

Usage, from the repository root:  py scripts/check_package.py
Standard library only. Exits 1 if a check fails.
"""

import fnmatch
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def pkgmeta():
    """Parse the small part of .pkgmeta this repo uses: package-as and ignore."""
    meta = {"package-as": None, "ignore": []}
    section = None
    with open(os.path.join(ROOT, ".pkgmeta"), encoding="utf-8") as fh:
        for raw in fh:
            line = raw.split("#", 1)[0].rstrip()
            if not line.strip():
                continue
            if not line.startswith((" ", "\t", "-")):
                key, _, value = line.partition(":")
                section = key.strip()
                if section == "package-as":
                    meta["package-as"] = value.strip()
                continue
            item = line.strip()
            if section == "ignore" and item.startswith("- "):
                meta["ignore"].append(item[2:].strip().strip("\"'"))
    return meta


def tracked_files():
    """Files git knows about, so local clutter does not count."""
    out = subprocess.run(["git", "ls-files", "-z"], cwd=ROOT, capture_output=True, check=True)
    return sorted(p for p in out.stdout.decode("utf-8").split("\0") if p)


def ignored(path, patterns):
    parts = path.split("/")
    if any(p.startswith(".") for p in parts):
        return True
    for pat in patterns:
        pat = pat.rstrip("/")
        if path == pat or path.startswith(pat + "/") or fnmatch.fnmatch(path, pat):
            return True
    return False


def toc_info(name):
    files, icon = [], None
    with open(os.path.join(ROOT, name), encoding="utf-8") as fh:
        for raw in fh:
            line = raw.strip()
            m = re.match(r"##\s*IconTexture:\s*(.+)", line)
            if m:
                icon = m.group(1).strip()
            if line and not line.startswith("#"):
                files.append(line.replace("\\", "/"))
    return files, icon


def main():
    meta = pkgmeta()
    package = meta["package-as"]
    shipped = [p for p in tracked_files() if not ignored(p, meta["ignore"])]
    print(f"package-as: {package}")
    print(f"ignore: {', '.join(meta['ignore'])}")
    print(f"\n{len(shipped)} files would ship in {package}/:")
    for p in shipped:
        print(f"  {p}")

    ok = True
    tocs = [p for p in shipped if "/" not in p and p.endswith(".toc")]
    loaded_anywhere = set()
    for toc in tocs:
        files, icon = toc_info(toc)
        loaded_anywhere.update(files)
        missing = [f for f in files if f not in shipped]
        unused = [p for p in shipped if p.endswith(".lua") and p not in files]
        print(f"\n{toc}: loads {len(files)} files")
        for f in missing:
            print(f"  MISSING from package: {f}")
            ok = False
        if icon:
            prefix = f"Interface/AddOns/{package}/"
            rel = icon.replace("\\", "/")
            if rel.startswith(prefix):
                rel = rel[len(prefix):]
                state = "ships" if rel in shipped else "MISSING"
                ok = ok and rel in shipped
            else:
                state = "game texture"
            print(f"  IconTexture {icon}: {state}")
        print(f"  shipped but not loaded by this TOC: {', '.join(unused) if unused else 'none'}")
    stray = [p for p in shipped if p.endswith(".lua") and p not in loaded_anywhere]
    print(f"\n.lua files no TOC loads: {', '.join(stray) if stray else 'none'}")
    ok = ok and not stray
    print("\nOK" if ok else "\nFAILED")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
