# uim-yaml

## Purpose and status

YAML utilities built on dyaml.

**Status:** Stable candidate (previously listed as stable; API guarantees not yet established). This classification is a documentation proposal, not a release certification.

## Installation and dependencies

DUB package identifier: `uim-framework:yaml`.

```sdl
dependency "uim-framework:yaml" version="*"
```

The wildcard is illustrative; pin an available tested release in production.

Direct dependencies (from the package manifest): dyaml, uim-framework:core, uim-framework:oop.

## Public entry point and structure

```d
import uim.yaml;
```

Source areas: YAML source modules and test helpers. See [source](source/) for the implementation; directory presence does not guarantee public API exposure.

## Build and tests

From the repository root:

```sh
dub build :yaml --compiler=ldc2
dub test :yaml --compiler=ldc2
```

These are intended commands; results depend on the compiler and resolved dependencies. See [CI workflows](../.github/workflows/).

## Known limitations

YAML conformance is not independently verified. See the [documentation standard](../DOCUMENTATION.md) for stability and example verification rules.

## Detailed reference and examples

See the source modules and their unit tests for available functionality. No executable example is documented here until it has been verified.

## License

[Apache-2.0](../LICENSE).
