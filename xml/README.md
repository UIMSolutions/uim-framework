# uim-xml

## Purpose and status

XML construction, parsing and XPath-related utilities.

**Status:** Stable candidate (previously listed as stable; API guarantees not yet established). This classification is a documentation proposal, not a release certification.

## Installation and dependencies

DUB package identifier: `uim-framework:xml`.

```sdl
dependency "uim-framework:xml" version="*"
```

The wildcard is illustrative; pin an available tested release in production.

Direct dependencies (from the package manifest): dxml, uim-framework:core, uim-framework:oop.

## Public entry point and structure

```d
import uim.xml;
```

Source areas: builders, helpers, readers, writers, xpath. See [source](source/) for the implementation; directory presence does not guarantee public API exposure.

## Build and tests

From the repository root:

```sh
dub build :xml --compiler=ldc2
dub test :xml --compiler=ldc2
```

These are intended commands; results depend on the compiler and resolved dependencies. See [CI workflows](../.github/workflows/).

## Known limitations

XML/XPath coverage and security properties are not certified. See the [documentation standard](../DOCUMENTATION.md) for stability and example verification rules.

## Detailed reference and examples

See the source modules and their unit tests for available functionality. No executable example is documented here until it has been verified.

## License

[Apache-2.0](../LICENSE).
