#!/usr/bin/env python3
"""Check and build Minecraft data pack release zips. Standard library only.

Usage:
    python scripts/build.py check [--tag TAG] [--root DIR]
    python scripts/build.py build [--out DIR] [--root DIR]
    python scripts/build.py tag   [--root DIR]     print the expected git tag
    python scripts/build.py notes [--root DIR]     print the CHANGELOG.md section for this version

--root defaults to the repository root. Point it at a sub-folder to release a pack that lives in a
sub-directory (for example Ender-Multi-grief-Data-Packs/ZeroGrief). Each root has its own release.json.

release.json (see the template):
    name        used in the zip name
    version     MAJOR.MINOR.PATCH
    minecraft   the target label used in the tag and zip name, for example "26.4" or "1.20.2"
    mcmeta      the keys that must appear in pack.mcmeta "pack": either {"pack_format": N}
                or {"min_format": N, "max_format": N}
    variants    optional. {"easy": {"dir": "variants/easy", "description_suffix": " - Easy"}}
                A variant is the base pack with the files of its dir laid over it. It becomes its own zip.
    include     optional list of top-level paths to ship (default: pack.mcmeta, pack.png, data, LICENSE*)
    modrinth    optional, used by scripts/modrinth.py: {"project_id": "AABBCCDD",
                "game_versions": ["26.3", "26.4"], "version_type": "release",
                "variants": "files"}  ("files": one Modrinth version with every zip attached, the default;
                "versions": one Modrinth version per zip)
                game_versions lists every Minecraft version this zip was tested on; it must include "minecraft".

Nothing outside the include list is shipped: scripts/, .github/, release.json and CHANGELOG.md stay in the repository.
"""
import argparse
import json
import re
import sys
import zipfile
from pathlib import Path

# Folder renames that happened in pack format 48 (Minecraft 1.21).
# Source: https://minecraft.wiki/w/Data_pack (history, 24w19a and 24w21a)
LEGACY_DIRS = {
    "functions": "function",
    "loot_tables": "loot_table",
    "recipes": "recipe",
    "advancements": "advancement",
    "predicates": "predicate",
    "item_modifiers": "item_modifier",
    "structures": "structure",
    "tags/functions": "tags/function",
    "tags/blocks": "tags/block",
    "tags/items": "tags/item",
    "tags/entity_types": "tags/entity_type",
    "tags/fluids": "tags/fluid",
    "tags/game_events": "tags/game_event",
}
SINGULAR_FORMAT = 48

DEFAULT_INCLUDE = ["pack.mcmeta", "pack.png", "data", "LICENSE", "LICENSE.md"]
SEMVER = re.compile(r"^\d+\.\d+\.\d+$")
MODRINTH_ID = re.compile(r"^[A-Za-z0-9]{8}$")
MODRINTH_TYPES = ("release", "beta", "alpha")
VARIANT_NAME = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
DISABLE = re.compile(r'datapack\s+disable\s+"file/([^"]+)"')


class Report:
    def __init__(self):
        self.errors = []

    def err(self, msg):
        self.errors.append(msg)
        print(f"ERROR: {msg}")

    def ok(self):
        return not self.errors


def rel(path, root):
    try:
        return path.relative_to(root).as_posix()
    except ValueError:
        return str(path)


def major(value):
    """pack format values are an int or [major, minor]."""
    return value[0] if isinstance(value, list) else value


def zip_name(manifest, variant=None):
    middle = f"-{variant}" if variant else ""
    return f"{manifest['name']}{middle}-mc{manifest['minecraft']}.zip"


def expected_tag(manifest):
    return f"v{manifest['version']}-mc{manifest['minecraft']}"


def format_of(manifest):
    mc = manifest["mcmeta"]
    return major(mc.get("min_format", mc.get("pack_format")))


def load_manifest(root, rep):
    path = root / "release.json"
    try:
        manifest = json.loads(path.read_text(encoding="utf-8"))
    except FileNotFoundError:
        rep.err(f"missing {rel(path, root)}")
        return None
    except ValueError as exc:
        rep.err(f"invalid JSON in release.json: {exc}")
        return None
    for key in ("name", "version", "minecraft", "mcmeta"):
        if key not in manifest:
            rep.err(f"release.json is missing '{key}'")
    if not rep.ok():
        return None
    if not SEMVER.match(manifest["version"]):
        rep.err(f"version '{manifest['version']}' is not MAJOR.MINOR.PATCH")
    for name, spec in manifest.get("variants", {}).items():
        if not VARIANT_NAME.match(name):
            rep.err(f"variant '{name}' must be lowercase letters, digits and dashes")
        if "dir" not in spec or not (root / spec["dir"]).is_dir():
            rep.err(f"variant '{name}': directory {spec.get('dir')!r} not found")
    check_modrinth(manifest, rep)
    return manifest


