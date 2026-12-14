# uim-ui5

## Purpose and status

UI5-related application, view, control and model utilities.

**Status:** Preview (proposed classification). This classification is a documentation proposal, not a release certification.

## Installation and dependencies

DUB package identifier: `uim-framework:ui5`.

```sdl
dependency "uim-framework:ui5" version="*"
```

The wildcard is illustrative; pin an available tested release in production.

Direct dependencies (from the package manifest): dxml, uim-framework:web.

## Public entry point and structure

```d
import uim.ui5;
```

Source areas: apps, components, controllers, controls, manifests, models, views. See [source](source/) for the implementation; directory presence does not guarantee public API exposure.

## Build and tests

From the repository root:

```sh
dub build :ui5 --compiler=ldc2
dub test :ui5 --compiler=ldc2
```

These are intended commands; results depend on the compiler and resolved dependencies. See [CI workflows](../.github/workflows/).

## Known limitations

Compatibility with particular SAPUI5 releases is not verified. See the [documentation standard](../DOCUMENTATION.md) for stability and example verification rules.

## Detailed reference and examples

See the source modules and their unit tests for available functionality. No executable example is documented here until it has been verified.

## License

[Apache-2.0](../LICENSE).
