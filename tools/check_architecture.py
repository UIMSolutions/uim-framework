#!/usr/bin/env python3
"""Check repository-level architecture contracts without resolving DUB."""
import re
import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PIN = "82194d7d66cd80730dcd98143201b765f42ded7d"  # immutable release source commit
FOUNDATION_VERSION = "0.2.0"
FOUNDATION_DEPENDENCY = f'dependency "uim-foundation" version="=={FOUNDATION_VERSION}"'
VIBE_D_CONSTRAINT = "~>0.10.7"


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


def valid_foundation_selection(selected):
    # Registry selections may be strings or version-only objects. Reject
    # every repository/path override and any unrecognized source metadata.
    if isinstance(selected, dict):
        if set(selected) != {"version"}:
            return False
        selected = selected["version"]
    return selected in (FOUNDATION_VERSION, "v" + FOUNDATION_VERSION)


def check_manifests(root):
    manifest = (root / "dub.sdl").read_text(encoding="utf-8")
    packages = [name for name, _ in declarations(manifest, "subPackage")]
    root_deps = [name[1:] for name, _ in declarations(manifest, "dependency")
                 if name.startswith(":")]
    if not packages or len(packages) != len(set(packages)) or sorted(packages) != sorted(root_deps):
        raise ValueError("root dependency/subpackage declarations differ or duplicate")
    graph = {}
    owners = []
    vibe_packages = set()
    for package in [""] + packages:
        text = (root / package / "dub.sdl").read_text(encoding="utf-8")
        deps = declarations(text, "dependency")
        if len({name for name, _ in deps}) != len(deps):
            raise ValueError("duplicate dependency in " + (package or "root"))
        for name, attrs in deps:
            if name == "vibe-d":
                versions = re.findall(r'\bversion\s*=\s*"([^"]+)"', attrs)
                if versions != [VIBE_D_CONSTRAINT]:
                    raise ValueError(
                        f"vibe-d in {package or 'root'} must use {VIBE_D_CONSTRAINT}"
                    )
                vibe_packages.add(package)
            if name == "uim-foundation" or name.startswith("uim-foundation:"):
                owners.append((package, name, attrs))
        if package:
            graph[package] = [name.split(":", 1)[1] for name, _ in deps
                              if name.startswith("uim-framework:")]
    if not {"", "core"}.issubset(vibe_packages):
        raise ValueError("vibe-d must be declared in root and core")
    check_graph(graph)
    # DUB can prefer an old saved selection to the manifest pin.
    for package in [""] + packages:
        lock = root / package / "dub.selections.json"
        if lock.is_file():
            selected = json.loads(lock.read_text(encoding="utf-8")).get("versions", {}).get("uim-foundation")
            if selected is not None and not valid_foundation_selection(selected):
                raise ValueError("stale Foundation selection: " + str(lock.relative_to(root)))
    if len(owners) != 1:
        raise ValueError("expected exactly one direct Foundation dependency")
    package, name, attrs = owners[0]
    attr_pattern = r'([A-Za-z][\w-]*)\s*=\s*"([^"]*)"'
    pairs = re.findall(attr_pattern, attrs)
    if (package != "core" or name != "uim-foundation" or
            not re.fullmatch(r"[0-9a-f]{40}", PIN) or
            not re.fullmatch(r"(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)", FOUNDATION_VERSION) or
            len(pairs) != 1 or
            dict(pairs) != {"version": "==" + FOUNDATION_VERSION} or
            re.sub(attr_pattern, "", attrs).strip()):
        raise ValueError("Foundation must be pinned in core")