def check_modrinth(manifest, rep):
    """Offline checks of the optional "modrinth" block (scripts/modrinth.py asks the API for the rest)."""
    mr = manifest.get("modrinth")
    if mr is None:
        return
    if not isinstance(mr, dict):
        rep.err("release.json: 'modrinth' must be an object")
        return
    if not MODRINTH_ID.match(str(mr.get("project_id", ""))):
        rep.err("release.json: modrinth.project_id must be the 8 character project ID (not the slug)")
    versions = mr.get("game_versions", [manifest["minecraft"]])
    if not isinstance(versions, list) or not versions or not all(isinstance(v, str) for v in versions):
        rep.err("release.json: modrinth.game_versions must be a non-empty list of strings")
    elif manifest["minecraft"] not in versions:
        rep.err(f"release.json: modrinth.game_versions must include '{manifest['minecraft']}'")
    if mr.get("variants", "files") not in ("files", "versions"):
        rep.err("release.json: modrinth.variants must be 'files' or 'versions'")
    if mr.get("version_type", "release") not in MODRINTH_TYPES:
        rep.err(f"release.json: modrinth.version_type must be one of {', '.join(MODRINTH_TYPES)}")


def collect(root, manifest, variant=None):
    """Return {path inside the zip: source Path} for the base pack, with a variant laid over it."""
    files = {}
    for entry in manifest.get("include", DEFAULT_INCLUDE):
        path = root / entry
        if path.is_file():
            files[entry] = path
        elif path.is_dir():
            for p in path.rglob("*"):
                if p.is_file() and not p.name.startswith("."):
                    files[rel(p, root)] = p
    if variant:
        vdir = root / manifest["variants"][variant]["dir"]
        for p in vdir.rglob("*"):
            if p.is_file() and not p.name.startswith("."):
                files[rel(p, vdir)] = p
    return files


def read_json(path, label, rep):
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except ValueError as exc:
        rep.err(f"{label}: invalid JSON: {exc}")
    return None


def mcmeta_bytes(files, manifest, variant, rep, label):
    """Return the final pack.mcmeta bytes for a variant, checking it against release.json."""
    if "pack.mcmeta" not in files:
        rep.err(f"{label}: pack.mcmeta is missing")
        return None
    doc = read_json(files["pack.mcmeta"], f"{label}: pack.mcmeta", rep)
    if doc is None:
        return None
    pack = doc.get("pack", {})
    if "description" not in pack:
        rep.err(f"{label}: pack.mcmeta has no pack.description")
    for key, value in manifest["mcmeta"].items():
        if pack.get(key) != value:
            rep.err(f"{label}: pack.mcmeta pack.{key} is {pack.get(key)!r}, release.json says {value!r}")
    suffix = manifest.get("variants", {}).get(variant, {}).get("description_suffix", "") if variant else ""
    if suffix and isinstance(pack.get("description"), str):
        pack["description"] += suffix
    return (json.dumps(doc, indent=2, ensure_ascii=False) + "\n").encode("utf-8")


