"""Check that each edition's TOC registers exactly its upstream starter library.

Runs the data files listed in a TOC (everything that feeds CT.libraryPacks,
in TOC order, stopping before Library.lua) with a small Lua subset
interpreter, then builds the catalogue the way Library.lua does and compares
it with the catalogue from the matching upstream release zip.

Usage, from the repository root:

    py scripts/verify_editions.py --forever-zip PATH --retail-zip PATH

Standard library only. The zips are read in memory and nothing from them is
written to disk.
"""

import argparse
import os
import sys
import zipfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from luamini import Interpreter, LuaError, Table, to_python  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ADDON = "CampfireTales"
REPO_TOCS = {"Forever": "CampfireTales_Camelot.toc", "Retail": "CampfireTales_Mainline.toc"}
ZIP_TOC = ADDON + "/" + ADDON + ".toc"


def toc_files(text):
    files = []
    for raw in text.splitlines():
        line = raw.strip()
        if line and not line.startswith("#"):
            files.append(line.replace("\\", "/"))
    return files


def data_files(files):
    """The files that register starter packs: everything before Library.lua
    whose name marks it as library data."""
    out = []
    for f in files:
        if f == "Library.lua":
            break
        base = os.path.basename(f)
        if base.startswith(("Library", "Retail", "Forever")) and base.endswith(".lua"):
            out.append(f)
    return out


def run_packs(files, read):
    lua = Interpreter()
    ct = Table()
    for f in files:
        try:
            lua.run(read(f), f, ("CampfireTales", ct))
        except LuaError as e:
            raise SystemExit("Lua error: %s" % e) from None
    packs = ct.get("libraryPacks")
    if packs is None:
        raise SystemExit("No CT.libraryPacks after running " + ", ".join(files))
    return to_python(packs)


def catalogue(packs):
    """Mirror of the entry-building loop in Library.lua: one record per
    starter entry, in catalogue order, with every field Library.lua derives."""
    out = []
    for p in packs:
        p = p if isinstance(p, dict) else {}
        key, name, category = p.get("key"), p.get("name"), p.get("category")
        cat = category or ("Zones" if key == "zephras" else "Cities")
        # Lua: pack.cityReputation or (not pack.category and pack.key~="zephras")
        city_rep = p.get("cityReputation") or ((not category) and key != "zephras")
        entries = p.get("entries") or []
        for item in entries:
            kind, slug, title, tags, body = item[0], item[1], item[2], item[3], item[4]
            style = item[5] if len(item) > 5 else None
            if not style:
                if kind == "Rumor":
                    style = "Rumor hook"
                elif "humor" in tags:
                    style = "Humor"
                elif "ghost story" in tags:
                    style = "Spooky"
                else:
                    style = "Folklore"
            out.append({
                "id": "cft:starter:%s:%s" % (key, slug),
                "title": title, "body": body, "kind": kind,
                "location": p.get("location") or name,
                "tags": ((name + ", " + tags) if category else tags) + ", starter library",
                "region": name, "faction": p.get("faction"), "category": cat,
                "cityReputation": bool(city_rep), "style": style,
            })
    return out


def compare(label, got, want):
    ok = True
    gids = [e["id"] for e in got]
    wids = [e["id"] for e in want]
    if len(set(gids)) != len(gids):
        print(f"  {label}: duplicate IDs in the new build")
        ok = False
    missing = [i for i in wids if i not in set(gids)]
    extra = [i for i in gids if i not in set(wids)]
    for i in missing[:10]:
        print(f"  {label}: missing {i}")
    for i in extra[:10]:
        print(f"  {label}: unexpected {i}")
    if missing or extra:
        ok = False
    want_by = {e["id"]: e for e in want}
    changed = [e["id"] for e in got if e["id"] in want_by and e != want_by[e["id"]]]
    for i in changed[:10]:
        diff = [k for k in want_by[i] if want_by[i][k] != next(e for e in got if e["id"] == i)[k]]
        print(f"  {label}: {i} differs in {', '.join(diff)}")
    if changed:
        ok = False
    if ok and gids != wids:
        first = next(n for n, (a, b) in enumerate(zip(gids, wids)) if a != b)
        print(f"  {label}: same entries, different order from position {first}: {gids[first]} vs {wids[first]}")
        ok = False
    return ok


def summary(entries):
    counts = {}
    for e in entries:
        counts[e["category"]] = counts.get(e["category"], 0) + 1
    return ", ".join(f"{k} {counts[k]}" for k in sorted(counts))


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--forever-zip", required=True, help="upstream CampfireTales Forever release zip")
    ap.add_argument("--retail-zip", required=True, help="upstream CampfireTales Retail release zip")
    args = ap.parse_args()

    def read_repo(f):
        with open(os.path.join(ROOT, f), encoding="utf-8") as fh:
            return fh.read()

    failed = False
    for edition, zpath in (("Forever", args.forever_zip), ("Retail", args.retail_zip)):
        with zipfile.ZipFile(zpath) as z:
            def read_zip(f, z=z):
                return z.read(ADDON + "/" + f).decode("utf-8")
            ref_files = data_files(toc_files(read_zip(ADDON + ".toc")))
            want = catalogue(run_packs(ref_files, read_zip))
        toc = REPO_TOCS[edition]
        new_files = data_files(toc_files(read_repo(toc)))
        got = catalogue(run_packs(new_files, read_repo))
        print(f"{edition}: {toc}")
        print(f"  data files: {' '.join(new_files)}")
        print(f"  upstream zip:  {len(want)} entries ({summary(want)})")
        print(f"  this tree:  {len(got)} entries ({summary(got)})")
        if compare(edition, got, want):
            print("  OK: identical entries, fields and order")
        else:
            failed = True
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