def check_ecosystem_pin(root):
    # The independent baseline must match the verified release source commit.
    # Require the explicit matrix entry; do not accept a moving branch or a
    # second Foundation entry. The forward canary is a separate workflow.
    text = (root / ".github/workflows/uim-ecosystem.yml").read_text(encoding="utf-8")
    entries = re.findall(r"(?m)^[ \t]*- repo: uim-foundation[ \t]*$", text)
    refs = re.findall(
        r"(?m)^([ \t]*)- repo: uim-foundation[ \t]*\n\1  ref: ([^\s]+)[ \t]*$", text)
    if len(entries) != 1 or len(refs) != 1 or refs[0][1] != PIN:
        raise ValueError("Ecosystem Foundation baseline must match the immutable pin")


def generated(path):
    parts = Path(path).parts
    return (any(part in {".dub", "build", "__pycache__", "_site", ".jekyll-cache"}
                for part in parts[:-1])
            or Path(path).suffix.lower() in {".o", ".obj", ".so", ".dll", ".dylib", ".a", ".lib", ".exe", ".pyc"}
            or Path(path).name == ".jekyll-metadata")


# Git blob hashes of reviewed compatibility modules. Updating a facade requires
# explicit review of this ownership baseline (including any test-only edits).
import hashlib

FOUNDATION_FACADES = {
    "booleans/toggle": "cd5ad71b1b492efd900917946fc914ed01b6f7e1",
    "booleans/translate": "617bb1b4e70486b6b90559f0d89ad0c0b0638edd",
    "uuids/convert": "88f4f5344b4ff8020d8274518b4705eec6e31e27",
    "uuids/nulls": "bc4e277726eb03e67fb4d3faa206f0dca9c179ea",
    "nulls": "af504b0bb7236535d20e5e46550bcead5562f07c",
    "strings/capitalize": "da4f1d9397f5f2bf0ff292e1e58f9a4db4bc528d",
    "strings/delimit": "e3029dd202191fb55d4fde87086a1dbe7e3b95f7",
    "strings/lower": "8a7c727f06d8d3c17189447b89d05e541d6aa543",
}

def check_foundation_facades(root):
    for relative, expected in FOUNDATION_FACADES.items():
        path = root / "core/source/uim/core/datatypes" / (relative + ".d")
        if not path.is_file():
            raise ValueError("missing Foundation facade: " + relative)
        data = path.read_bytes().replace(b"\r\n", b"\n")
        digest = hashlib.sha1(b"blob " + str(len(data)).encode("ascii") + b"\0" + data).hexdigest()
        if digest != expected:
            raise ValueError("Foundation facade changed; review ownership contract: " + relative)


def check_service_store_modules(root):
    # The deprecated infrastructure paths only forward to canonical
    # persistence storages. D module identity must match the import path;
    # stale authorization names can produce conflicting LDC ModuleInfo.
    source = root / "service/source"
    stores = source / "uim/service/infrastructure/stores"
    files = sorted(stores.rglob("*.d"))
    if not files:
        raise ValueError("missing infrastructure store facades")
    for path in files:
        parts = path.relative_to(source).with_suffix("").parts
        module = ".".join(parts[:-1] if parts[-1] == "package" else parts)
        text = path.read_text(encoding="utf-8")
        declared = re.findall(r"(?m)^\s*module\s+([\w.]+)\s*;", text)
        if declared != [module]:
            raise ValueError(f"module/path mismatch: {path.relative_to(root)} expected {module}")
        target = module.replace("uim.service.infrastructure.stores",
                                "uim.service.persistence.storages", 1)
        imports = re.findall(r"(?m)^\s*public\s+import\s+([\w.]+)\s*;", text)
        if imports != [target]:
            raise ValueError(f"store facade must forward to {target}")


def main():
    check_manifests(ROOT)
    check_ecosystem_pin(ROOT)
    check_foundation_facades(ROOT)
    check_service_store_modules(ROOT)
    tracked = subprocess.check_output(["git", "ls-files", "-z"], cwd=ROOT).decode("utf-8").split("\0")
    bad = [path for path in tracked if path and generated(path)]
    if bad:
        raise ValueError("tracked generated files: " + ", ".join(bad))
    print("Architecture checks passed")


if __name__ == "__main__":
    main()
