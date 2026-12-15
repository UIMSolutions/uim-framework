#!/usr/bin/env python3
"""Check repository-level architecture contracts without resolving DUB."""
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PIN = "ededb0c9518836f70333ca8b211225375367c756"
FOUNDATION_URL = "git+https://github.com/UIMSolutions/uim-foundation.git"


def declarations(text, keyword):
    return re.findall(r'^\s*' + keyword + r'\s+"([^"]+)"([^\n]*)$', text, re.M)


def check_graph(graph):
    visited, active = set(), set()

    def visit(node):
        if node in active:
            raise ValueError("dependency cycle: " + node)
        if node in visited:
            return
        if node not in graph:
            raise ValueError("unknown subpackage: " + node)
        active.add(node)
        for dep in graph[node]:
            visit(dep)
        active.remove(node)
        visited.add(node)

    for node in graph:
        visit(node)


def check_manifests(root):
    manifest = (root / "dub.sdl").read_text(encoding="utf-8")
    packages = [name for name, _ in declarations(manifest, "subPackage")]
    root_deps = [name[1:] for name, _ in declarations(manifest, "dependency")
                 if name.startswith(":")]
    if not packages or len(packages) != len(set(packages)) or sorted(packages) != sorted(root_deps):
        raise ValueError("root dependency/subpackage declarations differ or duplicate")
    graph = {}
    owners = []
    for package in [""] + packages:
        text = (root / package / "dub.sdl").read_text(encoding="utf-8")
        deps = declarations(text, "dependency")
        if len({name for name, _ in deps}) != len(deps):
            raise ValueError("duplicate dependency in " + (package or "root"))
        for name, attrs in deps:
            if name == "uim-foundation" or name.startswith("uim-foundation:"):
                owners.append((package, name, attrs))
        if package:
            graph[package] = [name.split(":", 1)[1] for name, _ in deps
                              if name.startswith("uim-framework:")]
    check_graph(graph)
    if len(owners) != 1:
        raise ValueError("expected exactly one direct Foundation dependency")
    package, name, attrs = owners[0]
    if (package != "core" or name != "uim-foundation" or
            f'repository="{FOUNDATION_URL}"' not in attrs or
            f'version="{PIN}"' not in attrs):
        raise ValueError("Foundation must be pinned in core")


def generated(path):
    parts = Path(path).parts
    return (any(part in {".dub", "build", "__pycache__", "_site", ".jekyll-cache"}
                for part in parts[:-1])
            or Path(path).suffix.lower() in {".o", ".obj", ".so", ".dll", ".dylib", ".a", ".lib", ".exe", ".pyc"}
            or Path(path).name == ".jekyll-metadata")


def main():
    check_manifests(ROOT)
    tracked = subprocess.check_output(["git", "ls-files", "-z"], cwd=ROOT).decode("utf-8").split("\0")
    bad = [path for path in tracked if path and generated(path)]
    if bad:
        raise ValueError("tracked generated files: " + ", ".join(bad))
    print("Architecture checks passed")


if __name__ == "__main__":
    main()