def check_files(files, manifest, variant, rep):
    label = f"variant '{variant}'" if variant else "base"
    expected_zip = zip_name(manifest, variant)
    mcmeta_bytes(files, manifest, variant, rep, label)

    data_files = {k: v for k, v in files.items() if k.startswith("data/")}
    if not data_files:
        rep.err(f"{label}: no files under data/")
        return

    for key, path in sorted(data_files.items()):
        if key.endswith(".json") or key.endswith(".mcmeta"):
            read_json(path, f"{label}: {key}", rep)

    fmt = format_of(manifest)
    singular = fmt >= SINGULAR_FORMAT
    seen = set()
    for key in data_files:
        parts = key.split("/")
        if len(parts) < 4:
            continue
        inner = "/".join(parts[2:])
        for old, new in LEGACY_DIRS.items():
            wrong, right = (old, new) if singular else (new, old)
            if inner == wrong or inner.startswith(wrong + "/"):
                tag = (parts[1], wrong)
                if tag not in seen:
                    seen.add(tag)
                    rep.err(f"{label}: data/{parts[1]}/{wrong}: pack format {fmt} expects '{right}'")

    func_dir = "function" if singular else "functions"
    for key, path in sorted(data_files.items()):
        parts = key.split("/")
        if len(parts) == 6 and parts[2:4] == ["tags", func_dir] and key.endswith(".json"):
            doc = read_json(path, f"{label}: {key}", rep) or {}
            for entry in doc.get("values", []):
                value = entry["id"] if isinstance(entry, dict) else entry
                if value.startswith("#"):
                    continue
                ns, _, fpath = value.partition(":")
                target = f"data/{ns}/{func_dir}/{fpath}.mcfunction"
                if target not in files:
                    rep.err(f"{label}: {key} lists '{value}' but {target} does not exist")

    for key, path in sorted(data_files.items()):
        if not key.endswith(".mcfunction"):
            continue
        for lineno, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            if line.lstrip().startswith("/"):
                rep.err(f"{label}: {key}:{lineno}: command starts with '/' (not allowed in functions)")
            match = DISABLE.search(line)
            if match and match.group(1) != expected_zip:
                rep.err(
                    f"{label}: {key}:{lineno}: 'datapack disable' names '{match.group(1)}' "
                    f"but this release zip is '{expected_zip}'"
                )


def check(root, tag=None):
    rep = Report()
    manifest = load_manifest(root, rep)
    if manifest is None:
        return rep, None
    if tag is not None and tag != expected_tag(manifest):
        rep.err(f"tag '{tag}' does not match release.json (expected '{expected_tag(manifest)}')")
    for variant in [None] + list(manifest.get("variants", {})):
        check_files(collect(root, manifest, variant), manifest, variant, rep)
    return rep, manifest


def build(root, out_dir):
    rep, manifest = check(root)
    if not rep.ok():
        print(f"{len(rep.errors)} problem(s); not building.")
        return 1
    out_dir = Path(out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    for variant in [None] + list(manifest.get("variants", {})):
        files = collect(root, manifest, variant)
        label = "base" if variant is None else variant
        mcmeta = mcmeta_bytes(files, manifest, variant, Report(), label)
        target = out_dir / zip_name(manifest, variant)
        with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED) as zf:
            for key in sorted(files):
                info = zipfile.ZipInfo(key, date_time=(1980, 1, 1, 0, 0, 0))
                info.compress_type = zipfile.ZIP_DEFLATED
                info.external_attr = 0o644 << 16
                zf.writestr(info, mcmeta if key == "pack.mcmeta" else files[key].read_bytes())
        print(f"built {target} ({len(files)} files)")
    return 0


def changelog_section(root, manifest):
    """The CHANGELOG.md section of this version, or None if there is none. Without a file: a default line."""
    changelog = root / "CHANGELOG.md"
    if not changelog.is_file():
        return f"Release {manifest['version']} for Minecraft {manifest['minecraft']}"
    text = changelog.read_text(encoding="utf-8")
    start = re.compile(rf"^##\s+\[?v?{re.escape(manifest['version'])}\]?.*?$", re.M).search(text)
    if not start:
        return None
    rest = text[start.end():]
    nxt = re.search(r"^##\s", rest, re.M)
    return (rest[: nxt.start()] if nxt else rest).strip()


def notes(root):
    rep, manifest = check(root)
    if manifest is None:
        return 1
    section = changelog_section(root, manifest)
    if section is None:
        print(f"ERROR: CHANGELOG.md has no '## {manifest['version']}' section", file=sys.stderr)
        return 1
    print(section)
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = parser.add_subparsers(dest="cmd", required=True)
    for name in ("check", "build", "tag", "notes"):
        p = sub.add_parser(name)
        p.add_argument("--root", default=str(Path(__file__).resolve().parent.parent))
        if name == "check":
            p.add_argument("--tag")
        if name == "build":
            p.add_argument("--out", default="dist")
    args = parser.parse_args()
    root = Path(args.root).resolve()

    if args.cmd == "check":
        rep, _ = check(root, args.tag)
        print("OK" if rep.ok() else f"{len(rep.errors)} problem(s)")
        return 0 if rep.ok() else 1
    if args.cmd == "build":
        return build(root, args.out)
    if args.cmd == "tag":
        rep, manifest = check(root)
        if manifest is None:
            return 1
        print(expected_tag(manifest))
        return 0
    return notes(root)


if __name__ == "__main__":
    sys.exit(main())
