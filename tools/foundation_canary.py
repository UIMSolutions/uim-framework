#!/usr/bin/env python3
"""Use a disposable local Foundation checkout; never update the committed pin."""
import argparse
import json
import os
from pathlib import Path
import re

from check_architecture import PIN, FOUNDATION_URL, check_manifests, check_ecosystem_pin


def prepare(framework, foundation):
    framework, foundation = framework.resolve(), foundation.resolve()
    if framework == foundation or framework in foundation.parents or foundation in framework.parents:
        raise ValueError("Expected separate Framework and Foundation checkouts")
    if not (foundation / "dub.sdl").is_file():
        raise ValueError("Missing Foundation manifest")
    name = re.findall(r'(?m)^\s*name\s+"([^"]+)"', (foundation / "dub.sdl").read_text(encoding="utf-8"))
    if name != ["uim-foundation"]:
        raise ValueError("Unexpected Foundation package")
    # Fail before touching anything if the committed architecture is incorrect.
    check_manifests(framework)
    check_ecosystem_pin(framework)
    manifest = framework / "core/dub.sdl"
    original = manifest.read_text(encoding="utf-8")
    expected = f'dependency "uim-foundation" repository="{FOUNDATION_URL}" version="{PIN}"'
    if original.splitlines().count(expected) != 1:
        raise ValueError("Expected exactly one canonical pinned dependency")
    local = os.path.relpath(foundation, manifest.parent).replace(os.sep, "/")
    if '"' in local or "\n" in local or "\r" in local:
        raise ValueError("Unsafe local dependency path")
    manifest.write_text(original.replace(expected, f'dependency "uim-foundation" path="{local}"', 1),
                        encoding="utf-8")
    # Avoid DUB preferring a saved selection in the disposable checkout.
    for lock in framework.rglob("dub.selections.json"):
        if ".git" not in lock.relative_to(framework).parts:
            lock.unlink()


def verify(foundation, description):
    foundation = foundation.resolve()
    packages = json.loads(description.read_text(encoding="utf-8"))["packages"]
    selected = [p for p in packages if p["name"] == "uim-foundation"
                or p["name"].startswith("uim-foundation:")]
    if not any(p["name"] == "uim-foundation" for p in selected):
        raise ValueError("DUB did not resolve the Foundation root package")
    for package in selected:
        path = Path(package["path"]).resolve()
        root = package["name"] == "uim-foundation"
        if (root and path != foundation) or (not root and path != foundation and foundation not in path.parents):
            raise ValueError(f'Unexpected DUB Foundation package location: {package["name"]}: {path}')
    print(f"Verified Foundation checkout in DUB graph: {foundation}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    prep = sub.add_parser("prepare")
    prep.add_argument("framework", type=Path)
    prep.add_argument("foundation", type=Path)
    confirm = sub.add_parser("verify")
    confirm.add_argument("foundation", type=Path)
    confirm.add_argument("description", type=Path)
    args = parser.parse_args()
    if args.command == "prepare":
        prepare(args.framework, args.foundation)
    else:
        verify(args.foundation, args.description)


if __name__ == "__main__":
    main()
