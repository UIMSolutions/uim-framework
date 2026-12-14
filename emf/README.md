# uim-emf

## Purpose and status

Entity management and model infrastructure.

**Status:** Preview (proposed classification). This classification is a documentation proposal, not a release certification.

## Installation and dependencies

DUB package identifier: `uim-framework:emf`.

```sdl
dependency "uim-framework:emf" version="*"
```

The wildcard is illustrative; pin an available tested release in production.

Direct dependencies (from the package manifest): uim-framework:oop.

## Public entry point and structure

```d
import uim.emf;
```

Source areas: core, enumerations. See [source](source/) for the implementation; directory presence does not guarantee public API exposure.

## Build and tests

From the repository root:

```sh
dub build :emf --compiler=ldc2
dub test :emf --compiler=ldc2
```

These are intended commands; results depend on the compiler and resolved dependencies. See [CI workflows](../.github/workflows/).

## Known limitations

Experimental backlog is not part of the supported API. See the [documentation standard](../DOCUMENTATION.md) for stability and example verification rules.

## Detailed reference and examples

# uim-entities

## License

[Apache-2.0](../LICENSE).
