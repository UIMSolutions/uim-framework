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
    for package in packages:
        version = package.get("version")
        if version not in (expected, "v" + expected):
            raise ValueError(f"{package['name']}: expected {expected}, got {version!r}")
    return len(packages)


if __name__ == "__main__":
    graph = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
    count = check_graph(graph, sys.argv[2])
    print(f"Verified {count} Foundation package entries at {sys.argv[2]}")
