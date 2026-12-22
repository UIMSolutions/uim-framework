![DUB License](https://img.shields.io/dub/l/uim-framework)
![DUB Version](https://img.shields.io/dub/v/uim-framework)
![DUB Downloads](https://img.shields.io/dub/dm/uim-framework) 
![DUB Score](https://img.shields.io/dub/score/uim-framework)

# UIM Framework

Modular D libraries for application development. Licensed under [Apache-2.0](LICENSE).

## Packages

| DUB subpackage | Purpose | Proposed status |
| --- | --- | --- |
| [`uim-framework:core`](core/README.md) | Foundation utilities, data types, containers and compile-time helpers. | Stable candidate |
| [`uim-framework:oop`](oop/README.md) | Object-oriented utilities, containers, repositories and UDAs. | Stable candidate |
| [`uim-framework:errors`](errors/README.md) | Structured errors, renderers, factories and middleware. | Stable candidate |
| [`uim-framework:emf`](emf/README.md) | Entity management and model infrastructure. | Preview |
| [`uim-framework:jsons`](jsons/README.md) | JSON utilities, schema, RPC, JSON-LD and geographic data. | Stable candidate |
| [`uim-framework:service`](service/README.md) | Service scaffolding, application ports, persistence and HTTP adapters. | Stable candidate |
| [`uim-framework:xml`](xml/README.md) | XML construction, parsing and XPath-related utilities. | Stable candidate |
| [`uim-framework:ui5`](ui5/README.md) | UI5-related application, view, control and model utilities. | Preview |
| [`uim-framework:web`](web/README.md) | Web utilities for HTML, CSS, JavaScript, HTTP, URLs and PWA. | Preview |
| [`uim-framework:yaml`](yaml/README.md) | YAML utilities built on dyaml. | Stable candidate |
| [`uim-framework:i18n`](i18n/README.md) | Internationalization, translation formats and connectors. | Preview |

## Build and test

```sh
dub build --compiler=ldc2
dub test --compiler=ldc2
```

Use individual subpackages where possible. See [documentation standard](DOCUMENTATION.md) and [CI workflows](.github/workflows/). Stability labels are proposed, not certification. [Service-Neko design notes](service-neko/README.md) are not a registered package.
