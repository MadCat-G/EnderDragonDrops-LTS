#!/usr/bin/env python3
"""Publish the built release zips of a data pack to Modrinth as one new version. Standard library only.

Usage:
    python scripts/modrinth.py [--tag TAG] [--dist DIR] [--root DIR] [--dry-run] [--optional]

Run after `python scripts/build.py build`. It reads release.json (the "modrinth" block, see build.py),
CHANGELOG.md and the zips in --dist (default: dist), and creates one Modrinth version with every zip
attached (the base zip is the primary file, variants are additional files). With
"variants": "versions" in the modrinth block it creates one version per zip instead
("<version>+mc<minecraft>-<variant>" for variants).

    --dry-run    check everything and print what would be sent; sends nothing, needs no token
    --optional   exit 0 with a warning when MODRINTH_TOKEN is not set (the workflow uses this)
    --tag        refuse to run if the tag does not match release.json

Environment:
    MODRINTH_TOKEN       personal access token with the "Create versions" scope (never put it in a file)
    MODRINTH_API         API base URL, default https://api.modrinth.com/v2 (tests point it at a local server)
    GITHUB_REPOSITORY    used in the User-Agent header, which Modrinth asks to be identifying

Safe to re-run: versions whose version_number already exists on the project are skipped. The version number is "<version>+mc<minecraft>", matching the git tag v<version>-mc<minecraft>.

API reference: https://docs.modrinth.com/api/operations/createversion/
"""
import argparse
import json
import os
import sys
import urllib.error
import urllib.request
import uuid
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build  # noqa: E402  (same folder)

DEFAULT_API = "https://api.modrinth.com/v2"


def user_agent():
    repo = os.environ.get("GITHUB_REPOSITORY", "local")
    return f"github.com/{repo} release script"


def request(method, url, token=None, body=None, content_type=None):
    headers = {"User-Agent": user_agent()}
    if token:
        headers["Authorization"] = token
    if content_type:
        headers["Content-Type"] = content_type
    req = urllib.request.Request(url, data=body, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=120) as resp:
            return json.loads(resp.read().decode("utf-8") or "null")
    except urllib.error.HTTPError as exc:
        detail = exc.read().decode("utf-8", "replace")
        raise SystemExit(f"ERROR: {method} {url} -> HTTP {exc.code}: {detail}")
    except urllib.error.URLError as exc:
        raise SystemExit(f"ERROR: {method} {url} failed: {exc.reason}")


def multipart(fields, files):
    """fields: [(name, content_type, bytes)], files: [(part name, file name, bytes)]. Returns (body, content type)."""
    boundary = uuid.uuid4().hex
    out = []
    for name, ctype, data in fields:
        out.append(f'--{boundary}\r\nContent-Disposition: form-data; name="{name}"\r\nContent-Type: {ctype}\r\n\r\n'.encode())
        out.append(data + b"\r\n")
    for name, filename, data in files:
        out.append(
            f'--{boundary}\r\nContent-Disposition: form-data; name="{name}"; filename="{filename}"\r\n'
            f"Content-Type: application/zip\r\n\r\n".encode()
        )
        out.append(data + b"\r\n")
    out.append(f"--{boundary}--\r\n".encode())
    return b"".join(out), f"multipart/form-data; boundary={boundary}"


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--root", default=str(Path(__file__).resolve().parent.parent))
    parser.add_argument("--dist", default="dist")
    parser.add_argument("--tag")
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--optional", action="store_true")
    args = parser.parse_args()
    root = Path(args.root).resolve()
    dist = Path(args.dist)
    if not dist.is_absolute():
        dist = (Path.cwd() / dist).resolve()

    rep, manifest = build.check(root, args.tag)
    if not rep.ok():
        return 1
    mr = manifest.get("modrinth")
    if not mr:
        print("release.json has no 'modrinth' block: nothing to publish.")
        return 0

    token = os.environ.get("MODRINTH_TOKEN", "")
    if not args.dry_run and not token:
        if args.optional:
            print("::warning::MODRINTH_TOKEN is not set; skipping the Modrinth upload.")
            return 0
        print("ERROR: MODRINTH_TOKEN is not set.")
        return 1

    api = os.environ.get("MODRINTH_API", DEFAULT_API).rstrip("/")
    project = mr["project_id"]
    game_versions = mr.get("game_versions", [manifest["minecraft"]])
    number = f"{manifest['version']}+mc{manifest['minecraft']}"

    variants = [None] + list(manifest.get("variants", {}))
    zips = []
    for variant in variants:
        path = dist / build.zip_name(manifest, variant)
        if not path.is_file():
            print(f"ERROR: {path} not found; run `python scripts/build.py build` first.")
            return 1
        zips.append(path)

    known = {item["version"] for item in request("GET", f"{api}/tag/game_version")}
    unknown = [v for v in game_versions if v not in known]
    if unknown:
        print(f"ERROR: Modrinth does not know the Minecraft version(s) {', '.join(unknown)}; check game_versions in release.json.")
        return 1

    existing = request("GET", f"{api}/project/{project}/version")

    notes = build.changelog_section(root, manifest)
    if notes is None:
        print(f"ERROR: CHANGELOG.md has no '## {manifest['version']}' section.")
        return 1

    # "files": one version with every zip attached. "versions": one version per zip.
    if mr.get("variants", "files") == "versions":
        groups = [([z], None if v is None else v) for z, v in zip(zips, variants)]
    else:
        groups = [(zips, None)]

    plans = []
    for group, variant in groups:
        suffix = f"-{variant}" if variant else ""
        label = f" {variant}" if variant else ""
        parts = [f"file{i}" for i in range(len(group))]
        plans.append((
            group,
            {
                "project_id": project,
                "name": f"{manifest['name']}{label} {manifest['version']} for Minecraft {manifest['minecraft']}",
                "version_number": number + suffix,
                "changelog": notes,
                "dependencies": mr.get("dependencies", []),
                "game_versions": game_versions,
                "version_type": mr.get("version_type", "release"),
                "loaders": ["datapack"],
                "featured": bool(mr.get("featured", False)),
                "file_parts": parts,
                "primary_file": parts[0],
            },
        ))

    have = {v.get("version_number") for v in existing}
    todo = []
    for group, data in plans:
        if data["version_number"] in have:
            print(f"Modrinth project {project} already has version {data['version_number']}: skipping it.")
        else:
            todo.append((group, data))
    if not todo:
        print("Nothing to do.")
        return 0

    for group, data in todo:
        print(f"Modrinth version {data['version_number']} for {', '.join(game_versions)}: {', '.join(z.name for z in group)}")
        if args.dry_run:
            print(json.dumps(data, indent=2))
    if args.dry_run:
        print("Dry run: nothing sent.")
        return 0

    for group, data in todo:
        body, ctype = multipart(
            [("data", "application/json", json.dumps(data).encode("utf-8"))],
            [(part, z.name, z.read_bytes()) for part, z in zip(data["file_parts"], group)],
        )
        created = request("POST", f"{api}/version", token=token, body=body, content_type=ctype)
        print(f"Published {data['version_number']}: version id {created.get('id')} ({len(group)} file(s)).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
