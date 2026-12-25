#!/usr/bin/env python3
"""Reject missing or non-exact Foundation versions in DUB describe output."""
import json
import sys
from pathlib import Path


def check_graph(graph, expected):
    packages = [
        package for package in graph["packages"]
        if package["name"] == "uim-foundation"
        or package["name"].startswith("uim-foundation:")
    ]
    if not packages:
        raise ValueError("Foundation is missing from the resolved DUB graph")
    if len({package["name"] for package in packages}) != len(packages):
        raise ValueError("Duplicate Foundation package entries in DUB graph")
    for package in packages:
        version = package.get("version")
        if version not in (expected, "v" + expected):
            raise ValueError(f"{package['name']}: expected {expected}, got {version!r}")
    return len(packages)


if __name__ == "__main__":
    graph = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
    from check_architecture import FOUNDATION_VERSION
    expected = sys.argv[2] if len(sys.argv) > 2 else FOUNDATION_VERSION
    count = check_graph(graph, expected)
    print(f"Verified {count} Foundation package entries at {expected}")
